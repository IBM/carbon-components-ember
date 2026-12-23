/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { concat } from '@ember/helper';
import { task, timeout } from 'ember-concurrency';
import { modifier } from 'ember-modifier';
import ChatShellPanels, {
  ChatShellPanelsContext,
} from './-chat-shell-panels.ts';
import './chat-shell.scss';
import { ContextProvider } from '../../utils/context.ts';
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
     * this value. Defaults to `'square'`.
     *
     * Upstream renders each corner independently via a per-instance dynamic
     * stylesheet (`CornerManager`). This port only distinguishes "at least one
     * corner is round" vs. "all square" (a single `.rounded` modifier class) —
     * genuinely mixed round/square corners on one shell aren't yet supported.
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
    /**
     * Shows the history panel. Always-controlled boolean — matches upstream's
     * `show-history` attribute, which has no `default-show-history`
     * counterpart and no change event, so there's no uncontrolled path to
     * offer (see AGENTS.md §3).
     */
    showHistory?: boolean;
    /** Shows the workspace panel. Always-controlled, same shape as `@showHistory`. */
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
    /**
     * Announcement text for when the workspace opens. Accepted for API
     * parity; not yet wired to an actual screen-reader announcement in this
     * port (see class doc).
     */
    workspaceOpenedAnnouncement?: string;
    /** Announcement text for when the workspace closes. See `@workspaceOpenedAnnouncement`. */
    workspaceClosedAnnouncement?: string;
    /** Announcement text for when history becomes visible. See `@workspaceOpenedAnnouncement`. */
    historyShownAnnouncement?: string;
    /** Announcement text for when history becomes hidden. See `@workspaceOpenedAnnouncement`. */
    historyHiddenAnnouncement?: string;
    /**
     * Constrains the input/messages column to a maximum width. When `false`,
     * those slots extend to the full container width.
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
    /** Upstream `history` slot. Only rendered when `@showHistory` is true. */
    history: [];
    /** Upstream `workspace` slot. Only rendered when `@showWorkspace` is true. */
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
 * This port deliberately does not replicate upstream's internal managers,
 * only its public prop/slot surface and resulting DOM/class structure:
 *
 * - No `ResizeObserverManager` / responsive workspace inline-vs-panel
 *   switching. The `workspace` block always renders inline when
 *   `@showWorkspace` is true; upstream additionally slides it into a bottom
 *   panel below a container-width breakpoint, and hides the history.
 * - No `CornerManager` per-instance dynamic stylesheet — corners are either
 *   all-square or (if any `@corner*` arg is `'round'`) uniformly rounded via
 *   a single CSS class, not individually shaped per corner.
 * - No `InitializationManager`, which hides the shell until it has measured
 *   itself.
 * - Only panels are announced: the workspace and history announcement args
 *   are accepted and typed but currently inert.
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

    return Boolean(active && !active.args.showChatHeader);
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

  get hasAnyRoundedCorner() {
    return (
      this.args.cornerAll === 'round' ||
      this.args.cornerStartStart === 'round' ||
      this.args.cornerStartEnd === 'round' ||
      this.args.cornerEndStart === 'round' ||
      this.args.cornerEndEnd === 'round'
    );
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
      this.hasAnyRoundedCorner ? 'rounded' : '',
      this.showHistory ? 'show-history' : '',
      this.showWorkspace ? 'show-workspace' : '',
      this.panels.isAnimating ? 'panels-animating' : '',
    ]
      .filter(Boolean)
      .join(' ');
  }

  get inputAndMessagesClasses() {
    return [
      'cds-aichat-shell__input-and-messages',
      this.args.contentMaxWidth ? 'at-max-width' : '',
    ]
      .filter(Boolean)
      .join(' ');
  }

  <template>
    <div
      class={{this.shellClasses}}
      {{! @glint-expect-error: non-standard host attributes mirrored from upstream cds-aichat-shell; chat-shell.scss selects on them }}
      workspace-location={{this.workspaceLocation}}
      {{! @glint-expect-error: see workspace-location above }}
      history-location={{this.historyLocation}}
      ...attributes
      {{this.panels.trackFocus}}
      {{this.panels.manageFocus}}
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
            {{#if this.showHistory}}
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

            {{#if this.showWorkspace}}
              <div
                class="cds-aichat-shell__workspace"
                role="region"
                aria-label={{this.workspaceAriaLabel}}
                data-panel-slot="workspace"
                inert={{this.isContentInert}}
              >
                <div class="cds-aichat-shell__workspace-content">
                  {{~yield to="workspace"~}}
                </div>
              </div>
            {{/if}}

            <div
              class={{this.inputAndMessagesClasses}}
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
        {{~#if (has-block "panels")~}}
          {{~this.panelsProvider.start~}}
          {{~yield to="panels"~}}
        {{~/if~}}
      </div>
    </div>
  </template>
}
