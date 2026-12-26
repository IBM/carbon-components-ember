/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { modifier } from 'ember-modifier';
import Button from '../button.gts';
import { fitsHistory, observeShellWidths } from './-chat-shell-layout.ts';
import SessionShellHistory from './-session-shell-history.gts';
import ChatPanel from './chat-panel.gts';
import ChatShell from './chat-shell.gts';
import InputSendControl from './input-send-control.gts';
import Launcher from './launcher.gts';
import Processing from './processing.gts';
import PromptLine from './prompt-line.gts';
import PromptLineShell from './prompt-line-shell.gts';
import Close from '../icons/close.ts';
import RecentlyViewed from '../icons/recently-viewed.ts';
import captureElement from '../../modifiers/capture-element.ts';
import { hasFocus, keepFocus } from '../../utils/keep-focus.ts';
import { textDefaults } from '../../utils/translator.ts';
import './session-shell.scss';

import type { PromptLineApi } from './prompt-line.gts';
import type ChatSessionService from '../../services/ai-chat-session.ts';
import type { ChatSession } from '../../services/ai-chat-session.ts';

export type SessionShellHistoryItem = {
  id: string;
  name: string;
};

export interface SessionShellSignature {
  Element: HTMLDivElement;
  Args: {
    /** Enables AI-specific theming on the launcher and shell. */
    aiEnabled?: boolean;
    /** Aria label for the closed launcher button. */
    closedLabel?: string;
    /** Aria label for the messages region. */
    messagesAriaLabel?: string;
    /**
     * The id of the chat session to show, for a page with more than one chat:
     * the service's `for(id)` returns the same session. Defaults to the page's
     * default session.
     */
    instanceId?: string;
    /**
     * The past chats the history panel lists. The app keeps them, not the
     * session.
     */
    historyItems?: SessionShellHistoryItem[];
    /** Id of the currently-selected history item. */
    selectedHistoryItemId?: string;
    /** Called with the item's id when a chat in the history is selected. */
    onHistoryItemSelect?: (id: string) => void;
    /** Called with the item's id and the new name when a chat in the history is renamed. */
    onHistoryItemRename?: (id: string, name: string) => void;
    /** Called with the item's id when deleting a chat in the history is confirmed. */
    onHistoryItemDelete?: (id: string) => void;
  };
  Blocks: {
    /** Shell header content, shown only while open. */
    header: [];
    /**
     * Replaces the history. It's shown while the session's `showHistory` is
     * `true`: beside the messages, or in a panel while it doesn't fit there.
     */
    history: [];
    /**
     * The workspace panel's content. The session's `toggleWorkspace()` shows
     * and hides it.
     */
    workspace: [];
  };
}

/**
 * A whole chat: `Launcher` while closed, `ChatShell`, `PromptLine` and
 * `Processing` while open, wired to the session `@instanceId` names. Only this
 * component reads the `carbon.ai-chat-session` service: the ones it renders get
 * the session's state as arguments. It covers the core of `@carbon/ai-chat`'s
 * React `AppShell`: sending, streaming and stopping, history and several chats
 * on a page. Messages are plain text, and there are no custom panels and no
 * handing over to a human agent.
 *
 * The session owns whether the history shows and starting a new chat; the app
 * owns the list of past chats, as with upstream's `customLoadHistory`.
 */
export default class SessionShell extends Component<SessionShellSignature> {
  defaultText = textDefaults(this, 'ai-chat.session-shell', {
    'chat-history': 'Chat history',
    'close-chat': 'Close chat',
    'closed-label': 'Open chat',
    placeholder: 'Type a message…',
    stopped: '(stopped)',
  });

  @service('carbon.ai-chat-session') declare sessions: ChatSessionService;

  #element?: HTMLElement;
  #promptLine?: PromptLineApi;
  // Opening took the focused launcher away.
  #focusOnReady = false;

  get session(): ChatSession {
    return this.sessions.for(this.args.instanceId);
  }

  // ChatShell hides the history while it doesn't fit beside the messages. As in
  // upstream's chat, it's in a panel then. Undefined until measured: rendered
  // after that, the panel of a history that already shows is open at once.
  @tracked isHistoryInPanel?: boolean;
  @tracked isHistoryPanelShown = false;

  observeHistoryFit = modifier((shell: HTMLElement) => {
    const stop = observeShellWidths(this, shell, (widths) => {
      const isInPanel = !fitsHistory(widths);

      if (this.isHistoryInPanel === undefined) {
        this.isHistoryPanelShown = isInPanel && this.session.showHistory;
      }

      this.isHistoryInPanel = isInPanel;
    });

    return () => {
      stop();
      this.isHistoryInPanel = undefined;
    };
  });

  get isHistoryMeasured(): boolean {
    return this.isHistoryInPanel !== undefined;
  }

  historyPanelOpening = (): void => {
    this.isHistoryPanelShown = true;
  };

  historyPanelClosed = (): void => {
    this.isHistoryPanelShown = false;
  };

  get hasDraft(): boolean {
    return this.session.draft.trim().length > 0;
  }

  setElement = (element: HTMLElement): void => {
    this.#element = element;
  };

  setPromptLine = (promptLine: PromptLineApi): void => {
    this.#promptLine = promptLine;

    if (this.#focusOnReady) {
      this.#focusOnReady = false;
      promptLine.focus();

      // A read-only chat's editor can't take it.
      if (!hasFocus(this.#element)) {
        this.#historyButton?.focus();
      }
    }
  };

  get #historyButton() {
    return this.#element?.querySelector<HTMLElement>(
      '.cds-aichat-session-shell__history-button',
    );
  }

  open = (): void => {
    this.#focusOnReady = hasFocus(this.#element);
    this.session.toggleOpen();
  };

  close = (): void => {
    this.#focusOnReady = false;
    keepFocus(this.#element, this.session.toggleOpen, () =>
      this.#element?.querySelector<HTMLElement>('.cds-aichat-launcher__button'),
    );
  };

  // For what the user does in the shell that removes what has the focus.
  keepFocus = (
    action: () => void,
    target: () => HTMLElement | null | undefined,
  ): void => {
    keepFocus(this.#element, action, target);
  };

  // Sending and stopping both take away the button that had the focus, so it
  // goes to the editor instead of the page.
  sendMessage = (): void => {
    this.session.send();
    this.#promptLine?.focus();
  };

  stopStreaming = (): void => {
    this.session.cancelStreaming();
    this.#promptLine?.focus();
  };

  get closedLabel(): string {
    return this.args.closedLabel ?? this.defaultText('closed-label');
  }

  // Only called while the history shows, so toggling closes it. Unlike setting
  // `showHistory`, that emits the change and persists it.
  closeHistory = (): void => {
    this.keepFocus(this.session.toggleHistory, () => this.#historyButton);
  };

  newChat = (): void => {
    this.session.restart();
    this.closeHistory();
  };

  <template>
    <div
      class="cds-aichat-session-shell"
      ...attributes
      {{captureElement this.setElement}}
    >
      {{#if this.session.open}}
        <ChatShell
          @aiEnabled={{@aiEnabled}}
          @showHistory={{this.session.showHistory}}
          @showWorkspace={{this.session.showWorkspace}}
          @messagesAriaLabel={{@messagesAriaLabel}}
          @historyShownAnnouncement=""
          @historyHiddenAnnouncement=""
          {{this.observeHistoryFit}}
        >
          <:header>
            {{yield to="header"}}
            <Button
              @kind="ghost"
              @hasIconOnly={{true}}
              @autoAlign={{true}}
              @size="sm"
              @iconDescription={{this.defaultText "chat-history"}}
              class="cds-aichat-session-shell__history-button"
              {{on "click" this.session.toggleHistory}}
            >
              <RecentlyViewed @size="16" />
            </Button>
            <Button
              @kind="ghost"
              @hasIconOnly={{true}}
              @autoAlign={{true}}
              @size="sm"
              @iconDescription={{this.defaultText "close-chat"}}
              {{on "click" this.close}}
            >
              <Close @size="16" />
            </Button>
          </:header>
          <:history>
            {{#if (has-block "history")}}
              {{yield to="history"}}
            {{else}}
              <SessionShellHistory @shell={{this}} />
            {{/if}}
          </:history>
          <:workspace>{{yield to="workspace"}}</:workspace>
          <:messages>
            {{#each this.session.messages key="id" as |message|}}
              <div
                class="cds-aichat-session-shell__message cds-aichat-session-shell__message--{{message.role}}"
              >
                {{message.text}}
                {{#if message.cancelled}}
                  <span
                    class="cds-aichat-session-shell__stopped-label"
                  >{{this.defaultText "stopped"}}</span>
                {{/if}}
              </div>
            {{/each}}
            {{#if this.session.isStreaming}}
              <Processing />
            {{/if}}
          </:messages>
          <:input>
            <div class="cds-aichat-session-shell__input">
              <PromptLineShell
                @rounded={{true}}
                @disabled={{this.session.isReadonly}}
              >
                <:editor>
                  <PromptLine
                    @content={{this.session.draft}}
                    @placeholder={{this.defaultText "placeholder"}}
                    @disabled={{this.session.isReadonly}}
                    @onChange={{this.session.setDraft}}
                    @onSendIntent={{this.session.send}}
                    @onReady={{this.setPromptLine}}
                  />
                </:editor>
                <:sendControl>
                  <InputSendControl
                    @hasValidInput={{this.hasDraft}}
                    @disabled={{this.session.isReadonly}}
                    @isStopStreamingButtonVisible={{this.session.isStreaming}}
                    @onSend={{this.sendMessage}}
                    @onStopStreaming={{this.stopStreaming}}
                  />
                </:sendControl>
              </PromptLineShell>
            </div>
          </:input>
          <:panels>
            {{#if this.isHistoryMeasured}}
              <ChatPanel
                @open={{and this.isHistoryInPanel this.session.showHistory}}
                @fullWidth={{true}}
                @noScroll={{true}}
                @showChatHeader={{true}}
                @bodyNoPadding={{true}}
                @aiEnabled={{@aiEnabled}}
                @animationOnOpen="slide-in-from-start"
                @animationOnClose={{if
                  this.isHistoryInPanel
                  "slide-out-to-start"
                }}
                @panelAriaLabel={{this.defaultText "chat-history"}}
                @onOpenStart={{this.historyPanelOpening}}
                @onCloseEnd={{this.historyPanelClosed}}
              >
                <:body>
                  {{#if
                    (and
                      this.isHistoryInPanel
                      (or this.session.showHistory this.isHistoryPanelShown)
                    )
                  }}
                    {{#if (has-block "history")}}
                      {{yield to="history"}}
                    {{else}}
                      <SessionShellHistory @shell={{this}} />
                    {{/if}}
                  {{/if}}
                </:body>
              </ChatPanel>
            {{/if}}
          </:panels>
        </ChatShell>
      {{else}}
        <Launcher
          @aiEnabled={{@aiEnabled}}
          @closedLabel={{this.closedLabel}}
          @onToggle={{this.open}}
        />
      {{/if}}
    </div>
  </template>
}
