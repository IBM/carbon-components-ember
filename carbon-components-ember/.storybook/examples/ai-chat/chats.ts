import { tracked } from '@glimmer/tracking';
import { trackedMap } from '@ember/reactive/collections';

import type { ChatMessage } from '../../../src/services/ai-chat-session.ts';
import type { AnswerDetails } from './answer.gts';
import type { ReportDraft } from './report.gts';

// Stands in for the chats your server keeps. In your app, list them as the chat
// opens, load a chat's messages when it's selected, and save what changes.

let created = 0;

/** A chat of the history, or a new one. */
export class Chat {
  id = `chat-${++created}`;
  @tracked name: string;
  messages: ChatMessage[];
  /** What its answers have besides their text, by the message's id. */
  details = trackedMap<string, AnswerDetails>();

  constructor(name = '', texts: string[] = []) {
    this.name = name;
    // A question, its answer, and so on.
    this.messages = texts.map((text, index) => ({
      id: `${this.id}-${index}`,
      role: index % 2 ? 'assistant' : 'user',
      text,
    }));
  }
}

const past = () => [
  new Chat('Who owns the search service?', [
    'Who owns the search service?',
    'The **Discovery** team does. Ask them in the `#discovery` channel.',
  ]),
  new Chat('Notice for the maintenance window', [
    'Write a notice for the maintenance on Friday.',
    `Here's a draft:

> On Friday from 20:00 to 22:00, the dashboard is read-only while we upgrade its database. Your services keep running.`,
    'Make it shorter.',
    '> The dashboard is read-only on Friday from 20:00 to 22:00. Your services keep running.',
  ]),
  new Chat('How do I rotate the API keys?', [
    'How do I rotate the API keys?',
    `1. Create a new key.
2. Deploy the services that use it.
3. Delete the old key once nothing has used it for a day.`,
  ]),
];

/** The chat that shows, and the ones in the history. */
export class Chats {
  @tracked current = new Chat();
  @tracked past = past();
  /** What the workspace shows, or showed last. */
  @tracked report?: ReportDraft;

  /** Puts a new chat in the history, named after its first question. */
  keepCurrent(question: string) {
    if (!this.past.includes(this.current)) {
      this.current.name = question;
      this.past = [this.current, ...this.past];
    }
  }

  find = (id: string) => this.past.find((chat) => chat.id === id);

  rename = (id: string, name: string) => {
    const chat = this.find(id);

    if (chat) {
      chat.name = name;
    }
  };

  delete = (id: string) => {
    this.past = this.past.filter((chat) => chat.id !== id);
  };
}
