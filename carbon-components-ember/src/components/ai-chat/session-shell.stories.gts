import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { trackedMap } from '@ember/reactive/collections';
import { service } from '@ember/service';
import { expect, fn as spy, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import ChatButton from './chat-button.gts';
import FeedbackButtons from './feedback-buttons.gts';
import SessionShell from './session-shell.gts';
import { afterRender } from '../../utils/after-render.ts';

import '#storybook/styles/ai-chat/session-shell.css';

import type Owner from '@ember/owner';
import type ChatSessionService from '../../services/ai-chat-session.ts';
import type {
  ChatMessage,
  ChatSession,
  ChatUploadConfig,
} from '../../services/ai-chat-session.ts';
import type {
  SessionShellHistoryItem,
  SessionShellSignature,
} from './session-shell.gts';

// `@carbon/ai-chat-components` has no `SessionShell`: it is this addon's
// Ember-native equivalent of `@carbon/ai-chat`'s React `AppShell`, so these
// stories are based on the docs-app page, titled like upstream's other AI
// Chat components (`AI Chat/Session shell`).
//
// Isolation: `carbon.ai-chat-session` is an app-wide registry, and
// ember-storybook can reuse one app across story renders, so every render
// here drives its own `ChatSession` through a fresh, unique `@instanceId`
// (the base render and each `Story.test` render never share messages, draft
// or open state). Each host component unregisters its `'send'` listener and
// stops any in-flight simulated reply on teardown (`registerDestructor`), as
// `on()`/`off()` are manual by design.
//
// Persistence: only `WithPersistence` calls `enablePersistence()`, writing to
// `sessionStorage` under its own dedicated key (`PERSISTENCE_KEY` below),
// so it can't leak into any other story. It has no interaction test because
// a restored session can legitimately start open or closed.

const REPLY = 'This is a simulated streamed reply from the host application.';
const PERSISTENCE_KEY = 'storybook:ai-chat/session-shell/with-persistence';

let renderCount = 0;
const uniqueId = (prefix: string) => `${prefix}-${++renderCount}`;

interface PastChat extends SessionShellHistoryItem {
  messages: ChatMessage[];
}

const pastChat = (id: string, name: string, texts: string[]): PastChat => ({
  id,
  name,
  messages: texts.map((text, index) => ({
    id: `${id}-${index}`,
    role: index % 2 ? 'assistant' : 'user',
    text,
  })),
});

const PAST_CHATS = [
  pastChat('trip', 'Trip planning', [
    'What should I see in Porto?',
    'The Ribeira district, the Livraria Lello and the Dom Luís I Bridge.',
  ]),
  pastChat('recipe', 'Recipe ideas', [
    'What can I cook with leeks?',
    'A leek and potato soup, or a quiche.',
  ]),
];

interface HostArgs {
  instanceId: string;
  persistenceKey?: string;
  welcome?: string;
  withHistory?: boolean;
  aiEnabled?: boolean;
  closedLabel?: string;
  messagesAriaLabel?: string;
  upload?: ChatUploadConfig;
  onSend?: (message: ChatMessage) => void;
}

/**
 * Plays the host application's part: listens for the session's `'send'`
 * event and streams a simulated reply back through `receive()`/
 * `appendChunk()`/`finalizeStreaming()`, checking `getAbortSignal()` between
 * chunks so the stop button (`cancelStreaming()`) breaks the loop. Also keeps
 * the past chats, which is the host's part too.
 */
class SessionShellHost extends Component<{ Args: HostArgs }> {
  @service('carbon.ai-chat-session') declare sessions: ChatSessionService;

  @tracked chats = PAST_CHATS;
  @tracked chatId?: string;

  session: ChatSession;

  constructor(owner: Owner, args: HostArgs) {
    super(owner, args);
    this.session = this.sessions.for(args.instanceId);

    // Restoring/seeding reads and then writes the session's tracked state,
    // which mustn't happen inside the render that constructs this component
    // (Ember's backtracking-rerender assertion), so it's deferred.
    afterRender(this, () => {
      const restored = args.persistenceKey
        ? this.session.enablePersistence(
            window.sessionStorage,
            args.persistenceKey,
          )
        : false;

      if (!restored && args.welcome) {
        this.session.receive(args.welcome);
      }
    });

    this.session.on('send', this.reply);
    registerDestructor(this, () => {
      this.session.off('send', this.reply);
      this.session.cancelStreaming();

      if (args.persistenceKey) {
        this.session.disablePersistence();
      }
    });
  }

  reply = (message: ChatMessage) => {
    this.args.onSend?.(message);
    void this.streamReply();
  };

  async streamReply() {
    const response = this.session.receive('', { streaming: true });
    const signal = this.session.getAbortSignal(response.id);
    const words = REPLY.split(' ');

    for (const [index, word] of words.entries()) {
      await new Promise((resolve) => setTimeout(resolve, 60));

      if (signal?.aborted || this.isDestroying) {
        return;
      }

      this.session.appendChunk(response.id, (index > 0 ? ' ' : '') + word);
    }

    this.session.finalizeStreaming(response.id);
  }

  // Before another chat takes its place.
  keepChat() {
    this.session.cancelStreaming();

    const { messages } = this.session;
    const question = messages.find(({ role }) => role === 'user');
    // By its first message, as a session restored after a reload has no id.
    const kept = this.chats.find(
      (chat) => chat.messages[0]?.id === messages[0]?.id,
    );

    if (kept) {
      this.chats = this.chats.map((chat) =>
        chat === kept ? { ...chat, messages } : chat,
      );
    } else if (question) {
      this.chats = [
        { id: question.id, name: question.text, messages },
        ...this.chats,
      ];
    }
  }

  selectChat = (id: string) => {
    this.keepChat();
    this.chatId = id;
    this.session.load(this.chats.find((chat) => chat.id === id)!.messages);
  };

  startChat = () => {
    this.keepChat();
    this.chatId = undefined;
    this.session.restart();
  };

  renameChat = (id: string, name: string) => {
    this.chats = this.chats.map((chat) =>
      chat.id === id ? { ...chat, name } : chat,
    );
  };

  deleteChat = (id: string) => {
    this.chats = this.chats.filter((chat) => chat.id !== id);

    if (id === this.chatId) {
      this.chatId = undefined;
      this.session.restart();
    }
  };

  <template>
    {{#if @withHistory}}
      <SessionShell
        @instanceId={{@instanceId}}
        @aiEnabled={{@aiEnabled}}
        @closedLabel={{@closedLabel}}
        @messagesAriaLabel={{@messagesAriaLabel}}
        @historyItems={{this.chats}}
        @selectedHistoryItemId={{this.chatId}}
        @onHistoryItemSelect={{this.selectChat}}
        @onHistoryItemRename={{this.renameChat}}
        @onHistoryItemDelete={{this.deleteChat}}
        @onNewChat={{this.startChat}}
      />
    {{else}}
      <SessionShell
        @instanceId={{@instanceId}}
        @aiEnabled={{@aiEnabled}}
        @closedLabel={{@closedLabel}}
        @messagesAriaLabel={{@messagesAriaLabel}}
        @upload={{@upload}}
      />
    {{/if}}
  </template>
}

const PROMPTS = ['Plan a trip to Lisbon', 'Find a recipe for tonight'];

/** The same host, with a chat of its own look that's open from the start. */
class CustomContentHost extends SessionShellHost {
  // The answers the user liked, or didn't.
  feedback = trackedMap<string, boolean>();

  constructor(owner: Owner, args: HostArgs) {
    super(owner, args);
    afterRender(this, () => {
      this.session.open = true;
    });
  }

  rate = (id: string, isPositive: boolean) => {
    this.feedback.set(id, isPositive);
  };

  <template>
    <SessionShell
      @instanceId={{@instanceId}}
      @aiEnabled={{@aiEnabled}}
      @assistantName="Travel desk"
      @closedLabel={{@closedLabel}}
      @messagesAriaLabel={{@messagesAriaLabel}}
    >
      <:header as |Header|>
        <Header @headerTitle="Travel" @headerName="desk" />
      </:header>
      <:homeScreen as |send|>
        <div class="ai-chat-session-shell-story__home-screen">
          <h2>Where to next?</h2>
          {{#each PROMPTS key="@identity" as |prompt|}}
            <ChatButton
              @isQuickAction={{true}}
              {{on "click" (fn send prompt)}}
            >{{prompt}}</ChatButton>
          {{/each}}
        </div>
      </:homeScreen>
      <:message as |message Message|>
        <Message>
          <:footer>
            {{#if (and (eq message.role "assistant") (not message.streaming))}}
              {{#let (this.feedback.get message.id) as |isPositive|}}
                <FeedbackButtons
                  @isPositiveSelected={{eq isPositive true}}
                  @isNegativeSelected={{eq isPositive false}}
                  @onClick={{fn this.rate message.id}}
                />
              {{/let}}
            {{/if}}
          </:footer>
        </Message>
      </:message>
    </SessionShell>
  </template>
}

type StoryArgs = SessionShellSignature['Args'] & {
  onSend: (message: ChatMessage) => void;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Session shell',
  component: SessionShell,
  parameters: {
    docs: {
      description: {
        component:
          "`SessionShell` is a whole chat: this addon's `Launcher`, `ChatShell`, `MessagesShell` and `PromptLine`, wired to the `carbon.ai-chat-session` service, which holds the messages and whether the chat is open. Give each chat an `@instanceId` when a page has more than one.\n\nYour app writes the replies, as with upstream's `customSendMessage`: listen for the session's `send` event, then call `receive()`, `appendChunk()` as text arrives, and `finalizeStreaming()`. Check `getAbortSignal()` between chunks, so the stop button also stops your reply. These stories simulate one.\n\nAn answer is Markdown. To show more in one, such as a card, reasoning steps or feedback buttons, draw the messages in the `message` block. Greet the user in the `homeScreen` block, and give the chat a title in the `header` block, whose `<Header />` is a `ChatHeader` with the shell's own buttons. Screen readers hear each answer once it's done, and the arrow keys move between the messages.\n\nYour app keeps the past chats, and `@historyItems` lists them in the history, which a chat has only with it or a `history` block of your own. Show the chat a user selects with the session's `load()`, and take `@onNewChat` to keep the current one before you `restart()`. Pass `@upload` to let the user [send files](#anchor--ai-chat-session-shell--with-uploads). The `workspace` block is yours to fill, and the session's `toggleWorkspace()` shows it. Call the session's `enablePersistence()` to restore the conversation when the page reloads. It covers the core of `@carbon/ai-chat`'s React app shell: there are no custom panels and no handing over to a human agent.",
      },
    },
  },
  args: {
    closedLabel: 'Open chat',
    messagesAriaLabel: 'Chat messages',
    aiEnabled: false,
    onSend: spy(),
  },
  argTypes: {
    instanceId: { control: false },
    historyItems: { control: false },
    selectedHistoryItemId: { control: false },
    upload: { control: false },
  },
});

export const Default = meta.story({
  render: (args: StoryArgs) => {
    const instanceId = uniqueId('storybook-session-shell-default');

    return <template>
      <div class="ai-chat-session-shell-story__frame">
        <SessionShellHost
          @instanceId={{instanceId}}
          @welcome="Hello! How can I help?"
          @withHistory={{true}}
          @aiEnabled={{args.aiEnabled}}
          @closedLabel={{args.closedLabel}}
          @messagesAriaLabel={{args.messagesAriaLabel}}
          @onSend={{args.onSend}}
        />
      </div>
    </template>;
  },
});

Default.test(
  'sends a typed message and streams the host reply',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(canvas.getByRole('button', { name: 'Open chat' }));

    const input = await canvas.findByPlaceholderText('Type a message…');

    await userEvent.type(input, 'Plan a trip to Lisbon{Enter}');

    await expect(
      await canvas.findByText('Plan a trip to Lisbon'),
    ).toBeInTheDocument();
    await expect(args.onSend).toHaveBeenCalledWith(
      expect.objectContaining({ role: 'user', text: 'Plan a trip to Lisbon' }),
    );
    await waitFor(() => expect(canvas.getByText(REPLY)).toBeInTheDocument(), {
      timeout: 5000,
    });
  },
);

Default.test(
  'keeps the chat, and shows it again from the history',
  async ({ canvas, userEvent }) => {
    await userEvent.click(canvas.getByRole('button', { name: 'Open chat' }));
    await userEvent.type(
      await canvas.findByPlaceholderText('Type a message…'),
      'Plan a trip to Lisbon{Enter}',
    );
    await userEvent.click(canvas.getByRole('button', { name: 'Chat history' }));
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Recipe ideas' }),
    );
    // The messages fade back in as the history closes.
    await waitFor(() =>
      expect(
        canvas.getByText('A leek and potato soup, or a quiche.'),
      ).toBeVisible(),
    );
    await expect(canvas.queryByText('Hello! How can I help?')).toBeNull();

    // The history covers a chat this narrow, so selecting one closed it. Its
    // buttons stay until it has slid out.
    await waitFor(() =>
      expect(
        canvas.queryByRole('button', { name: 'Plan a trip to Lisbon' }),
      ).toBeNull(),
    );
    await userEvent.click(canvas.getByRole('button', { name: 'Chat history' }));
    await userEvent.click(
      await canvas.findByRole('button', { name: 'Plan a trip to Lisbon' }),
    );
    await waitFor(() =>
      expect(canvas.getByText('Hello! How can I help?')).toBeVisible(),
    );
  },
);

// docs-app's demo also enabled persistence; it's split out here so only this
// story touches `sessionStorage` (under `PERSISTENCE_KEY`).
export const WithPersistence = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "Calls `enablePersistence()`, so the conversation survives a real page reload (send a message, then reload this story). The history panel's item list is host-owned demo data, not something persistence restores on its own.",
      },
    },
  },
  render: (args: StoryArgs) => {
    const instanceId = uniqueId('storybook-session-shell-persistence');

    return <template>
      <div class="ai-chat-session-shell-story__frame">
        <SessionShellHost
          @instanceId={{instanceId}}
          @persistenceKey={{PERSISTENCE_KEY}}
          @welcome="Hello! How can I help?"
          @withHistory={{true}}
          @aiEnabled={{args.aiEnabled}}
          @closedLabel={{args.closedLabel}}
          @messagesAriaLabel={{args.messagesAriaLabel}}
          @onSend={{args.onSend}}
        />
      </div>
    </template>;
  },
});

/** Plays the server's part. It takes no empty files. */
const upload: ChatUploadConfig = {
  accept: 'image/*,.pdf',
  maxFileSizeBytes: 1024 ** 2,
  maxFiles: 3,
  onFileUpload: async (file, signal) => {
    await new Promise((resolve) => setTimeout(resolve, 600));

    if (!signal.aborted && !file.size) {
      throw new Error('The file is empty.');
    }
  },
};

export const WithUploads = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "`@upload` adds a button for files. Its `onFileUpload` sends each one to your server as soon as the user adds it. The message can be sent once they're all there, and has them in its `attachments`, with what `onFileUpload` resolved with, such as the file's `url`. If it throws, the user sees the error's message and removes the file. Files that don't fit `accept`, `maxFileSizeBytes` or `maxFiles` aren't added. This story takes three images or PDFs of up to 1 MB each.",
      },
    },
  },
  render: (args: StoryArgs) => {
    const instanceId = uniqueId('storybook-session-shell-uploads');

    return <template>
      <div class="ai-chat-session-shell-story__frame">
        <SessionShellHost
          @instanceId={{instanceId}}
          @welcome="Hello! Send me a picture or a PDF."
          @aiEnabled={{args.aiEnabled}}
          @closedLabel={{args.closedLabel}}
          @messagesAriaLabel={{args.messagesAriaLabel}}
          @upload={{upload}}
          @onSend={{args.onSend}}
        />
      </div>
    </template>;
  },
});

WithUploads.test(
  'sends a file, and refuses one that does not fit',
  async ({ canvas, canvasElement, userEvent, args }) => {
    await userEvent.click(canvas.getByRole('button', { name: 'Open chat' }));
    await canvas.findByRole('button', { name: 'Add files to upload' });
    await userEvent.upload(
      canvasElement.querySelector<HTMLInputElement>('input[type="file"]')!,
      [
        new File(['%PDF'], 'invoice.pdf', { type: 'application/pdf' }),
        new File(['x'.repeat(1024 ** 2 + 1)], 'scan.pdf', {
          type: 'application/pdf',
        }),
      ],
    );
    await expect(
      await canvas.findByText(/scan\.pdf is larger than 1 MB/, {
        selector: '.cds-aichat-error-message__text',
      }),
    ).toBeVisible();

    const send = canvas.getByRole('button', { name: 'Send' });

    await expect(send).toBeDisabled();
    await waitFor(() => expect(send).toBeEnabled(), { timeout: 5000 });
    await userEvent.click(send);
    await expect(args.onSend).toHaveBeenCalledWith(
      expect.objectContaining({
        attachments: [expect.objectContaining({ name: 'invoice.pdf' })],
      }),
    );
    await expect(
      await canvas.findByRole('list', { name: 'Attachments' }),
    ).toBeVisible();
  },
);

export const MultipleInstances = meta.story({
  parameters: {
    controls: { include: ['onSend'] },
    docs: {
      description: {
        story:
          "`@service('carbon.ai-chat-session')` is a registry keyed by id (see `ChatSessionService#for()`), not a single flat bag of state - passing a distinct `@instanceId` to each `SessionShell` isolates its messages, draft, panel state, and event-bus listeners from every other instance on the page. Sending in one never touches the other.",
      },
    },
  },
  // Each open shell renders a messages landmark, so each needs its own
  // `@messagesAriaLabel` (landmark-unique) - that label is the consumer's to
  // supply.
  render: (args: StoryArgs) => {
    const supportId = uniqueId('storybook-session-shell-support');
    const salesId = uniqueId('storybook-session-shell-sales');

    return <template>
      <div class="ai-chat-session-shell-story__row">
        <div class="ai-chat-session-shell-story__frame-small">
          <SessionShellHost
            @instanceId={{supportId}}
            @welcome="Hi, I'm the support widget."
            @closedLabel="Open support chat"
            @messagesAriaLabel="Support chat messages"
            @onSend={{args.onSend}}
          />
        </div>
        <div class="ai-chat-session-shell-story__frame-small">
          <SessionShellHost
            @instanceId={{salesId}}
            @welcome="Hi, I'm the sales widget."
            @closedLabel="Open sales chat"
            @messagesAriaLabel="Sales chat messages"
            @onSend={{args.onSend}}
          />
        </div>
      </div>
    </template>;
  },
});

MultipleInstances.test(
  'keeps each instance isolated',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(
      canvas.getByRole('button', { name: 'Open support chat' }),
    );
    await userEvent.click(
      canvas.getByRole('button', { name: 'Open sales chat' }),
    );

    await expect(
      canvas.getByText("Hi, I'm the support widget."),
    ).toBeInTheDocument();
    await expect(
      canvas.getByText("Hi, I'm the sales widget."),
    ).toBeInTheDocument();

    const [supportInput] =
      await canvas.findAllByPlaceholderText('Type a message…');

    await userEvent.type(supportInput!, 'Support question{Enter}');

    await expect(
      await canvas.findByText('Support question'),
    ).toBeInTheDocument();
    await expect(args.onSend).toHaveBeenCalledTimes(1);
    await waitFor(() => expect(canvas.getAllByText(REPLY)).toHaveLength(1), {
      timeout: 5000,
    });
  },
);

export const CustomContent = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'The `header` block gives the chat a title, before its close button. The `homeScreen` block shows until the first message, and yields a function that sends a prompt. The `message` block draws each message: `<Message />` as it would be without the block, and its own blocks replace the text or add to it. Here, a finished answer gets `FeedbackButtons` in the `footer`.',
      },
    },
  },
  render: (args: StoryArgs) => {
    const instanceId = uniqueId('storybook-session-shell-custom');

    return <template>
      <div class="ai-chat-session-shell-story__frame">
        <CustomContentHost
          @instanceId={{instanceId}}
          @aiEnabled={{args.aiEnabled}}
          @closedLabel={{args.closedLabel}}
          @messagesAriaLabel={{args.messagesAriaLabel}}
          @onSend={{args.onSend}}
        />
      </div>
    </template>;
  },
});

CustomContent.test(
  'sends a prompt from the home screen, and takes feedback on the answer',
  async ({ canvas, userEvent }) => {
    await userEvent.click(
      await canvas.findByRole('button', { name: PROMPTS[0] }),
    );
    await expect(canvas.getByPlaceholderText('Type a message…')).toHaveFocus();

    const like = await canvas.findByRole(
      'button',
      { name: 'Good response' },
      { timeout: 5000 },
    );

    await userEvent.click(like);
    await waitFor(() => expect(like).toHaveAttribute('aria-pressed', 'true'));
  },
);
