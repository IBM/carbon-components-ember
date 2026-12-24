import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, waitUntil } from '@ember/test-helpers';
import Processing from '#src/components/ai-chat/processing.gts';
import ReasoningSteps from '#src/components/ai-chat/reasoning-steps.gts';
import Markdown from '#src/components/ai-chat/markdown.gts';
import CitationCard from '#src/components/ai-chat/citation-card.gts';
import ConversationalSearchShell from '#src/components/ai-chat/conversational-search-shell.gts';
import FileUploads from '#src/components/ai-chat/file-uploads.gts';
import WorkspaceShellHeader from '#src/components/ai-chat/workspace-shell-header.gts';
import ToolCallData from '#src/components/ai-chat/tool-call-data.gts';
import Transcript from '#src/components/ai-chat/transcript.gts';
import UserAvatar from '#src/components/ai-chat/user-avatar.gts';
import InlineError from '#src/components/ai-chat/inline-error.gts';
import MessageByline from '#src/components/ai-chat/message-byline.gts';
import MessageItemShell from '#src/components/ai-chat/message-item-shell.gts';
import SystemMessage from '#src/components/ai-chat/system-message.gts';
import UserMessageContent from '#src/components/ai-chat/user-message-content.gts';
import MessagesShell from '#src/components/ai-chat/messages-shell.gts';
import ErrorMessage from '#src/components/ai-chat/error-message.gts';
import Headset from '#src/components/icons/headset.ts';

// Registers the real custom elements as a side effect.
import '@carbon/ai-chat-components/es/components/processing/index.js';
import '@carbon/ai-chat-components/es/components/reasoning-steps/index.js';
import '@carbon/ai-chat-components/es/components/markdown/index.js';
import '@carbon/ai-chat-components/es/components/conversational-search/index.js';
import '@carbon/ai-chat-components/es/components/file-uploads/index.js';
import '@carbon/ai-chat-components/es/components/workspace-shell/index.js';
import '@carbon/ai-chat-components/es/components/chain-of-thought/index.js';
import '@carbon/ai-chat-components/es/components/audio-player/index.js';
import '@carbon/ai-chat-components/es/components/user-avatar/index.js';
import '@carbon/ai-chat-components/es/components/inline-error/index.js';
import '@carbon/ai-chat-components/es/components/message-byline/index.js';
import '@carbon/ai-chat-components/es/components/message-item-shell/index.js';
import '@carbon/ai-chat-components/es/components/system-message/index.js';
import '@carbon/ai-chat-components/es/components/user-message-content/index.js';
import '@carbon/ai-chat-components/es/components/messages-shell/index.js';
import '@carbon/ai-chat-components/es/components/prompt-line/index.js';
import HeadsetIcon from '@carbon/icons/es/headset/16';

import { normalizeElement } from '../../../../dom-parity/lib/normalize-dom.mjs';
import {
  diffNormalized,
  applyKnownDifferences,
  differencesFor,
} from '../../../../dom-parity/lib/diff-normalized.mjs';
import { stripClasses } from '../../../../dom-parity/lib/strip-classes.mjs';
import {
  flattenComposedTree,
  waitForCustomElementsReady,
} from '../../../../dom-parity/lib/flatten-composed-tree.mjs';
import knownDifferences from '../../../../dom-parity/known-differences.json';
import acceptedDifferences from '../../../../dom-parity/accepted-differences.json';
import { failOnStaleDifferences, takeCspViolations } from '../../helpers';

import type { RenderingTestContext } from '@ember/test-helpers/setup-rendering-context';
import type { FileUpload } from '#src/components/ai-chat/-file-uploads/types.ts';
import type { Difference } from '../../../../dom-parity/lib/diff-normalized.mjs';

/**
 * DOM parity against `@carbon/ai-chat-components` - the Lit widget library
 * these Ember components are ported from (see AGENTS.md's "Porting Carbon
 * AI Chat" section). This is a second, independent comparison path from
 * `dom-parity-test.gts`'s `@carbon/react` one, for two reasons that don't
 * apply to that path:
 *
 * 1. **Live, not fixture-based.** `@carbon/react` output is pre-rendered
 *    offline into committed fixtures (`dom-parity/generate.mjs`) because a
 *    plain jsdom `react-dom/client` mount is enough to reproduce it. Lit
 *    depends on real shadow DOM/custom-element upgrade timing that jsdom
 *    doesn't faithfully reproduce, so this path instead mounts the real,
 *    pinned `@carbon/ai-chat-components` custom elements directly in this
 *    suite's real Chromium (via Playwright) and compares live, every run -
 *    no fixture, no separate regeneration step, no fixture-drift risk.
 * 2. **Classes are excluded from the comparison.** `@carbon/react` and
 *    Ember are both meant to emit the *same* `cds--*` class names - a
 *    class diff there is a real signal. `@carbon/ai-chat-components`
 *    renders into shadow DOM and styles itself with plain, shadow-scoped
 *    class names (e.g. `.dots`); the Ember port deliberately uses
 *    unrelated, globally-scoped BEM names instead (e.g.
 *    `cds-aichat-processing__dots`), since it has no shadow boundary to
 *    scope styles within. Comparing class strings here would flag that
 *    intentional translation as a failure on every element. See
 *    `strip-classes.mjs` for the full reasoning. What this path *does*
 *    still assert in full: tag structure, semantic attributes (role,
 *    aria-*, id references, disabled/hidden/inert, ...), text content, and
 *    SVG geometry. A regression in the Ember port's own class names is
 *    covered by that component's own rendering/style-snapshot tests
 *    instead, not by this harness.
 *
 * `flattenComposedTree` (see dom-parity/lib/flatten-composed-tree.mjs) also
 * unwraps every nested custom-element boundary it encounters, not just the
 * outermost one - the Ember port never wraps a child component's rendered
 * output in an extra host element, so a nested upstream custom element
 * (e.g. a `cds-aichat-reasoning-step` slotted into `cds-aichat-reasoning-
 * steps`) is folded into its own shadow content's root element the same
 * way the top-level one is, rather than showing up as an unmatchable extra
 * tag in the diff.
 *
 * Lit keeps a template's whitespace, as Glimmer does, so only whitespace
 * the port adds is a difference (`addedWhitespaceOnly`).
 */
function assertAiChatDomParity(
  assert: Assert,
  component: string,
  variant: string,
  upstreamRoot: Element | null,
  emberRoot: Element | null,
) {
  if (!upstreamRoot) {
    assert.ok(false, `${component}/${variant}: nothing rendered upstream`);

    return;
  }

  if (!emberRoot) {
    assert.ok(
      false,
      `${component}/${variant}: nothing rendered by the Ember port`,
    );

    return;
  }

  const upstreamTree = stripClasses(normalizeElement(upstreamRoot));
  const emberTree = stripClasses(normalizeElement(emberRoot));
  const differences = diffNormalized(upstreamTree, emberTree).filter(
    addedWhitespaceOnly,
  );
  const documented = differencesFor(
    component,
    knownDifferences,
    acceptedDifferences,
  );
  const unexpected = applyKnownDifferences(differences, documented, variant);

  // As JSON: CI's TAP output prints objects as [object Object].
  assert.strictEqual(
    JSON.stringify(unexpected, null, 2),
    '[]',
    `${component}/${variant} should render the same structure/semantic-attributes/text as ` +
      `@carbon/ai-chat-components, modulo classes (see this file's module doc) and the ` +
      `differences documented in dom-parity/known-differences.json and accepted-differences.json`,
  );
}

/**
 * MessagesShell's blocks sit in wrapper elements, where upstream has `<slot>`
 * elements. `flattenComposedTree` resolves a slot into what it assigns, and
 * into nothing when nothing is assigned, so the port's wrappers are resolved
 * the same way before comparing.
 */
const MESSAGES_SHELL_SLOTS = [
  'notifications',
  'processing',
  'scroll-down',
  'error',
]
  .map((name) => `.cds-aichat-messages-shell__${name}`)
  .join(', ');

function unwrapMessagesShellSlots(root: Element | null) {
  const clone = root?.cloneNode(true) as Element | undefined;

  for (const slot of clone?.querySelectorAll(MESSAGES_SHELL_SLOTS) ?? []) {
    slot.replaceWith(...slot.childNodes);
  }

  return clone ?? null;
}

const EDGES: Record<string, string[]> = {
  none: [],
  leading: ['leading'],
  trailing: ['trailing'],
  both: ['leading', 'trailing'],
};

/** Drops whitespace upstream renders and the port doesn't. */
function addedWhitespaceOnly({ kind, detail }: Difference) {
  const { react, ember } = detail as { react: string; ember: string };

  if (kind === 'node-presence') {
    return react !== 'text("")';
  }

  if (kind !== 'whitespace') {
    return true;
  }

  return (EDGES[ember] ?? [ember]).some(
    (edge) => !(EDGES[react] ?? [react]).includes(edge),
  );
}

/** Mounts a real upstream custom element, appended to `document.body` so its
 * shadow DOM/slot assignment is live, and waits for it (and anything it
 * composes) to finish upgrading/rendering. Returns the flattened comparison
 * root - see flatten-composed-tree.mjs - plus a `cleanup` to remove it.
 * `isReady` waits for content that renders after `updateComplete`.
 */
async function mountUpstream(
  tagName: string,
  setup: (host: HTMLElement) => void,
  isReady?: (host: HTMLElement) => boolean,
): Promise<{ root: Element | null; cleanup: () => void }> {
  const container = document.createElement('div');

  document.body.appendChild(container);
  const host = document.createElement(tagName);

  setup(host);
  container.appendChild(host);
  await waitForCustomElementsReady(host);

  if (isReady) {
    await waitUntil(() => isReady(host));
  }

  const flattened = flattenComposedTree(host);

  return {
    root: flattened instanceof Element ? flattened : null,
    cleanup: () => container.remove(),
  };
}

module('DOM parity | Carbon AI Chat', function (hooks) {
  setupRenderingTest(hooks);
  // With no fixtures to check its entries against, flag those it never compares.
  failOnStaleDifferences(hooks, (component) => component.startsWith('AiChat'));

  module('Processing', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-processing',
        () => {},
      );

      await render(<template><Processing /></template>);
      assertAiChatDomParity(
        assert,
        'AiChatProcessing',
        'default',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('loop', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-processing',
        (host) => {
          host.toggleAttribute('loop', true);
        },
      );

      await render(<template><Processing @loop={{true}} /></template>);
      assertAiChatDomParity(
        assert,
        'AiChatProcessing',
        'loop',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('quick-load', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-processing',
        (host) => {
          host.toggleAttribute('quick-load', true);
        },
      );

      await render(<template><Processing @quickLoad={{true}} /></template>);
      assertAiChatDomParity(
        assert,
        'AiChatProcessing',
        'quick-load',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });
  });

  module('ReasoningSteps', function () {
    test('open, one static + one interactive step', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-reasoning-steps',
        (host) => {
          host.toggleAttribute('open', true);

          const staticStep = document.createElement(
            'cds-aichat-reasoning-step',
          );

          staticStep.setAttribute('title', 'No body');
          host.appendChild(staticStep);

          const interactiveStep = document.createElement(
            'cds-aichat-reasoning-step',
          );

          interactiveStep.setAttribute('title', 'Has body');
          interactiveStep.textContent = 'Body content';
          host.appendChild(interactiveStep);
        },
      );

      await render(
        <template>
          <ReasoningSteps @open={{true}} as |Step|>
            <Step @title="No body" />
            <Step @title="Has body">Body content</Step>
          </ReasoningSteps>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatReasoningSteps',
        'open-with-steps',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('closed, one interactive step', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-reasoning-steps',
        (host) => {
          const step = document.createElement('cds-aichat-reasoning-step');

          step.setAttribute('title', 'Has body');
          step.textContent = 'Body content';
          host.appendChild(step);
        },
      );

      await render(
        <template>
          <ReasoningSteps @open={{false}} as |Step|>
            <Step @title="Has body">Body content</Step>
          </ReasoningSteps>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatReasoningSteps',
        'closed-with-steps',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });
  });

  module('Markdown', function () {
    test('heading, emphasis and a paragraph', async function (this: RenderingTestContext, assert) {
      const markdown = '# Title\n\nSome **bold** and _italic_ text.';
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-markdown',
        (host) => host.setAttribute('markdown', markdown),
        // Upstream throttles its first render past `updateComplete`.
        (host) => Boolean(host.shadowRoot?.textContent?.trim()),
      );

      await render(<template><Markdown @markdown={{markdown}} /></template>);
      assertAiChatDomParity(
        assert,
        'AiChatMarkdown',
        'heading-emphasis-paragraph',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });
  });

  module('FileUploads', function () {
    test('empty', async function (this: RenderingTestContext, assert) {
      const uploads: FileUpload[] = [];
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-file-uploads',
        (host) => Object.assign(host, { uploads }),
      );

      await render(<template><FileUploads @uploads={{uploads}} /></template>);
      assertAiChatDomParity(
        assert,
        'AiChatFileUploads',
        'empty',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    const file = new File(['a'], 'notes.txt', { type: 'text/plain' });
    const oneUpload: Array<[string, FileUpload]> = [
      ['one-upload', { id: '1', file, status: 'edit' }],
      [
        'one-upload-error',
        {
          id: '1',
          file,
          status: 'edit',
          isError: true,
          errorMessage: 'Too large',
        },
      ],
    ];

    for (const [variant, upload] of oneUpload) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const uploads = [upload];
        const { root, cleanup } = await mountUpstream(
          'cds-aichat-file-uploads',
          (host) => Object.assign(host, { uploads }),
          // As `render` does, wait for a failure to be announced too.
          (host) =>
            Boolean(
              host.shadowRoot?.querySelector('cds-aichat-file-upload-item')
                ?.shadowRoot?.childElementCount &&
              (!upload.isError ||
                host.shadowRoot.textContent?.includes('There was an error')),
            ),
        );

        // Upstream's item injects <style> elements, without a nonce, into
        // cds-file-uploader-item's shadow root.
        await takeCspViolations();
        await render(<template><FileUploads @uploads={{uploads}} /></template>);
        assertAiChatDomParity(
          assert,
          'AiChatFileUploads',
          variant,
          root,
          this.element.firstElementChild,
        );
        cleanup();
      });
    }
  });

  module('WorkspaceShellHeader', function () {
    // No title: it renders through `cds-aichat-truncated-text`, which this
    // path doesn't cover yet. The action is filled so upstream renders both
    // of its root elements.
    test('subtitle and action', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-workspace-shell-header',
        (host) => {
          host.setAttribute('subtitle-text', 'Subtitle');
          const action = document.createElement('button');

          action.type = 'button';
          action.slot = 'header-action';
          action.textContent = 'Act';
          host.appendChild(action);
        },
      );

      await render(
        <template>
          <WorkspaceShellHeader @subTitleText="Subtitle">
            <:headerAction><button type="button">Act</button></:headerAction>
          </WorkspaceShellHeader>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatWorkspaceShellHeader',
        'subtitle-action',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });
  });

  module('UserAvatar', function () {
    const PIXEL =
      'data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7';

    test('initial', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-user-avatar',
        (host) => {
          host.setAttribute('name', 'Alice');
          host.setAttribute('label', 'Agent avatar');
        },
      );

      await render(
        <template><UserAvatar @name="Alice" @label="Agent avatar" /></template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatUserAvatar',
        'initial',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('initial without a label', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-user-avatar',
        (host) => {
          host.setAttribute('name', 'Alice');
        },
      );

      await render(<template><UserAvatar @name="Alice" /></template>);
      assertAiChatDomParity(
        assert,
        'AiChatUserAvatar',
        'initial-no-label',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('image', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-user-avatar',
        (host) => {
          host.setAttribute('image', PIXEL);
          host.setAttribute('label', 'Agent avatar');
        },
      );

      await render(
        <template>
          <UserAvatar @image={{PIXEL}} @label="Agent avatar" />
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatUserAvatar',
        'image',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('icon', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-user-avatar',
        (host) => {
          host.setAttribute('label', 'Agent avatar');
        },
      );

      await render(<template><UserAvatar @label="Agent avatar" /></template>);
      assertAiChatDomParity(
        assert,
        'AiChatUserAvatar',
        'icon',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });
  });

  module('InlineError', function () {
    test('with an icon label', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-inline-error',
        (host) => {
          host.setAttribute('icon-label', 'Error');
          host.textContent = 'Something broke';
        },
      );

      await render(
        <template>
          <InlineError @iconLabel="Error">Something broke</InlineError>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatInlineError',
        'icon-label',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('without an icon label', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-inline-error',
        (host) => {
          host.textContent = 'Something broke';
        },
      );

      await render(
        <template>
          <InlineError>Something broke</InlineError>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatInlineError',
        'no-icon-label',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });
  });

  module('MessageByline', function () {
    test('label and timestamp', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-message-byline',
        (host) => {
          host.setAttribute('label', 'Assistant');
          host.setAttribute('timestamp', '10:42 AM');
        },
      );

      await render(
        <template>
          <MessageByline @label="Assistant" @timestamp="10:42 AM" />
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatMessageByline',
        'label-timestamp',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('avatar and reasoning', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-message-byline',
        (host) => {
          host.setAttribute('label', 'Assistant');

          const avatar = document.createElement('span');

          avatar.slot = 'avatar';
          avatar.textContent = 'A';
          host.appendChild(avatar);

          const reasoning = document.createElement('button');

          reasoning.type = 'button';
          reasoning.slot = 'reasoning';
          reasoning.textContent = 'Show';
          host.appendChild(reasoning);
        },
        // The avatar box renders once a MutationObserver has seen the avatar.
        (host) => host.shadowRoot?.querySelector('span') !== null,
      );

      await render(
        <template>
          <MessageByline @label="Assistant">
            <:avatar><span>A</span></:avatar>
            <:reasoning><button type="button">Show</button></:reasoning>
          </MessageByline>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatMessageByline',
        'avatar-reasoning',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });
  });

  module('SystemMessage', function () {
    // With an icon: upstream renders two roots, as the port's root and its
    // children do. Without one it renders only the text, so its root is the
    // text span, where the port's is the status line around it.
    test('with an icon', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-system-message',
        (host) => {
          (host as HTMLElement & { icon: unknown }).icon = HeadsetIcon;
          host.textContent = 'The agent joined';
        },
        (host) => host.shadowRoot?.querySelector('svg') !== null,
      );

      await render(
        <template>
          <SystemMessage @icon={{Headset}}>The agent joined</SystemMessage>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatSystemMessage',
        'with-icon',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });
  });

  module('MessageItemShell', function () {
    test('response with byline, content and footer', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-message-item-shell',
        (host) => {
          host.setAttribute('row-type', 'response');

          const byline = document.createElement('cds-aichat-message-byline');

          byline.slot = 'byline';
          byline.setAttribute('label', 'Assistant');
          host.appendChild(byline);

          const content = document.createElement('p');

          content.textContent = 'Hello';
          host.appendChild(content);

          const footer = document.createElement('div');

          footer.slot = 'footer';
          footer.textContent = 'Footer';
          host.appendChild(footer);
        },
      );

      await render(
        <template>
          <MessageItemShell @rowType="response">
            <:byline as |Byline|><Byline @label="Assistant" /></:byline>
            <:default><p>Hello</p></:default>
            <:footer><div>Footer</div></:footer>
          </MessageItemShell>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatMessageItemShell',
        'response',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });
  });

  module('UserMessageContent', function () {
    const textOnly = {
      type: 'doc',
      content: [
        {
          type: 'paragraph',
          content: [{ type: 'text', text: 'Please **review** the draft' }],
        },
      ],
    };
    const withChip = {
      type: 'doc',
      content: [
        {
          type: 'paragraph',
          content: [
            { type: 'text', text: 'Ask **Jane** ' },
            {
              type: 'mention',
              attrs: { id: 'u1', label: 'Jane Smith', value: 'Jane Smith' },
            },
            { type: 'hardBreak' },
            { type: 'text', text: ' to [review](https://example.com) it' },
            { type: 'text', text: ' ' },
            {
              type: 'command',
              attrs: { label: 'summarize', trigger: '/' },
            },
          ],
        },
      ],
    };

    test('pure text', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-user-message-content',
        (host) => {
          (host as HTMLElement & { content: unknown }).content = textOnly;
        },
        (host) =>
          host.shadowRoot?.querySelector('cds-aichat-markdown') !== null,
      );

      await render(
        <template><UserMessageContent @content={{textOnly}} /></template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatUserMessageContent',
        'pure-text',
        root,
        // Upstream's host element is the box the port's root draws, so the
        // comparison starts at the text wrapper inside it.
        this.element.querySelector('.cds-aichat-user-message-content__text'),
      );
      cleanup();
    });

    test('a heading-like run beside a chip', async function (this: RenderingTestContext, assert) {
      const heading = {
        type: 'doc',
        content: [
          {
            type: 'paragraph',
            content: [
              { type: 'text', text: '# Title **b** ' },
              { type: 'mention', attrs: { label: 'Jane', value: 'Jane' } },
            ],
          },
        ],
      };
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-user-message-content',
        (host) => {
          (host as HTMLElement & { content: unknown }).content = heading;
        },
        (host) =>
          host.shadowRoot?.querySelector(
            '.cds-aichat-user-message-content__plain',
          ) !== null,
      );

      await render(
        <template><UserMessageContent @content={{heading}} /></template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatUserMessageContent',
        'heading-like',
        root,
        this.element.querySelector('.cds-aichat-user-message-content__text'),
      );
      cleanup();
    });

    test('text with a chip and a hard break', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-user-message-content',
        (host) => {
          (host as HTMLElement & { content: unknown }).content = withChip;
        },
        (host) => host.shadowRoot?.querySelector('.cds-aichat--token') !== null,
      );

      await render(
        <template><UserMessageContent @content={{withChip}} /></template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatUserMessageContent',
        'chip-and-break',
        root,
        // Upstream's host element is the box the port's root draws, so the
        // comparison starts at the text wrapper inside it.
        this.element.querySelector('.cds-aichat-user-message-content__text'),
      );
      cleanup();
    });
  });

  module('ConversationalSearchShell', function () {
    // Upstream's `title`/`body` slots take elements; so do the port's blocks.
    const element = (tag: string, text: string, slot?: string) => {
      const node = document.createElement(tag);

      node.textContent = text;

      if (slot) {
        node.slot = slot;
      }

      return node;
    };

    test('closed, with the toggle', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-conversational-search-shell',
        (host) => {
          host.toggleAttribute('show-citations-toggle', true);
          host.appendChild(element('p', 'Answer'));
          host.appendChild(element('div', 'Source', 'citations'));
        },
      );

      await render(
        <template>
          <ConversationalSearchShell @showCitationsToggle={{true}}>
            <:default><p>Answer</p></:default>
            <:citations><div>Source</div></:citations>
          </ConversationalSearchShell>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatConversationalSearchShell',
        'closed-with-toggle',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('open, with the toggle and an answer error', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-conversational-search-shell',
        (host) => {
          host.toggleAttribute('show-citations-toggle', true);
          host.toggleAttribute('citations-open', true);
          host.setAttribute('citations-label', 'Sources');
          host.setAttribute('toggle-label', 'Show sources');
          host.appendChild(element('p', 'Answer'));
          host.appendChild(element('p', 'Failed', 'answer-error'));
          host.appendChild(element('div', 'Source', 'citations'));
        },
      );

      await render(
        <template>
          <ConversationalSearchShell
            @showCitationsToggle={{true}}
            @citationsOpen={{true}}
            @citationsLabel="Sources"
            @toggleLabel="Show sources"
          >
            <:default><p>Answer</p></:default>
            <:answerError><p>Failed</p></:answerError>
            <:citations><div>Source</div></:citations>
          </ConversationalSearchShell>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatConversationalSearchShell',
        'open-with-toggle',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('without the toggle', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-conversational-search-shell',
        (host) => {
          host.appendChild(element('p', 'Answer'));
        },
      );

      await render(
        <template>
          <ConversationalSearchShell><p>Answer</p></ConversationalSearchShell>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatConversationalSearchShell',
        'without-toggle',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    // Selection, `@selected`'s or the shell's, only adds a class, which this
    // comparison leaves out, so the cards are compared without it.
    const cardVariants: Array<{
      variant: string;
      attributes: Record<string, string>;
    }> = [
      { variant: 'link', attributes: { url: 'https://example.com/docs' } },
      {
        variant: 'link-with-label',
        attributes: { url: 'https://example.com/docs', 'source-label': 'Docs' },
      },
      { variant: 'static', attributes: {} },
      {
        variant: 'expandable',
        attributes: { expandable: '', 'source-label': 'View source' },
      },
    ];

    for (const { variant, attributes } of cardVariants) {
      test(`citation card, ${variant}`, async function (this: RenderingTestContext, assert) {
        const { root, cleanup } = await mountUpstream(
          'cds-aichat-citation-card',
          (host) => {
            for (const [name, value] of Object.entries(attributes)) {
              host.setAttribute(name, value);
            }

            host.appendChild(element('div', 'Title', 'title'));
            host.appendChild(element('div', 'Body', 'body'));
          },
        );
        const { url, expandable } = {
          url: attributes['url'],
          expandable: 'expandable' in attributes,
        };
        const sourceLabel = attributes['source-label'];

        await render(
          <template>
            <CitationCard
              @url={{url}}
              @expandable={{expandable}}
              @sourceLabel={{sourceLabel}}
            >
              <:title><div>Title</div></:title>
              <:body><div>Body</div></:body>
            </CitationCard>
          </template>,
        );
        assertAiChatDomParity(
          assert,
          'AiChatCitationCard',
          variant,
          root,
          this.element.firstElementChild,
        );
        cleanup();
      });
    }
  });

  module('MessagesShell', function () {
    test('handles, scroll-down button and rows', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-messages-shell',
        (host) => {
          host.setAttribute('top-handle-label', 'Top');
          host.setAttribute('bottom-handle-label', 'Bottom');
          host.setAttribute('scroll-down-button-label', 'Down');

          for (const text of ['One', 'Two']) {
            const row = document.createElement('div');

            row.textContent = text;
            host.appendChild(row);
          }
        },
      );

      await render(
        <template>
          <MessagesShell
            @topHandleLabel="Top"
            @bottomHandleLabel="Bottom"
            @scrollDownButtonLabel="Down"
          >
            <div>One</div>
            <div>Two</div>
          </MessagesShell>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatMessagesShell',
        'handles-button-rows',
        root,
        unwrapMessagesShellSlots(this.element.firstElementChild),
      );
      cleanup();
    });

    // With no handles, upstream's shadow root has one element, which stands
    // in for its host; that has no counterpart in the port, so keep one.
    test('top handle only', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-messages-shell',
        (host) => host.setAttribute('top-handle-label', 'Top'),
      );

      await render(
        <template>
          <MessagesShell
            @topHandleLabel="Top"
            @bottomHandleLabel=""
            @scrollDownButtonLabel=""
          />
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatMessagesShell',
        'top-handle-only',
        root,
        unwrapMessagesShellSlots(this.element.firstElementChild),
      );
      cleanup();
    });
  });

  module('ErrorMessage', function () {
    for (const fullscreen of [false, true]) {
      const variant = fullscreen ? 'fullscreen' : 'default';

      test(variant, async function (this: RenderingTestContext, assert) {
        const { root, cleanup } = await mountUpstream(
          'cds-aichat-error-message',
          (host) => {
            host.setAttribute('title', 'Not sent.');
            host.setAttribute('description', 'Check your connection.');
            host.toggleAttribute('fullscreen', fullscreen);
          },
        );

        await render(
          <template>
            <ErrorMessage
              @title="Not sent."
              @description="Check your connection."
              @fullscreen={{fullscreen}}
            />
          </template>,
        );
        assertAiChatDomParity(
          assert,
          'AiChatErrorMessage',
          variant,
          root,
          this.element.firstElementChild,
        );
        cleanup();
      });
    }
  });

  module('ToolCallData', function () {
    /** Slots a `<span>` with `text` into `slot`. */
    const slotted = (host: HTMLElement, slot: string, text: string) => {
      const span = document.createElement('span');

      span.slot = slot;
      span.textContent = text;
      host.appendChild(span);
    };

    // Upstream un-hides a section once it sees its slot's content.
    const outputShown = (host: HTMLElement) =>
      host.shadowRoot?.lastElementChild?.hasAttribute('hidden') === false;

    // No variant without a tool name: upstream then renders nothing, as
    // its slots only exist once it has content, so it never sees theirs.
    test('every section', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-tool-call-data',
        (host) => {
          host.setAttribute('tool-name', 'kb_search');
          slotted(host, 'description', 'Searches the knowledge base.');
          slotted(host, 'input', 'query');
          slotted(host, 'output', 'result');
        },
        outputShown,
      );

      await render(
        <template>
          <ToolCallData @toolName="kb_search">
            <:description><span>Searches the knowledge base.</span></:description>
            <:input><span>query</span></:input>
            <:output><span>result</span></:output>
          </ToolCallData>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatToolCallData',
        'every-section',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('tool name and input', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-tool-call-data',
        (host) => {
          host.setAttribute('tool-name', 'kb_search');
          slotted(host, 'input', 'query');
        },
        // The input section is the last but one.
        (host) =>
          host.shadowRoot?.lastElementChild?.previousElementSibling?.hasAttribute(
            'hidden',
          ) === false,
      );

      await render(
        <template>
          <ToolCallData @toolName="kb_search">
            <:input><span>query</span></:input>
          </ToolCallData>
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatToolCallData',
        'tool-name-and-input',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });
  });

  module('Transcript', function () {
    const configure = (host: HTMLElement) => {
      host.setAttribute('text', 'I am a teapot.');
      host.setAttribute('label', 'English Transcript');
      host.setAttribute('language', 'en');
    };

    test('collapsed', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-transcript',
        configure,
      );

      await render(
        <template>
          <Transcript
            @text="I am a teapot."
            @label="English Transcript"
            @language="en"
          />
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatTranscript',
        'collapsed',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });

    test('expanded', async function (this: RenderingTestContext, assert) {
      const { root, cleanup } = await mountUpstream(
        'cds-aichat-transcript',
        (host) => {
          configure(host);
          host.toggleAttribute('expanded', true);
        },
        // Its markdown throttles its first render past `updateComplete`.
        (host) =>
          Boolean(
            host.shadowRoot
              ?.querySelector('cds-aichat-markdown')
              ?.shadowRoot?.textContent?.trim(),
          ),
      );

      await render(
        <template>
          <Transcript
            @text="I am a teapot."
            @label="English Transcript"
            @language="en"
            @expanded={{true}}
          />
        </template>,
      );
      assertAiChatDomParity(
        assert,
        'AiChatTranscript',
        'expanded',
        root,
        this.element.firstElementChild,
      );
      cleanup();
    });
  });
});
