/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { modifier } from 'ember-modifier';
import Button from '../button.gts';
import InputSendControl from './input-send-control.gts';
import Launcher from './launcher.gts';
import ChatShell from './chat-shell.gts';
import Processing from './processing.gts';
import PromptLine from './prompt-line.gts';
import PromptLineShell from './prompt-line-shell.gts';
import ChatHistory from './chat-history.gts';
import ChatHistoryHeader from './chat-history-header.gts';
import ChatHistoryToolbar from './chat-history-toolbar.gts';
import ChatHistoryContent from './chat-history-content.gts';
import ChatHistoryPanel from './chat-history-panel.gts';
import ChatHistoryDeletePanel from './chat-history-delete-panel.gts';
import Close from '../icons/close.ts';
import RecentlyViewed from '../icons/recently-viewed.ts';
import Edit from '../icons/edit.ts';
import TrashCan from '../icons/trash-can.ts';
import { textDefaults } from '../../utils/translator.ts';
import './session-shell.scss';

import type { ChatHistoryItemAction } from './chat-history-panel-item.gts';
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
     * Replaces the history panel. It's shown while the session's `showHistory`
     * is `true`.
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
    delete: 'Delete',
    placeholder: 'Type a message…',
    rename: 'Rename',
    stopped: '(stopped)',
  });

  @service('carbon.ai-chat-session') declare sessions: ChatSessionService;

  #promptLine?: PromptLineApi;

  get session(): ChatSession {
    return this.sessions.for(this.args.instanceId);
  }

  /**
   * Which history item (if any) is mid-rename or mid-delete-confirm.
   * Transient view state owned by `SessionShell` itself, not the
   * session - same category as `historyItems`' selection/name/id data
   * being host-owned but the *UI* of editing them being local (mirrors
   * the pre-existing `chat-history.gjs.md` docs demo's own
   * `renamingId`/`deletingId` tracked fields).
   */
  @tracked renamingId: string | null = null;
  @tracked deletingId: string | null = null;

  // Cached, so every item gets the same array.
  @cached
  get historyItemActions(): ChatHistoryItemAction[] {
    return [
      { text: this.defaultText('rename'), icon: Edit },
      {
        text: this.defaultText('delete'),
        icon: TrashCan,
        delete: true,
        divider: true,
      },
    ];
  }

  // `renamingId`/`deletingId` live on `SessionShell` itself, which is never
  // remounted, while `ChatShell` only renders `<:history>` content (this
  // `ChatHistory` assembly included) while `showHistory` is true - so the
  // panel's own contents are destroyed/recreated on every open/close, but
  // without this modifier the two fields would silently survive the
  // round-trip and reopen straight into a stale rename/delete-confirm view.
  // Attached directly to the default `ChatHistory` assembly so it fires on
  // every path that can close the panel (the header's toggle button, the
  // shell's own close button, `newChat()`) without needing to intercept
  // each call site individually.
  resetHistoryEditState = modifier(() => {
    return () => {
      this.renamingId = null;
      this.deletingId = null;
    };
  });

  get hasDraft(): boolean {
    return this.session.draft.trim().length > 0;
  }

  setPromptLine = (promptLine: PromptLineApi): void => {
    this.#promptLine = promptLine;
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

  // Only ever invoked while the panel is showing (both call sites - the
  // header close button and `newChat()` below - only exist/act while
  // `session.showHistory` is already true), so `toggleHistory()` is
  // exactly "close it" here - and, unlike setting `showHistory` directly,
  // it also fires `emit('change:history', ...)` and persists the change,
  // consistent with every other session mutation.
  closeHistory = (): void => {
    this.session.toggleHistory();
  };

  newChat = (): void => {
    this.session.restart();
    this.closeHistory();
  };

  selectHistoryItem = (detail: { itemId?: string }): void => {
    if (detail.itemId) {
      this.args.onHistoryItemSelect?.(detail.itemId);
    }
  };

  handleHistoryMenuAction = (detail: {
    action?: string;
    itemId?: string;
  }): void => {
    if (!detail.itemId) {
      return;
    }

    if (detail.action === this.defaultText('rename')) {
      this.renamingId = detail.itemId;
    } else if (detail.action === this.defaultText('delete')) {
      this.deletingId = detail.itemId;
    }
  };

  saveHistoryItemRename = (itemId: string, newName: string): void => {
    this.renamingId = null;
    this.args.onHistoryItemRename?.(itemId, newName);
  };

  cancelHistoryItemRename = (): void => {
    this.renamingId = null;
  };

  confirmHistoryItemDelete = (detail: { itemId?: string }): void => {
    this.deletingId = null;

    if (detail.itemId) {
      this.args.onHistoryItemDelete?.(detail.itemId);
    }
  };

  cancelHistoryItemDelete = (): void => {
    this.deletingId = null;
  };

  <template>
    <div ...attributes>
      {{#if this.session.open}}
        <ChatShell
          @aiEnabled={{@aiEnabled}}
          @showHistory={{this.session.showHistory}}
          @showWorkspace={{this.session.showWorkspace}}
          @messagesAriaLabel={{@messagesAriaLabel}}
        >
          <:header>
            {{yield to="header"}}
            <Button
              @kind="ghost"
              @hasIconOnly={{true}}
              @autoAlign={{true}}
              @size="sm"
              @iconDescription={{this.defaultText "chat-history"}}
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
              {{on "click" this.session.toggleOpen}}
            >
              <Close @size="16" />
            </Button>
          </:header>
          <:history>
            {{#if (has-block "history")}}
              {{yield to="history"}}
            {{else}}
              <ChatHistory {{this.resetHistoryEditState}}>
                <:header>
                  <ChatHistoryHeader
                    @showCloseAction={{true}}
                    @onClose={{this.closeHistory}}
                  />
                </:header>
                <:toolbar>
                  <ChatHistoryToolbar @onNewChat={{this.newChat}} />
                </:toolbar>
                <:content>
                  <ChatHistoryContent @resultsCount={{@historyItems.length}}>
                    <ChatHistoryPanel as |Items|>
                      <Items as |Item|>
                        {{#each @historyItems as |item|}}
                          <Item
                            @id={{item.id}}
                            @name={{item.name}}
                            @selected={{eq item.id @selectedHistoryItemId}}
                            @rename={{eq item.id this.renamingId}}
                            @actions={{this.historyItemActions}}
                            @onSelect={{this.selectHistoryItem}}
                            @onMenuAction={{this.handleHistoryMenuAction}}
                            @onRenameSave={{fn
                              this.saveHistoryItemRename
                              item.id
                            }}
                            @onRenameCancel={{this.cancelHistoryItemRename}}
                          />
                        {{/each}}
                      </Items>
                    </ChatHistoryPanel>
                  </ChatHistoryContent>
                  {{! A sibling of ChatHistoryContent (not of ChatHistory) so it lands inside ChatHistory's own position:relative root - see the class doc above. }}
                  {{#if this.deletingId}}
                    <ChatHistoryDeletePanel
                      @itemId={{this.deletingId}}
                      @onCancel={{this.cancelHistoryItemDelete}}
                      @onConfirm={{this.confirmHistoryItemDelete}}
                    />
                  {{/if}}
                </:content>
              </ChatHistory>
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
        </ChatShell>
      {{else}}
        <Launcher
          @aiEnabled={{@aiEnabled}}
          @closedLabel={{this.closedLabel}}
          @onToggle={{this.session.toggleOpen}}
        />
      {{/if}}
    </div>
  </template>
}
