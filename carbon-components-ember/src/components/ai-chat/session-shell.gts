/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { concat } from '@ember/helper';
import { guidFor } from '@ember/object/internals';
import { renderSettled } from '@ember/renderer';
import { service } from '@ember/service';
import { waitForPromise } from '@ember/test-waiters';
import { modifier } from 'ember-modifier';
import { Announcer, AnnouncerContext } from './-announcer.ts';
import { fitsHistory, observeShellWidths } from './-chat-shell-layout.ts';
import { loadCodeMirrorRuntime } from './-code-snippet/codemirror-loader.ts';
import SessionShellActions from './-session-shell-actions.gts';
import SessionShellAddFiles from './-session-shell-add-files.gts';
import SessionShellHistory from './-session-shell-history.gts';
import SessionShellMessage from './-session-shell-message.gts';
import { spokenText } from './-spoken-text.ts';
import ChatHeader from './chat-header.gts';
import ChatPanel from './chat-panel.gts';
import ChatShell from './chat-shell.gts';
import ErrorMessage from './error-message.gts';
import FileUploads from './file-uploads.gts';
import InputSendControl from './input-send-control.gts';
import Launcher from './launcher.gts';
import MessagesShell from './messages-shell.gts';
import PromptLine from './prompt-line.gts';
import PromptLineShell from './prompt-line-shell.gts';
import captureElement from '../../modifiers/capture-element.ts';
import { ContextProvider } from '../../utils/context.ts';
import { hasFocus, keepFocus } from '../../utils/keep-focus.ts';
import { stopKey } from '../../utils/keyboard.ts';
import { nextIndex } from '../../utils/roving-focus.ts';
import { appLocale, textDefaults } from '../../utils/translator.ts';
import './session-shell.scss';

import type { WithBoundArgs } from '@glint/template';
import type { ChatShellSignature } from './chat-shell.gts';
import type { FileRemoveEventDetail } from './file-uploads.gts';
import type { PromptLineApi } from './prompt-line.gts';
import type ChatSessionService from '../../services/ai-chat-session.ts';
import type {
  ChatMessage,
  ChatSession,
  ChatUploadConfig,
  RefusedFile,
} from '../../services/ai-chat-session.ts';

const SIZE_UNITS = ['byte', 'kilobyte', 'megabyte', 'gigabyte', 'terabyte'];

function formatFileSize(bytes: number, locale?: string): string {
  const power = Math.min(
    Math.floor(Math.log2(Math.max(bytes, 1)) / 10),
    SIZE_UNITS.length - 1,
  );

  return new Intl.NumberFormat(locale ?? 'en', {
    style: 'unit',
    unit: SIZE_UNITS[power],
    maximumFractionDigits: 1,
  }).format(bytes / 1024 ** power);
}

export type SessionShellHistoryItem = {
  id: string;
  name: string;
};

export interface SessionShellSignature {
  Element: HTMLDivElement;
  Args: {
    /** Enables AI-specific theming on the launcher and shell. */
    aiEnabled?: boolean;
    /** Shows a frame border around the open chat. */
    showFrame?: ChatShellSignature['Args']['showFrame'];
    /**
     * The corners of a chat with a frame.
     * @default 'square'
     */
    cornerAll?: ChatShellSignature['Args']['cornerAll'];
    /**
     * Names the assistant beside its messages and to screen readers, which hear
     * "Assistant said" before an answer.
     * @default 'Assistant'
     */
    assistantName?: string;
    /** The URL of the assistant's picture, a square one. Defaults to an icon. */
    assistantAvatarUrl?: string;
    /**
     * Aria label for the closed launcher button.
     * @default 'Open chat'
     */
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
     * The past chats the history lists, which the app keeps, not the session.
     * Without them, not even an empty array, or a `history` block, there's no
     * history and no button for it.
     */
    historyItems?: SessionShellHistoryItem[];
    /** Id of the currently-selected history item. */
    selectedHistoryItemId?: string;
    /**
     * Called with the item's id when a chat in the history is selected. Show it
     * with the session's `load()`.
     */
    onHistoryItemSelect?: (id: string) => void;
    /** Called with the item's id and the new name when a chat in the history is renamed. */
    onHistoryItemRename?: (id: string, name: string) => void;
    /** Called with the item's id when deleting a chat in the history is confirmed. */
    onHistoryItemDelete?: (id: string) => void;
    /**
     * Called when the history's New chat button is clicked, in place of
     * restarting the session, so the app can keep the chat first.
     */
    onNewChat?: () => void;
    /**
     * Lets the user send files, with a button beside the input that adds them.
     * Its `onFileUpload` uploads each one before the message is sent, and the
     * message's `attachments` has what it resolved with.
     */
    upload?: ChatUploadConfig;
  };
  Blocks: {
    /**
     * The header, shown while open. `<Header />` is a `ChatHeader` with the
     * history and close buttons at its end, which is also what shows without
     * the block. Anything else needs its own way to close the chat: the
     * session's `toggleOpen()`.
     */
    header: [
      Header: WithBoundArgs<typeof ChatHeader, 'overflow' | 'windowActions'>,
    ];
    /**
     * Shown in place of the messages while there are none, as upstream's home
     * screen: a greeting, or prompts to start with. `send` sends one and
     * focuses the input.
     */
    homeScreen: [send: (prompt: string) => void];
    /**
     * Draws each message. `<Message />` draws it as it would be without the
     * block. Give it content to replace the message's text, an `attachment`
     * block to replace the files sent with it, and `reasoning` and `footer`
     * blocks to add to it. Without the block, an answer is Markdown.
     */
    message: [
      message: ChatMessage,
      Message: WithBoundArgs<
        typeof SessionShellMessage,
        'message' | 'contentId' | 'assistantName' | 'assistantAvatarUrl'
      >,
    ];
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
 * A whole chat: `Launcher` while closed, `ChatShell`, `MessagesShell` and
 * `PromptLine` while open, wired to the session `@instanceId` names. Only this
 * component reads the `carbon.ai-chat-session` service: the ones it renders get
 * the session's state as arguments. It covers the core of `@carbon/ai-chat`'s
 * React `AppShell`: sending text and files, streaming and stopping, history and
 * several chats on a page. There are no custom panels and no handing over to a
 * human agent.
 *
 * Screen readers hear each answer once it's done, also one that came while the
 * chat was closed, as it opens.
 *
 * The session owns whether the history shows and starting a new chat; the app
 * owns the list of past chats, as with upstream's `customLoadHistory`.
 */
export default class SessionShell extends Component<SessionShellSignature> {
  announcer = new Announcer(this, 3);
  announcerScope = new ContextProvider(AnnouncerContext, () => this.announcer);
  // For what goes wrong, which mustn't wait.
  alerter = new Announcer(this, 2);

  defaultText = textDefaults(this, 'ai-chat.session-shell', {
    'add-files': 'Add files to upload',
    'assistant-name': 'Assistant',
    'chat-history': 'Chat history',
    'close-chat': 'Close chat',
    'closed-label': 'Open chat',
    placeholder: 'Type a message…',
    'scroll-to-bottom': 'Scroll to bottom',
    'upload-error': 'File upload error',
    'upload-error-recovery': 'Remove the attachment and try again.',
  });

  uploadErrorText = textDefaults<
    'upload-error-with-name',
    { fileName: string }
  >(
    this,
    'ai-chat.session-shell',
    (_, { fileName }) => `File upload error: ${fileName}`,
  );

  refusedText = textDefaults<
    RefusedFile['reason'],
    { fileName: string; maxFiles: number; maxSize: string }
  >(
    this,
    'ai-chat.session-shell',
    (reason, { fileName, maxFiles, maxSize }) => {
      if (reason === 'too-many') {
        return `You can attach at most ${maxFiles} ${maxFiles === 1 ? 'file' : 'files'}.`;
      }

      return reason === 'too-large'
        ? `${fileName} is larger than ${maxSize}.`
        : `${fileName} is not a supported file type.`;
    },
  );

  #locale = appLocale(this);

  saidText = textDefaults<
    'assistant-said' | 'you-said',
    { assistantName: string }
  >(this, 'ai-chat.session-shell', (id, { assistantName }) =>
    id === 'you-said' ? 'You said' : `${assistantName} said`,
  );

  @service('carbon.ai-chat-session') declare sessions: ChatSessionService;

  id = guidFor(this);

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

  get assistantName(): string {
    return this.args.assistantName ?? this.defaultText('assistant-name');
  }

  // Once per answer, when it's done.
  announceAnswer = modifier((row: HTMLElement, [message]: [ChatMessage]) => {
    if (!message.streaming && this.session.takeUnannounced(message.id)) {
      void this.#announceAnswer(message, row);
    }
  });

  async #announceAnswer(message: ChatMessage, row: HTMLElement) {
    // Code shows once its editor has loaded.
    if (row.querySelector('.cds-aichat-code-snippet')) {
      await waitForPromise(loadCodeMirrorRuntime()).catch(() => null);
    }

    this.#announce(message, row);
  }

  #announce(message: ChatMessage, row: HTMLElement) {
    this.announcer.announce(() => {
      const text = spokenText(row);

      return text && `${this.said(message)} ${text}`;
    });
  }

  said = ({ role }: ChatMessage): string =>
    this.saidText(role === 'user' ? 'you-said' : 'assistant-said', {
      assistantName: this.assistantName,
    });

  // Its text and the files sent with it.
  contentIds = ({ id, attachments }: ChatMessage): string => {
    const contentId = `${this.id}-${id}-content`;

    return attachments?.length ? `${contentId} ${contentId}-files` : contentId;
  };

  get newestMessage(): ChatMessage | undefined {
    return this.session.messages.at(-1);
  }

  // As upstream's chat: each message has a button only the keyboard finds, the
  // arrow keys move between them, and Escape goes to the input. Not the message
  // itself, which a screen reader would read again as anything in it gets the
  // focus. The newest one's is a tab stop, so that any browser can scroll the
  // messages from the keyboard. Its text is the button's description, not part
  // of the name, which would read each message twice.
  moveFromMessage = (event: KeyboardEvent): void => {
    if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) {
      return;
    }

    if (event.key === 'Escape') {
      stopKey(event);
      this.#focusInput();

      return;
    }

    const handles = [
      ...(this.#element?.querySelectorAll<HTMLElement>(
        '.cds-aichat-session-shell__message-handle',
      ) ?? []),
    ];
    const current = handles.indexOf(event.currentTarget as HTMLElement);
    const next = handles[nextIndex(event.key, current, handles.length) ?? -1];

    if (next) {
      event.preventDefault();
      next.focus({ preventScroll: true });
      next.parentElement?.scrollIntoView({ block: 'nearest' });
    }
  };

  readAloud = (message: ChatMessage, event: Event): void => {
    this.#announce(
      message,
      (event.currentTarget as HTMLElement).parentElement!,
    );
  };

  // A failed file alone is nothing to send, as in upstream's chat.
  get hasInput(): boolean {
    const { draft, uploads } = this.session;

    return draft.trim().length > 0 || uploads.some((upload) => !upload.isError);
  }

  /** What to say above the input about the files that aren't sent. */
  get uploadErrors(): { id: string; title: string; description: string }[] {
    const failed = this.session.uploads
      .filter((upload) => upload.isError)
      .map(({ id, file, errorMessage }) => ({
        id,
        title: this.uploadErrorText('upload-error-with-name', {
          fileName: file.name,
        }),
        description: `${errorMessage} ${this.defaultText('upload-error-recovery')}`,
      }));

    return this.refusal
      ? [
          {
            id: 'refusal',
            title: this.defaultText('upload-error'),
            description: this.refusal,
          },
          ...failed,
        ]
      : failed;
  }

  get hasFailedUploads(): boolean {
    return this.session.uploads.some((upload) => upload.isError);
  }

  get refusal(): string {
    const messages = this.session.refusedFiles.map(
      ({ file, reason, config: { maxFiles = 0, maxFileSizeBytes = 0 } }) =>
        this.refusedText(reason, {
          fileName: file.name,
          maxFiles,
          maxSize: formatFileSize(maxFileSizeBytes, this.#locale()),
        }),
    );

    // Once for all the files over the limit.
    return [...new Set(messages)].join(' ');
  }

  // Upstream only announces it.
  announceRefusal = modifier((_: HTMLElement, [refusal]: [string]) => {
    this.alerter.announce(refusal);
  });

  uploadFailureText = ({ messages }: { messages: string[] }): string =>
    [
      `${this.defaultText('upload-error')}.`,
      ...messages,
      this.defaultText('upload-error-recovery'),
    ].join(' ');

  // Adding or removing a file can disable or take away the button that had the
  // focus.
  addFiles = (files: File[], upload: ChatUploadConfig): void => {
    this.session.addFiles(files, upload);
    this.#focusInput();
  };

  removeFile = ({ fileId }: FileRemoveEventDetail): void => {
    this.session.removeFile(fileId);
    this.#focusInput();
  };

  setElement = (element: HTMLElement): void => {
    this.#element = element;
  };

  setPromptLine = (promptLine: PromptLineApi): void => {
    this.#promptLine = promptLine;

    if (this.#focusOnReady) {
      this.#focusOnReady = false;
      this.#focusInput();
    }
  };

  #focusInput() {
    // A read-only chat's can't take it.
    if (this.session.isReadonly) {
      (this.#button('history') ?? this.#button('close'))?.focus();
    } else {
      this.#promptLine?.focus();
    }
  }

  #button(name: 'close' | 'history') {
    return this.#element?.querySelector<HTMLElement>(
      `.cds-aichat-session-shell__${name}-button`,
    );
  }

  // A `history` block also makes one, which only the template can tell.
  get hasHistoryItems() {
    return this.args.historyItems !== undefined;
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
    this.#focusInput();
  };

  sendPrompt = (prompt: string): void => {
    this.session.send(prompt);
    this.#focusInput();
  };

  stopStreaming = (): void => {
    this.session.cancelStreaming();
    this.#focusInput();
  };

  get closedLabel(): string {
    return this.args.closedLabel ?? this.defaultText('closed-label');
  }

  // Only called while the history shows, so toggling closes it. Unlike setting
  // `showHistory`, that emits the change and persists it.
  closeHistory = (): void => {
    this.keepFocus(this.session.toggleHistory, () => this.#button('history'));
  };

  // For a panel whose opener can't take the focus back, such as one restored
  // with the session.
  focusFallback = (): void => {
    const historyButton = this.#button('history');

    if (historyButton) {
      historyButton.focus();
    } else {
      this.#focusInput();
    }
  };

  // As in upstream's demo, a panel closes to show the chat, and a history
  // beside it stays.
  selectChat = (id: string): void => {
    this.args.onHistoryItemSelect?.(id);

    if (this.isHistoryInPanel) {
      this.closeHistory();
    }
  };

  newChat = (): void => {
    if (this.args.onNewChat) {
      this.args.onNewChat();
    } else {
      this.session.restart();
    }

    if (this.isHistoryInPanel) {
      this.session.toggleHistory();
    }

    // Rendered, as the input can't take the focus while the panel covers it.
    void waitForPromise(renderSettled().then(() => this.#focusInput()));
  };

  <template>
    <div
      class="cds-aichat-session-shell"
      ...attributes
      {{captureElement this.setElement}}
    >
      {{this.announcerScope.start}}
      {{#each this.announcer.regions key="@index" as |announcement|}}
        <div
          class="cds--visually-hidden"
          aria-live="polite"
        >{{announcement}}</div>
      {{/each}}
      {{#each this.alerter.regions key="@index" as |alert|}}
        <div class="cds--visually-hidden" aria-live="assertive">{{alert}}</div>
      {{/each}}
      {{#if this.session.open}}
        {{#let (or (has-block "history") this.hasHistoryItems) as |hasHistory|}}
          <ChatShell
            @aiEnabled={{@aiEnabled}}
            @showFrame={{@showFrame}}
            @cornerAll={{@cornerAll}}
            @contentMaxWidth={{true}}
            @showHistory={{and hasHistory this.session.showHistory}}
            @showWorkspace={{this.session.showWorkspace}}
            @messagesAriaLabel={{@messagesAriaLabel}}
            @historyShownAnnouncement=""
            @historyHiddenAnnouncement=""
            @onPanelFocusFallback={{this.focusFallback}}
            {{this.observeHistoryFit}}
          >
            <:header>
              {{~#let
                (component
                  ChatHeader
                  overflow=true
                  windowActions=(component
                    SessionShellActions shell=this hasHistory=hasHistory
                  )
                )
                as |Header|
              ~}}
                {{~#if (has-block "header")~}}
                  {{~yield Header to="header"~}}
                {{~else~}}
                  <Header />
                {{~/if~}}
              {{~/let~}}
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
              {{#if
                (and
                  (has-block "homeScreen") (not this.session.messages.length)
                )
              }}
                <div class="cds-aichat-session-shell__home-screen">
                  {{~yield this.sendPrompt to="homeScreen"~}}
                </div>
              {{else}}
                <MessagesShell
                  @scrollDownButtonLabel={{this.defaultText "scroll-to-bottom"}}
                  as |row|
                >
                  {{#each this.session.messages key="id" as |message|}}
                    <div
                      id="{{this.id}}-{{message.id}}"
                      class="cds-aichat-session-shell__message cds-aichat-session-shell__message--{{message.role}}"
                      {{row
                        messageId=message.id
                        pinnable=(eq message.role "user")
                        response=(eq message.role "assistant")
                        streaming=message.streaming
                      }}
                      {{this.announceAnswer message}}
                    >
                      <button
                        type="button"
                        class="cds-aichat-session-shell__message-handle cds--visually-hidden"
                        tabindex={{if (eq message this.newestMessage) "0" "-1"}}
                        aria-label={{this.said message}}
                        aria-describedby={{this.contentIds message}}
                        {{on "click" (fn this.readAloud message)}}
                        {{on "keydown" this.moveFromMessage}}
                      ></button>
                      {{#let
                        (component
                          SessionShellMessage
                          message=message
                          contentId=(concat this.id "-" message.id "-content")
                          assistantName=this.assistantName
                          assistantAvatarUrl=@assistantAvatarUrl
                        )
                        as |Message|
                      }}
                        {{#if (has-block "message")}}
                          {{yield message Message to="message"}}
                        {{else}}
                          <Message />
                        {{/if}}
                      {{/let}}
                    </div>
                  {{/each}}
                </MessagesShell>
              {{/if}}
            </:messages>
            <:input>
              <div
                class="cds-aichat-session-shell__input"
                {{this.announceRefusal this.refusal}}
              >
                <PromptLineShell
                  @rounded={{true}}
                  @disabled={{this.session.isReadonly}}
                  @hasFileUploads={{gt this.session.uploads.length 0}}
                  @hasError={{this.hasFailedUploads}}
                >
                  <:fileUploads>
                    {{#if (or @upload this.session.uploads.length)}}
                      <FileUploads
                        @uploads={{this.session.uploads}}
                        @getFileUploadFailureText={{this.uploadFailureText}}
                        @onRemove={{this.removeFile}}
                      />
                    {{/if}}
                  </:fileUploads>
                  <:fieldMessaging>
                    {{#each this.uploadErrors key="id" as |error|}}
                      <ErrorMessage
                        @title={{error.title}}
                        @description={{error.description}}
                      />
                    {{/each}}
                  </:fieldMessaging>
                  <:messageActions>
                    {{#if @upload}}
                      <SessionShellAddFiles
                        @shell={{this}}
                        @upload={{@upload}}
                      />
                    {{/if}}
                  </:messageActions>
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
                      @hasValidInput={{this.hasInput}}
                      @disabled={{this.session.isReadonly}}
                      @disableSend={{not this.session.canSend}}
                      @isStopStreamingButtonVisible={{this.session.isStreaming}}
                      @onSend={{this.sendMessage}}
                      @onStopStreaming={{this.stopStreaming}}
                    />
                  </:sendControl>
                </PromptLineShell>
              </div>
            </:input>
            <:panels>
              {{#if (and hasHistory this.isHistoryMeasured)}}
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
                  class="cds-aichat-session-shell__history-panel"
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
        {{/let}}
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
