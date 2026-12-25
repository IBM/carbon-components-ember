/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { concat } from '@ember/helper';
import { task, timeout } from 'ember-concurrency';
import { modifier } from 'ember-modifier';
import ChatShellLayout from './-chat-shell-layout.ts';
import ChatShellPanels, {
  ChatShellPanelsContext,
} from './-chat-shell-panels.ts';
import ChatPanel from './chat-panel.gts';
import './chat-shell.scss';
import { ContextBridge, ContextProvider } from '../../utils/context.ts';
import { moveNode } from '../../utils/move-node.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import { textDefaults } from '../../utils/translator.ts';

export type CornerStyle = 'round' | 'square';
export type StartOrEnd = 'start' | 'end';

export interface ChatShellSignature {
  Element: HTMLDivElement;
  Args: {
    /** Enables AI-specific theming for the chat shell. */
    aiEnabled?: boolean;
    /** Shows a frame border around the chat shell. */
    showFrame?: boolean;
    /**
     * Sets the corner style for all corners. Individual `@cornerStartStart` /
     * `@cornerStartEnd` / `@cornerEndStart` / `@cornerEndEnd` args override
     * this value. Without a frame, corners are square. Defaults to `'square'`.
     */
    cornerAll?: CornerStyle;
    /** Controls the start-start corner (top-left in LTR). Overrides `@cornerAll` if set. */
    cornerStartStart?: CornerStyle;
    /** Controls the start-end corner (top-right in LTR). Overrides `@cornerAll` if set. */
    cornerStartEnd?: CornerStyle;
    /** Controls the end-start corner (bottom-left in LTR). Overrides `@cornerAll` if set. */
    cornerEndStart?: CornerStyle;
    /** Controls the end-end corner (bottom-right in LTR). Overrides `@cornerAll` if set. */
    cornerEndEnd?: CornerStyle;
    /** Shows the history beside the messages, while there's room for both. */
    showHistory?: boolean;
    /**
     * Shows the workspace: beside the messages while there's room for both, in
     * a panel over them otherwise.
     */
    showWorkspace?: boolean;
    /** Location of the workspace panel. Defaults to `'start'`. */
    workspaceLocation?: StartOrEnd;
    /** Location of the history panel. Defaults to `'start'`. */
    historyLocation?: StartOrEnd;
    /** Aria label for the workspace region. Defaults to "Workspace panel". */
    workspaceAriaLabel?: string;
    /** Aria label for the history region. Defaults to "Conversation history". */
    historyAriaLabel?: string;
    /** Aria label for the messages region. Defaults to "Chat messages". */
    messagesAriaLabel?: string;
    /**
     * Announced when a `ChatPanel` in the `panels` block has opened. Defaults
     * to "Panel opened".
     */
    panelOpenedAnnouncement?: string;
    /** Announced when a panel has closed. Defaults to "Panel closed". */
    panelClosedAnnouncement?: string;
    /**
     * Called when the active panel closed with focus in it, its trigger can't
     * take focus back and no panel is left: focus a fallback, such as the
     * input.
     */
    onPanelFocusFallback?: () => void;
    /** Announced when the workspace opens. Defaults to "Workspace opened". */
    workspaceOpenedAnnouncement?: string;
    /**
     * Announced when the workspace closes. Defaults to "Workspace closed,
     * returned to chat".
     */
    workspaceClosedAnnouncement?: string;
    /**
     * Announced when the shell gets wide enough for the history again.
     * Defaults to "Conversation history is now visible".
     */
    historyShownAnnouncement?: string;
    /**
     * Announced when the shell gets too narrow for the history. Defaults to
     * "Conversation history is now hidden".
     */
    historyHiddenAnnouncement?: string;
    /**
     * Limits the blocks around the input to
     * `--cds-aichat-messages-max-width`. Otherwise they take the whole width.
     */
    contentMaxWidth?: boolean;
  };
  Blocks: {
    /** Upstream `header` slot. */
    header: [];
    /** Upstream `header-after` slot. */
    headerAfter: [];
    /** Upstream `footer` slot. */
    footer: [];
    /** Upstream `input-before` slot. */
    inputBefore: [];
    /** Upstream `input` slot. */
    input: [];
    /** Upstream `input-after` slot. */
    inputAfter: [];
    /** Upstream `messages` slot — the conversation itself. */
    messages: [];
    /**
     * Upstream `history` slot. Only rendered when `@showHistory` is true and
     * it fits.
     */
    history: [];
    /**
     * Upstream `workspace` slot. Only rendered when `@showWorkspace` is true.
     * It stays the same element as it moves between the shell and the panel,
     * and keeps its focus and scroll position where the browser has
     * `moveBefore`.
     */
    workspace: [];
    /** Upstream `panels` slot: `ChatPanel`s, or overlays of the app's own. */
    panels: [];
  };
}

/**
 * Layout shell for Carbon AI Chat — header, message history, input, and
 * optional history/workspace side panels.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-shell`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-shell).
 * Slot names carry over as camelCase named blocks (`header-after` →
 * `<:headerAfter>`), since this codebase has no existing precedent for
 * hyphenated block names and camelCase is the safe, idiomatic Ember choice.
 *
 * `ChatPanel`s in the `panels` block register with the shell. While one is
 * open, the other blocks are inert (the header too, unless the panel has
 * `@showChatHeader`) and other open panels are covered; when it closes, focus
 * returns to what opened it. Other markup in the block is left alone.
 *
 * What shows depends on the shell's own width, and these custom properties set
 * the widths it compares: `--cds-aichat-messages-min-width` (320px),
 * `--cds-aichat-messages-max-width` (672px), `--cds-aichat-history-width`
 * (320px) and `--cds-aichat-workspace-min-width` (640px).
 *
 * - The history hides while it doesn't fit beside the messages. Show it in a
 *   `ChatPanel` instead, as `SessionShell` does.
 * - The workspace opens in a panel over the messages while it doesn't fit
 *   beside them. When the window is wide enough, the shell first waits for its
 *   own width to settle, so an app can animate it.
 *
 * ```gjs
 * import { ChatShell } from 'carbon-components-ember/ai-chat';
 *
 * <template>
 *   <ChatShell @messagesAriaLabel='Chat messages'>
 *     <:header>My assistant</:header>
 *     <:messages>...</:messages>
 *     <:input>...</:input>
 *   </ChatShell>
 * </template>
 * ```
 */
export default class ChatShell extends Component<ChatShellSignature> {
  // As upstream's announcer: two live regions, written in turn so a repeated
  // message is read again.
  @tracked announcements: [string, string] = ['', ''];
  #region = 0;
  #pending: string[] = [];

  defaultText = textDefaults(this, 'ai-chat.chat-shell', {
    'workspace-aria-label': 'Workspace panel',
    'history-aria-label': 'Conversation history',
    'messages-aria-label': 'Chat messages',
    'panel-opened-announcement': 'Panel opened',
    'panel-closed-announcement': 'Panel closed',
    'workspace-opened-announcement': 'Workspace opened',
    'workspace-closed-announcement': 'Workspace closed, returned to chat',
    'history-shown-announcement': 'Conversation history is now visible',
    'history-hidden-announcement': 'Conversation history is now hidden',
  });

  layout = new ChatShellLayout(this, this.args, {
    workspaceOpened: () =>
      this.announce(
        this.args.workspaceOpenedAnnouncement ??
          this.defaultText('workspace-opened-announcement'),
      ),
    workspaceClosed: () =>
      this.announce(
        this.args.workspaceClosedAnnouncement ??
          this.defaultText('workspace-closed-announcement'),
      ),
    historyShown: () =>
      this.announce(
        this.args.historyShownAnnouncement ??
          this.defaultText('history-shown-announcement'),
      ),
    historyHidden: () =>
      this.announce(
        this.args.historyHiddenAnnouncement ??
          this.defaultText('history-hidden-announcement'),
      ),
  });

  panels = new ChatShellPanels(this, {
    opened: () =>
      this.announce(
        this.args.panelOpenedAnnouncement ??
          this.defaultText('panel-opened-announcement'),
      ),
    closed: () =>
      this.announce(
        this.args.panelClosedAnnouncement ??
          this.defaultText('panel-closed-announcement'),
      ),
    focusFallback: () => this.args.onPanelFocusFallback?.(),
  });

  panelsProvider = new ContextProvider(
    ChatShellPanelsContext,
    () => this.panels,
  );

  // The workspace renders once, in an element that moves to where it shows.
  workspaceBridge = new ContextBridge();

  @cached
  get workspaceElement() {
    const element = document.createElement('div');

    element.className = 'cds-aichat-shell__workspace-content';

    return element;
  }

  holdWorkspace = modifier(
    (element: HTMLElement, [holds]: [holds: boolean]) => {
      // It runs again as the width changes.
      if (holds && this.workspaceElement.parentNode !== element) {
        moveNode(element, this.workspaceElement);
      }
    },
  );

  announce(message: string) {
    if (!message) {
      return;
    }

    this.#pending.push(message);
    void this.flushAnnouncements.perform();
  }

  // 250 ms, as upstream: a focus change at the same time can drop it (NVDA).
  flushAnnouncements = task({ drop: true }, async () => {
    await timeout(250);
    const message = this.#pending.join(' ');

    this.#pending = [];
    this.announcements = this.#region === 0 ? [message, ''] : ['', message];
    this.#region = 1 - this.#region;
  });

  // Panels with `@showChatHeader` start below the header.
  observeHeaderHeight = modifier((header: HTMLElement) => {
    const shell = header.closest<HTMLElement>('.cds-aichat-shell')!;

    return observeResize(header, () => {
      shell.style.setProperty(
        '--cds-aichat-header-height',
        `${header.offsetHeight}px`,
      );
    });
  });

  get isContentInert() {
    return Boolean(this.panels.active);
  }

  get isHeaderInert() {
    const active = this.panels.active;

    return Boolean(active && !active.state.value?.showChatHeader);
  }

  get showHistory() {
    return Boolean(this.args.showHistory);
  }

  get showWorkspace() {
    return Boolean(this.args.showWorkspace);
  }

  get workspaceLocation() {
    return this.args.workspaceLocation ?? 'start';
  }

  get historyLocation() {
    return this.args.historyLocation ?? 'start';
  }

  /** The corners to round, as class names. */
  get roundCorners() {
    const {
      cornerAll,
      cornerStartStart = cornerAll,
      cornerStartEnd = cornerAll,
      cornerEndStart = cornerAll,
      cornerEndEnd = cornerAll,
    } = this.args;

    return [
      cornerStartStart === 'round' && 'round-start-start',
      cornerStartEnd === 'round' && 'round-start-end',
      cornerEndStart === 'round' && 'round-end-start',
      cornerEndEnd === 'round' && 'round-end-end',
    ].filter(Boolean);
  }

  get workspaceAriaLabel() {
    return (
      this.args.workspaceAriaLabel ?? this.defaultText('workspace-aria-label')
    );
  }

  get historyAriaLabel() {
    return this.args.historyAriaLabel ?? this.defaultText('history-aria-label');
  }

  get messagesAriaLabel() {
    return (
      this.args.messagesAriaLabel ?? this.defaultText('messages-aria-label')
    );
  }

  get shellClasses() {
    return [
      'cds-aichat-shell',
      this.args.aiEnabled ? 'ai-theme' : '',
      this.args.showFrame ? '' : 'frameless',
      this.roundCorners.length > 0 ? 'rounded' : '',
      ...this.roundCorners,
      this.showHistory ? 'show-history' : '',
      this.showWorkspace ? 'show-workspace' : '',
      this.panels.isAnimating ? 'panels-animating' : '',
      ...this.layout.classes,
    ]
      .filter(Boolean)
      .join(' ');
  }

  // Upstream's sense of it: nothing narrower than the shell to centre in it.
  get isAtMaxWidth() {
    return !this.args.contentMaxWidth || this.layout.isAtMessagesMaxWidth;
  }

  get isWorkspacePanelRendered() {
    return this.showWorkspace || this.layout.isWorkspaceRendered;
  }

  <template>
    <div
      class={{concat
        this.shellClasses
        (if
          (or (has-block "header") (has-block "headerAfter"))
          " has-header-content"
        )
        (if (has-block "footer") " has-footer-content")
      }}
      {{! @glint-expect-error: non-standard host attributes mirrored from upstream cds-aichat-shell; chat-shell.scss selects on them }}
      workspace-location={{this.workspaceLocation}}
      {{! @glint-expect-error: see workspace-location above }}
      history-location={{this.historyLocation}}
      ...attributes
      {{this.panels.trackFocus}}
      {{this.panels.manageFocus}}
      {{this.layout.observe}}
      {{this.layout.syncWorkspace this.showWorkspace}}
    >
      {{#each this.announcements key="@index" as |announcement|}}
        <div
          class="cds-aichat-shell__visually-hidden"
          aria-live="polite"
          aria-atomic="true"
        >{{announcement}}</div>
      {{/each}}

      <div class="cds-aichat-shell__main-chat">
        <div
          class="cds-aichat-shell__header-with-header-after"
          {{this.observeHeaderHeight}}
        >
          {{#if (has-block "header")}}
            <div
              class="cds-aichat-shell__header has-content"
              data-panel-slot="header"
              inert={{this.isHeaderInert}}
            >
              {{~yield to="header"~}}
            </div>
          {{/if}}
          {{#if (has-block "headerAfter")}}
            <div
              class="cds-aichat-shell__header-after has-content"
              data-panel-slot="header-after"
              inert={{this.isHeaderInert}}
            >
              {{~yield to="headerAfter"~}}
            </div>
          {{/if}}
        </div>

        <div class="cds-aichat-shell__main-content">
          <div class="cds-aichat-shell__main-content-body">
            {{#if this.layout.isHistoryShown}}
              <div
                class="cds-aichat-shell__history"
                role="region"
                aria-label={{this.historyAriaLabel}}
              >
                <div
                  data-panel-slot="history"
                  inert={{this.isContentInert}}
                >{{yield to="history"}}</div>
              </div>
            {{/if}}

            {{#if this.layout.isWorkspaceRendered}}
              <div
                class="cds-aichat-shell__workspace"
                role="region"
                aria-label={{this.workspaceAriaLabel}}
                data-panel-slot="workspace"
                hidden={{not this.layout.isWorkspaceInline}}
                inert={{or
                  this.isContentInert
                  (not this.layout.isWorkspaceOpen)
                }}
                {{this.holdWorkspace this.layout.isWorkspaceInline}}
              ></div>
            {{/if}}

            <div
              class="cds-aichat-shell__input-and-messages
                {{if this.isAtMaxWidth 'at-max-width'}}"
              role="region"
              aria-label={{this.messagesAriaLabel}}
            >
              <div
                class="cds-aichat-shell__messages has-content"
                data-panel-slot="messages"
                inert={{this.isContentInert}}
              >
                {{~yield to="messages"~}}
              </div>
              {{#if (has-block "inputBefore")}}
                <div
                  class={{concat
                    "cds-aichat-shell__input-before has-content"
                    (if @contentMaxWidth " messages-max-width" "")
                  }}
                  data-panel-slot="input-before"
                  inert={{this.isContentInert}}
                >
                  {{~yield to="inputBefore"~}}
                </div>
              {{/if}}
              {{#if (has-block "input")}}
                <div
                  class={{concat
                    "cds-aichat-shell__input has-content"
                    (if @contentMaxWidth " messages-max-width" "")
                  }}
                  data-panel-slot="input"
                  inert={{this.isContentInert}}
                >
                  {{~yield to="input"~}}
                </div>
              {{/if}}
              {{#if (has-block "inputAfter")}}
                <div
                  class={{concat
                    "cds-aichat-shell__input-after has-content"
                    (if @contentMaxWidth " messages-max-width" "")
                  }}
                  data-panel-slot="input-after"
                  inert={{this.isContentInert}}
                >
                  {{~yield to="inputAfter"~}}
                </div>
              {{/if}}
            </div>
          </div>

          {{#if (has-block "footer")}}
            <div
              class="cds-aichat-shell__footer has-content"
              data-panel-slot="footer"
              inert={{this.isContentInert}}
            >
              {{~yield to="footer"~}}
            </div>
          {{/if}}
        </div>
      </div>

      <div class="cds-aichat-shell__panels" data-panel-slot="panels">
        {{~this.panelsProvider.start~}}
        {{~#if this.isWorkspacePanelRendered~}}
          <ChatPanel
            @open={{this.layout.isWorkspaceInPanel}}
            @fullWidth={{true}}
            @noScroll={{true}}
            @showChatHeader={{true}}
            @bodyNoPadding={{true}}
            @animationOnOpen={{if
              this.layout.isSlidingIn
              "slide-in-from-bottom"
            }}
            @animationOnClose={{unless
              this.layout.isWorkspaceInline
              "slide-out-to-bottom"
            }}
            @panelAriaLabel={{this.workspaceAriaLabel}}
            @onOpenStart={{this.layout.panelOpening}}
            @onOpenEnd={{this.layout.panelOpened}}
            @onCloseEnd={{this.layout.panelClosed}}
            data-internal-panel
          >
            <:body>
              {{#if
                (or this.layout.isWorkspaceInPanel this.layout.isPanelShown)
              }}
                <div
                  class="cds-aichat-shell__workspace-slot"
                  {{this.holdWorkspace true}}
                ></div>
              {{/if}}
            </:body>
          </ChatPanel>
        {{~/if~}}
        {{~yield to="panels"~}}
      </div>

      {{! After what holds it, so that it's in the page before the modifiers of what's in it run. }}
      {{~this.workspaceBridge.outer~}}
      {{~#if this.layout.isWorkspaceRendered~}}
        {{~#in-element this.workspaceElement insertBefore=null~}}
          {{~(this.workspaceBridge.start)~}}
          {{~yield to="workspace"~}}
        {{~/in-element~}}
      {{~/if~}}
    </div>
  </template>
}
