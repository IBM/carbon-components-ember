# Session shell

`SessionShell` is a whole chat: this addon's `Launcher`, `ChatShell`, `MessagesShell` and `PromptLine`, wired to the `carbon.ai-chat-session` service, which holds the messages and whether the chat is open. Give each chat an `@instanceId` when a page has more than one.

Your app writes the replies, as with upstream's `customSendMessage`: listen for the session's `send` event, then call `receive()`, `appendChunk()` as text arrives, and `finalizeStreaming()`. Check `getAbortSignal()` between chunks, so the stop button also stops your reply. These stories simulate one.

An answer is Markdown. To show more in one, such as a card, reasoning steps or feedback buttons, draw the messages in the `message` block. Greet the user in the `homeScreen` block, and give the chat a title in the `header` block, whose `<Header />` is a `ChatHeader` with the shell's own buttons. Screen readers hear each answer once it's done, and the arrow keys move between the messages.

Your app keeps the past chats, and `@historyItems` lists them in the history, which a chat has only with it or a `history` block of your own. Show the chat a user selects with the session's `load()`, and take `@onNewChat` to keep the current one before you `restart()`. Pass `@upload` to let the user [send files](#with-uploads). The `workspace` block is yours to fill, and the session's `toggleWorkspace()` shows it. Call the session's `enablePersistence()` to restore the conversation when the page reloads. It covers the core of `@carbon/ai-chat`'s React app shell: there are no custom panels and no handing over to a human agent.

```js
import { SessionShell } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@aiEnabled` | `boolean` |  | Enables AI-specific theming on the launcher and shell. |
| `@showFrame` | `boolean` |  | Shows a frame border around the open chat. |
| `@cornerAll` | `"round" \| "square"` | `'square'` | The corners of a chat with a frame. |
| `@assistantName` | `string` | `'Assistant'` | Names the assistant beside its messages and to screen readers, which hear "Assistant said" before an answer. |
| `@assistantAvatarUrl` | `string` |  | The URL of the assistant's picture, a square one. Defaults to an icon. |
| `@closedLabel` | `string` | `'Open chat'` | Aria label for the closed launcher button. |
| `@messagesAriaLabel` | `string` |  | Aria label for the messages region. |
| `@instanceId` | `string` |  | The id of the chat session to show, for a page with more than one chat: the service's `for(id)` returns the same session. Defaults to the page's default session. |
| `@historyItems` | `SessionShellHistoryItem[]` |  | The past chats the history lists, which the app keeps, not the session. Without them, not even an empty array, or a `history` block, there's no history and no button for it. |
| `@selectedHistoryItemId` | `string` |  | Id of the currently-selected history item. |
| `@onHistoryItemSelect` | `(id: string) => void` |  | Called with the item's id when a chat in the history is selected. Show it with the session's `load()`. |
| `@onHistoryItemRename` | `(id: string, name: string) => void` |  | Called with the item's id and the new name when a chat in the history is renamed. |
| `@onHistoryItemDelete` | `(id: string) => void` |  | Called with the item's id when deleting a chat in the history is confirmed. |
| `@onNewChat` | `() => void` |  | Called when the history's New chat button is clicked, in place of restarting the session, so the app can keep the chat first. |
| `@upload` | `ChatUploadConfig` |  | Lets the user send files, with a button beside the input that adds them. Its `onFileUpload` uploads each one before the message is sent, and the message's `attachments` has what it resolved with. |

## Blocks

- `<:header>`: The header, shown while open. `<Header />` is a `ChatHeader` with the history and close buttons at its end, which is also what shows without the block. Anything else needs its own way to close the chat: the session's `toggleOpen()`.
  - yields `Header` (component)
- `<:homeScreen>`: Shown in place of the messages while there are none, as upstream's home screen: a greeting, or prompts to start with. `send` sends one and focuses the input.
  - yields `send` (`(prompt: string) => void`)
- `<:message>`: Draws each message. `<Message />` draws it as it would be without the block. Give it content to replace the message's text, an `attachment` block to replace the files sent with it, and `reasoning` and `footer` blocks to add to it. Without the block, an answer is Markdown.
  - yields `message` (`ChatMessage`)
  - yields `Message` (component)
- `<:history>`: Replaces the history. It's shown while the session's `showHistory` is `true`: beside the messages, or in a panel while it doesn't fit there.
- `<:workspace>`: The workspace panel's content. The session's `toggleWorkspace()` shows and hides it.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { registerDestructor } from '@ember/destroyable';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { SessionShell } from 'carbon-components-ember/ai-chat';
import { afterRender } from '../utils/after-render.ts';

import type Owner from '@ember/owner';
import type { SessionShellHistoryItem } from 'carbon-components-ember/components/ai-chat/session-shell';
import type {
  ChatMessage,
  ChatSession,
  ChatUploadConfig,
} from 'carbon-components-ember/services/ai-chat-session';
import type ChatSessionService from 'carbon-components-ember/services/ai-chat-session';

const REPLY = 'This is a simulated streamed reply from the host application.';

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

const onSend = (...values: unknown[]) => console.log('onSend', ...values);

const instanceId = uniqueId('storybook-session-shell-default');

<template>
  <div class="ai-chat-session-shell-story__frame">
    <SessionShellHost
      @instanceId={{instanceId}}
      @welcome="Hello! How can I help?"
      @withHistory={{true}}
      @aiEnabled={{false}}
      @closedLabel="Open chat"
      @messagesAriaLabel="Chat messages"
      @onSend={{onSend}}
    />
  </div>
</template>

// app/utils/after-render.ts
import { isDestroyed, isDestroying } from '@ember/destroyable';

/**
 * Runs `callback` in a microtask, unless `destroyable` is torn down first.
 * Called during a render, that's once the render is done, so the callback
 * can write tracked state the render read (a child registering with its
 * parent). In an event handler, it's before the render that follows, for which
 * there's `renderSettled()`. Returns a function that cancels it.
 */
export function afterRender(
  destroyable: object,
  callback: () => void,
): () => void {
  let cancelled = false;

  queueMicrotask(() => {
    if (cancelled || isDestroying(destroyable) || isDestroyed(destroyable)) {
      return;
    }

    callback();
  });

  return () => {
    cancelled = true;
  };
}
```

### With Persistence

Calls `enablePersistence()`, so the conversation survives a real page reload (send a message, then reload this story). The history panel's item list is host-owned demo data, not something persistence restores on its own.

```gts
// As in an example above: PAST_CHATS, SessionShellHost, app/utils/after-render.ts.

import { registerDestructor } from '@ember/destroyable';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { SessionShell } from 'carbon-components-ember/ai-chat';
import { afterRender } from '../utils/after-render.ts';

import type Owner from '@ember/owner';
import type { SessionShellHistoryItem } from 'carbon-components-ember/components/ai-chat/session-shell';
import type {
  ChatMessage,
  ChatSession,
  ChatUploadConfig,
} from 'carbon-components-ember/services/ai-chat-session';
import type ChatSessionService from 'carbon-components-ember/services/ai-chat-session';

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

const onSend = (...values: unknown[]) => console.log('onSend', ...values);

const instanceId = uniqueId('storybook-session-shell-persistence');

<template>
  <div class="ai-chat-session-shell-story__frame">
    <SessionShellHost
      @instanceId={{instanceId}}
      @persistenceKey={{PERSISTENCE_KEY}}
      @welcome="Hello! How can I help?"
      @withHistory={{true}}
      @aiEnabled={{false}}
      @closedLabel="Open chat"
      @messagesAriaLabel="Chat messages"
      @onSend={{onSend}}
    />
  </div>
</template>
```

### With Uploads

`@upload` adds a button for files. Its `onFileUpload` sends each one to your server as soon as the user adds it. The message can be sent once they're all there, and has them in its `attachments`, with what `onFileUpload` resolved with, such as the file's `url`. If it throws, the user sees the error's message and removes the file. Files that don't fit `accept`, `maxFileSizeBytes` or `maxFiles` aren't added. This story takes three images or PDFs of up to 1 MB each.

```gts
// As in an example above: PAST_CHATS, SessionShellHost, app/utils/after-render.ts.

import { registerDestructor } from '@ember/destroyable';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { SessionShell } from 'carbon-components-ember/ai-chat';
import { afterRender } from '../utils/after-render.ts';

import type Owner from '@ember/owner';
import type { SessionShellHistoryItem } from 'carbon-components-ember/components/ai-chat/session-shell';
import type {
  ChatMessage,
  ChatSession,
  ChatUploadConfig,
} from 'carbon-components-ember/services/ai-chat-session';
import type ChatSessionService from 'carbon-components-ember/services/ai-chat-session';

const REPLY = 'This is a simulated streamed reply from the host application.';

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

const onSend = (...values: unknown[]) => console.log('onSend', ...values);

const instanceId = uniqueId('storybook-session-shell-uploads');

<template>
  <div class="ai-chat-session-shell-story__frame">
    <SessionShellHost
      @instanceId={{instanceId}}
      @welcome="Hello! Send me a picture or a PDF."
      @aiEnabled={{false}}
      @closedLabel="Open chat"
      @messagesAriaLabel="Chat messages"
      @upload={{upload}}
      @onSend={{onSend}}
    />
  </div>
</template>
```

### Multiple Instances

`@service('carbon.ai-chat-session')` is a registry keyed by id (see `ChatSessionService#for()`), not a single flat bag of state - passing a distinct `@instanceId` to each `SessionShell` isolates its messages, draft, panel state, and event-bus listeners from every other instance on the page. Sending in one never touches the other.

```gts
// As in an example above: PAST_CHATS, SessionShellHost, app/utils/after-render.ts.

import { registerDestructor } from '@ember/destroyable';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { SessionShell } from 'carbon-components-ember/ai-chat';
import { afterRender } from '../utils/after-render.ts';

import type Owner from '@ember/owner';
import type { SessionShellHistoryItem } from 'carbon-components-ember/components/ai-chat/session-shell';
import type {
  ChatMessage,
  ChatSession,
  ChatUploadConfig,
} from 'carbon-components-ember/services/ai-chat-session';
import type ChatSessionService from 'carbon-components-ember/services/ai-chat-session';

const REPLY = 'This is a simulated streamed reply from the host application.';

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

const onSend = (...values: unknown[]) => console.log('onSend', ...values);

const supportId = uniqueId('storybook-session-shell-support');
const salesId = uniqueId('storybook-session-shell-sales');

<template>
  <div class="ai-chat-session-shell-story__row">
    <div class="ai-chat-session-shell-story__frame-small">
      <SessionShellHost
        @instanceId={{supportId}}
        @welcome="Hi, I'm the support widget."
        @closedLabel="Open support chat"
        @messagesAriaLabel="Support chat messages"
        @onSend={{onSend}}
      />
    </div>
    <div class="ai-chat-session-shell-story__frame-small">
      <SessionShellHost
        @instanceId={{salesId}}
        @welcome="Hi, I'm the sales widget."
        @closedLabel="Open sales chat"
        @messagesAriaLabel="Sales chat messages"
        @onSend={{onSend}}
      />
    </div>
  </div>
</template>
```

### Custom Content

The `header` block gives the chat a title, before its close button. The `homeScreen` block shows until the first message, and yields a function that sends a prompt. The `message` block draws each message: `<Message />` as it would be without the block, and its own blocks replace the text or add to it. Here, a finished answer gets `FeedbackButtons` in the `footer`.

```gts
// As in an example above: PAST_CHATS, SessionShellHost, app/utils/after-render.ts.

import { registerDestructor } from '@ember/destroyable';
import { trackedMap } from '@ember/reactive/collections';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import {
  ChatButton,
  FeedbackButtons,
  SessionShell,
} from 'carbon-components-ember/ai-chat';
import { afterRender } from '../utils/after-render.ts';

import type Owner from '@ember/owner';
import type { SessionShellHistoryItem } from 'carbon-components-ember/components/ai-chat/session-shell';
import type {
  ChatMessage,
  ChatSession,
  ChatUploadConfig,
} from 'carbon-components-ember/services/ai-chat-session';
import type ChatSessionService from 'carbon-components-ember/services/ai-chat-session';

const REPLY = 'This is a simulated streamed reply from the host application.';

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

const onSend = (...values: unknown[]) => console.log('onSend', ...values);

const instanceId = uniqueId('storybook-session-shell-custom');

<template>
  <div class="ai-chat-session-shell-story__frame">
    <CustomContentHost
      @instanceId={{instanceId}}
      @aiEnabled={{false}}
      @closedLabel="Open chat"
      @messagesAriaLabel="Chat messages"
      @onSend={{onSend}}
    />
  </div>
</template>
```
