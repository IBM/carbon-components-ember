// Stands in for your server: `reply()` streams the answer to a prompt. In your
// app, send the prompt with `fetch(url, { signal })` and yield the same parts
// as they arrive.

/** A step of the assistant's reasoning. */
export interface Thought {
  title: string;
  text: string;
}

/** Something the assistant looked up or ran. */
export interface ToolCall {
  id: string;
  title: string;
  /** The tool's own name. */
  name: string;
  input: string;
  /** What it returned, once it has. */
  output?: string;
}

/** Where an answer comes from. */
export interface Source {
  title: string;
  text: string;
  url: string;
  /** The parts of the answer it's the source of. */
  ranges: { start: number; end: number }[];
}

/** Something the assistant can do, once the user approves it. */
export interface Plan {
  title: string;
  steps: { title: string }[];
  /** What to tell the user once it's done. */
  result: string;
}

export type ReplyPart =
  /** More of the answer, in Markdown. */
  | { type: 'text'; text: string }
  | { type: 'thought'; thought: Thought }
  /** A new call, or one that's done. */
  | { type: 'tool'; call: ToolCall }
  | { type: 'sources'; sources: Source[] }
  | { type: 'plan'; plan: Plan };

interface Reply {
  /** What the welcome screen suggests asking. */
  prompt: string;
  /** Words that get this reply. */
  keywords: RegExp;
  thoughts?: Thought[];
  calls?: Required<ToolCall>[];
  answer: string;
  /** Each with the words of the answer it's the source of. */
  sources?: (Omit<Source, 'ranges'> & { quote: string })[];
  plan?: Plan;
  /** Whether the connection drops after the answer's words. */
  fails?: boolean;
}

const code = (language: string, value: string) =>
  `\`\`\`${language}\n${value}\n\`\`\``;

const REPLIES: Reply[] = [
  {
    prompt: 'Which services had the most errors?',
    keywords: /error/i,
    calls: [
      {
        id: 'metrics',
        title: 'Query the error rates',
        name: 'query_metrics',
        input: code(
          'json',
          `{
  "metric": "http_requests_failed",
  "group_by": "service",
  "range": "7d"
}`,
        ),
        output: code(
          'json',
          `[
  { "service": "checkout", "failed": 1284, "total": 91714 },
  { "service": "search", "failed": 312, "total": 240000 },
  { "service": "profile", "failed": 97, "total": 138571 }
]`,
        ),
      },
    ],
    answer: `**Checkout** had the most by far, with 1.4% of its requests failing.

| Service | Failed requests | Error rate |
| --- | --- | --- |
| Checkout | 1,284 | 1.40% |
| Search | 312 | 0.13% |
| Profile | 97 | 0.07% |

Most of them came in one spike on Tuesday afternoon. Ask me why checkout slowed down for more.`,
  },
  {
    prompt: 'Why did checkout slow down on Tuesday?',
    keywords: /slow|why|tuesday/i,
    thoughts: [
      {
        title: 'Finding when it started',
        text: 'Response times rose from 180 ms to 2.4 s at 14:05 and stayed there for 40 minutes.',
      },
      {
        title: 'Looking for what changed',
        text: 'Checkout had a release at 14:02. Nothing else it depends on changed that day.',
      },
      {
        title: 'Comparing the two versions',
        text: 'The new version looks up the tax rate for each item in the cart, instead of once for the whole cart.',
      },
    ],
    answer: `A release at **14:02** made checkout look up the tax rate once for every item in the cart.

1. Large carts made up to 60 lookups, one after the other.
2. The tax service then limited how many it answers, so requests waited and timed out.
3. Rolling back at 14:45 fixed it.

To release it again safely, look up all the rates in one request.`,
  },
  {
    prompt: 'Write a script that restarts a service',
    keywords: /script|write/i,
    answer: `This restarts a service and waits until it's ready:

${code(
  'bash',
  `#!/usr/bin/env bash
set -euo pipefail

service="\${1:?Usage: restart.sh <service>}"

kubectl rollout restart "deployment/$service"
kubectl rollout status "deployment/$service" --timeout=5m`,
)}

Run it with \`./restart.sh checkout\`. It stops with an error if the service isn't ready within five minutes.`,
  },
  {
    prompt: 'Restart the search service',
    keywords: /restart/i,
    answer: 'I can do that without any downtime. This is what I would do:',
    plan: {
      title: 'Restart search',
      steps: [
        { title: 'Add an instance to share the load' },
        { title: 'Restart the others one by one' },
        { title: 'Check the error rate' },
      ],
      result: 'Search has restarted, and its error rate is normal.',
    },
  },
  {
    prompt: 'What does our on-call policy say?',
    keywords: /on-call|policy|document/i,
    answer:
      'Each team has one person on call for a week at a time, from Monday at 9:00. They answer urgent alerts within 15 minutes. If nobody answers, the alert goes to the team lead.',
    sources: [
      {
        title: 'On-call handbook',
        text: 'Every team keeps one engineer on call. Shifts last one week and change on Mondays at 9:00.',
        url: 'https://example.com/handbook/on-call',
        quote:
          'Each team has one person on call for a week at a time, from Monday at 9:00.',
      },
      {
        title: 'Incident response policy',
        text: 'Acknowledge urgent alerts within 15 minutes. After that, the alert is escalated to the team lead.',
        url: 'https://example.com/policies/incidents',
        quote: 'They answer urgent alerts within 15 minutes.',
      },
    ],
  },
  {
    prompt: 'Show me an answer that fails',
    keywords: /fail|break/i,
    answer: 'The connection drops in the middle of this',
    fails: true,
  },
];

/** What the welcome screen suggests asking. */
export const PROMPTS = REPLIES.map((reply) => reply.prompt);

const UNKNOWN: Reply = {
  prompt: '',
  keywords: /./,
  answer: `This demo only knows a few answers. Try one of these:

${PROMPTS.map((prompt) => `- ${prompt}`).join('\n')}`,
};

/** Waits, or throws as soon as the reply is stopped. */
const wait = (milliseconds: number, signal?: AbortSignal) =>
  new Promise<void>((resolve, reject) => {
    signal?.throwIfAborted();

    const stop = () => {
      clearTimeout(timer);
      reject(signal!.reason as Error);
    };

    const timer = setTimeout(() => {
      signal?.removeEventListener('abort', stop);
      resolve();
    }, milliseconds);

    signal?.addEventListener('abort', stop, { once: true });
  });

const find = (prompt: string) =>
  REPLIES.find((reply) => reply.prompt === prompt) ??
  REPLIES.find((reply) => reply.keywords.test(prompt)) ??
  UNKNOWN;

/**
 * Streams the reply to `prompt`: its reasoning and the tools it calls first,
 * then the answer word by word, `delay` milliseconds apart.
 */
export async function* reply(
  prompt: string,
  { signal, delay = 40 }: { signal?: AbortSignal; delay?: number } = {},
): AsyncGenerator<ReplyPart> {
  const {
    thoughts = [],
    calls = [],
    answer,
    sources,
    plan,
    fails,
  } = find(prompt);

  await wait(delay * 20, signal);

  for (const thought of thoughts) {
    yield { type: 'thought', thought };
    await wait(delay * 25, signal);
  }

  for (const { output, ...call } of calls) {
    yield { type: 'tool', call };
    await wait(delay * 40, signal);
    yield { type: 'tool', call: { ...call, output } };
  }

  for (const text of answer.match(/\s*\S+/g) ?? []) {
    yield { type: 'text', text };
    await wait(delay, signal);
  }

  if (fails) {
    throw new Error('The connection to the server dropped.');
  }

  if (sources) {
    yield {
      type: 'sources',
      sources: sources.map(({ quote, ...source }) => {
        const start = answer.indexOf(quote);

        return { ...source, ranges: [{ start, end: start + quote.length }] };
      }),
    };
  }

  if (plan) {
    yield { type: 'plan', plan };
  }
}

/** Runs a step of a plan the user approved. */
export const runStep = (_step: Plan['steps'][number], delay = 40) =>
  wait(delay * 40);
