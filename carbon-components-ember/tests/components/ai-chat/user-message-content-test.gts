import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, find, findAll, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import UserMessageContent from '#src/components/ai-chat/user-message-content.gts';
import { splitRunBreaks } from '#src/components/ai-chat/-split-run-breaks.ts';
import { nonce } from '../../helpers';

import type { RenderingTestContext } from '@ember/test-helpers';
import type { JSONContent } from '@tiptap/core';
import type {
  MarkdownCustomRenderers,
  MarkdownItPlugin,
} from '#src/components/ai-chat/markdown.gts';

const doc = (...content: JSONContent[]): JSONContent => ({
  type: 'doc',
  content,
});
const paragraph = (...content: JSONContent[]): JSONContent => ({
  type: 'paragraph',
  content,
});
const text = (value: string): JSONContent => ({ type: 'text', text: value });
const mention = (label: string, extra = {}): JSONContent => ({
  type: 'mention',
  attrs: { id: 'u1', label, value: label, ...extra },
});

module('Integration | Component | ai-chat/UserMessageContent', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders nothing without @content', async function (assert) {
    await render(<template><UserMessageContent /></template>);

    assert.dom('.cds-aichat-user-message-content').doesNotExist();
  });

  test('a text-only document renders through Markdown, in a level 2 heading', async function (assert) {
    const content = doc(paragraph(text('Please **review** the draft')));

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    assert
      .dom('[role="heading"]')
      .hasAttribute('aria-level', '2')
      .hasText('Please review the draft');
    assert.dom('.cds-aichat-markdown strong').hasText('review');
    assert.dom('.cds-aichat-user-message-content__content').doesNotExist();
  });

  test('text-only paragraphs and hard breaks keep their breaks', async function (assert) {
    const content = doc(
      paragraph(text('one'), { type: 'hardBreak' }, text('two')),
      paragraph(text('three')),
    );

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    assert.dom('.cds-aichat-markdown p').exists({ count: 2 });
    assert.dom('.cds-aichat-markdown p:first-child br').exists();
  });

  test('HTML in text-only content shows as escaped source', async function (assert) {
    const content = doc(
      paragraph(text('<b>bold</b> <img src=x onerror=alert(1)>')),
    );

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    assert.dom('.cds-aichat-markdown b').doesNotExist();
    assert.dom('.cds-aichat-markdown img').doesNotExist();
    assert.dom('.cds-aichat-markdown').includesText('<b>bold</b>');
  });

  test('a mention shows a chip inline with the text around it', async function (assert) {
    const content = doc(
      paragraph(text('Ask '), mention('Jane Smith'), text(' to **review** it')),
    );

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    assert
      .dom('.cds-aichat-user-message-content__content p')
      .exists({ count: 1 });
    assert
      .dom('p .cds-aichat--token')
      .hasText('Jane Smith')
      .hasAttribute('data-token-type', 'mention')
      .hasAttribute('data-raw-value', 'Jane Smith')
      .hasAttribute('data-token-context', 'historical')
      .hasAttribute('contenteditable', 'false');
    assert.dom('p .cds-aichat--token > span').hasText('Jane Smith');
    assert.dom('p strong').hasText('review');
    assert.dom('p').hasText('Ask Jane Smith to review it');
    assert.dom('.cds-aichat-markdown').doesNotExist();
  });

  test('each text run beside a chip is wrapped as inline markdown', async function (assert) {
    const content = doc(
      paragraph(text('Ask **Jane** '), mention('Jane'), text(' [here](/x)')),
    );

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    assert.dom('p > .cds-aichat-inline-markdown').exists({ count: 2 });
    assert.dom('p > .cds-aichat-inline-markdown strong').hasText('Jane');
    assert
      .dom('p > .cds-aichat-inline-markdown a')
      .hasText('here')
      .hasAttribute('target', '_blank');
    assert.dom('p > .cds-aichat--token').exists({ count: 1 });
  });

  test('beside a chip, references and annotations apply as in a paragraph', async function (assert) {
    const content = doc(
      paragraph(
        mention('Jane'),
        text(' read [the docs][r]'),
        { type: 'hardBreak' },
        { type: 'hardBreak' },
        text('[r]: /docs'),
      ),
      paragraph(mention('Jane'), text(' says hi {{class=note}}')),
    );

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    const [reference, annotated] = findAll(
      '.cds-aichat-user-message-content__content p',
    );

    assert
      .dom('.cds-aichat-inline-markdown a', reference)
      .hasText('the docs')
      .hasAttribute('href', '/docs');
    assert.dom(reference).hasText('Jane read the docs');
    assert.dom(annotated).hasText('Jane says hi');
  });

  test('the inline markdown styles reach a link and an image beside a chip', async function (assert) {
    const content = doc(
      paragraph(mention('Jane'), text(' [here](/x) ![alt](/pic.png)')),
    );

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    assert
      .dom('.cds-aichat-inline-markdown a')
      .hasStyle({ textDecorationLine: 'none' });
    assert
      .dom('.cds-aichat-inline-markdown img')
      .hasStyle({ maxWidth: '100%' });
  });

  test('data-raw-value takes only a string value, then a string label, else is empty', async function (assert) {
    const content = doc(
      paragraph(
        { type: 'mention', attrs: { value: 42, label: 'Jane' } },
        { type: 'mention', attrs: { value: 42, label: 7 } },
      ),
    );

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    const chips = document.querySelectorAll('.cds-aichat--token');

    assert.strictEqual(chips[0]?.getAttribute('data-raw-value'), 'Jane');
    assert.strictEqual(chips[1]?.getAttribute('data-raw-value'), '');
  });

  test('a run that reads as a block shows as plain text, marker kept', async function (this: RenderingTestContext, assert) {
    const runs = [
      '# heading **b**',
      '- item',
      '> quote',
      '1. one',
      '```\ncode\n```',
    ];

    for (const run of runs) {
      const content = doc(paragraph(text(run), mention('Jane')));

      await render(
        <template><UserMessageContent @content={{content}} /></template>,
      );

      const plain = this.element.querySelector(
        'p > .cds-aichat-user-message-content__plain',
      );

      assert.strictEqual(plain?.textContent, run, run);
      assert.dom('p > .cds-aichat-inline-markdown').doesNotExist(run);
      assert
        .dom('p h1, p ul, p blockquote, p ol, p pre, p strong')
        .doesNotExist(run);
    }
  });

  test('a chip shows its trigger before its label', async function (assert) {
    const content = doc(
      paragraph({
        type: 'command',
        attrs: { label: 'summarize', trigger: '/' },
      }),
    );

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    assert
      .dom('.cds-aichat--token')
      .hasText('/summarize')
      .hasAttribute('data-token-type', 'command');
  });

  test('a chip takes the link color, as a sent message shows it', async function (assert) {
    const content = doc(paragraph(mention('Jane')));
    const root = document.documentElement;

    root.style.setProperty('--cds-link-secondary', 'rgb(1, 2, 3)');

    try {
      await render(
        <template><UserMessageContent @content={{content}} /></template>,
      );

      assert.dom('.cds-aichat--token').hasStyle({ color: 'rgb(1, 2, 3)' });
    } finally {
      root.style.removeProperty('--cds-link-secondary');
    }
  });

  test('HTML in text next to a chip shows as escaped source', async function (assert) {
    const content = doc(paragraph(mention('Jane'), text(' <b>hi</b>')));

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    assert.dom('p b').doesNotExist();
    assert.dom('p').includesText('<b>hi</b>');
  });

  test('a node that is not a chip shows its label, else its value', async function (assert) {
    const content = doc(
      paragraph(
        { type: 'tileChip', attrs: { label: 'Summarize', value: 'sum' } },
        text(' '),
        { type: 'tileChip', attrs: { value: 'only-value' } },
      ),
    );

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    assert.dom('p').hasText('Summarize only-value');
    assert.dom('.cds-aichat--token').doesNotExist();
  });

  test('a hard break beside a chip comes back as a line break', async function (assert) {
    const content = doc(
      paragraph(
        text('one'),
        { type: 'hardBreak' },
        mention('Jane'),
        {
          type: 'hardBreak',
        },
        text('two'),
      ),
    );

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    assert.dom('p br').exists({ count: 2 });
  });

  test('a break at the start or end of a paragraph is dropped', async function (assert) {
    const content = doc(
      paragraph({ type: 'hardBreak' }, text('a'), mention('Jane'), text('b'), {
        type: 'hardBreak',
      }),
    );

    await render(
      <template><UserMessageContent @content={{content}} /></template>,
    );

    assert.dom('p br').doesNotExist();
  });

  test('a node block gets the path of a mention and of a block node', async function (assert) {
    const content = doc(
      paragraph(text('Run '), { type: 'tileChip', attrs: { label: 'T' } }),
      { type: 'tileBlock', attrs: { label: 'Block' } },
    );
    const seen: string[] = [];

    const record = (path: string, type: string) => {
      seen.push(`${path}:${type}`);
    };

    await render(
      <template>
        <UserMessageContent @content={{content}}>
          <:node as |node|>{{record node.path node.type}}</:node>
        </UserMessageContent>
      </template>,
    );

    assert.deepEqual(seen, ['0.1:tileChip', '1:tileBlock']);
    assert.dom('.cds-aichat-user-message-content__block').exists({ count: 1 });
  });

  test('the node block receives the node attrs and takes the node over', async function (assert) {
    const content = doc(
      paragraph(text('Run '), {
        type: 'tileChip',
        attrs: { label: 'Summarize', description: 'Recap' },
      }),
    );

    await render(
      <template>
        <UserMessageContent @content={{content}}>
          <:node as |node|>
            <b data-test-host>{{node.attrs.description}}</b>
          </:node>
        </UserMessageContent>
      </template>,
    );

    assert.dom('[data-test-host]').hasText('Recap');
    assert.dom('p').doesNotIncludeText('Summarize');
  });

  test('node.Default renders the fallback, a chip for a mention', async function (assert) {
    const content = doc(
      paragraph(mention('Jane'), text(' and '), mention('Joe')),
    );

    await render(
      <template>
        <UserMessageContent @content={{content}}>
          <:node as |node|>
            {{#if (eq node.path "0.0")}}
              <b data-test-host>host</b>
            {{else}}
              <node.Default />
            {{/if}}
          </:node>
        </UserMessageContent>
      </template>,
    );

    assert.dom('[data-test-host]').exists({ count: 1 });
    assert.dom('.cds-aichat--token').exists({ count: 1 }).hasText('Joe');
  });

  test("new text keeps the nodes' content beside it, as upstream's slots keep theirs", async function (assert) {
    const message = (words: string) =>
      doc(paragraph(text(words), { type: 'tileChip', attrs: { label: 'T' } }), {
        type: 'tileBlock',
        attrs: { label: 'Block' },
      });
    const content = tracked(message('Run '));

    await render(
      <template>
        <UserMessageContent @content={{content.value}}>
          <:node as |node|><input
              aria-label="Note"
              data-test-host={{node.path}}
            /></:node>
        </UserMessageContent>
      </template>,
    );

    const inline = find('[data-test-host="0.1"]') as HTMLInputElement;
    const block = find('[data-test-host="1"]');

    inline.focus();
    content.value = message('Now run ');
    await settled();

    assert.dom('.cds-aichat-inline-markdown').hasText('Now run');
    assert.strictEqual(find('[data-test-host="0.1"]'), inline, 'inline node');
    assert.strictEqual(find('[data-test-host="1"]'), block, 'block node');
    assert.dom(inline).isFocused();
  });

  test("an app's paragraph styles don't reach the paragraphs beside a chip, as upstream's shadow root keeps them out", async function (assert) {
    const content = doc(paragraph(mention('Jane'), text(' says hi')));
    const appStyles = 'p { margin: 16px; padding: 8px; }';

    await render(
      <template>
        <style nonce={{nonce}}>{{appStyles}}</style>
        <UserMessageContent @content={{content}} />
      </template>,
    );

    const paragraphStyle = getComputedStyle(
      find('.cds-aichat-user-message-content__content > p')!,
    );

    assert.strictEqual(paragraphStyle.margin, '0px');
    assert.strictEqual(paragraphStyle.padding, '0px');
  });

  test('@customRenderers and @markdownItPlugins reach the text, beside a chip too', async function (assert) {
    const clicks: string[] = [];
    const customRenderers: MarkdownCustomRenderers = {
      link: ({ href }) => ({
        href: `${href}?from=chat`,
        onClick: (event) => {
          event.preventDefault();
          clicks.push(href);
        },
      }),
    };

    const shout: MarkdownItPlugin = (md) => {
      md.renderer.rules.text = (tokens, index) =>
        md.utils.escapeHtml(tokens[index]!.content.toUpperCase());
    };

    const plugins = [shout];
    const link = text('see [docs](https://ibm.com)');
    const plain = doc(paragraph(link));
    const withChip = doc(paragraph(link, mention('Ann')));

    await render(
      <template>
        <UserMessageContent
          @content={{plain}}
          @customRenderers={{customRenderers}}
          @markdownItPlugins={{plugins}}
          data-test-plain
        />
        <UserMessageContent
          @content={{withChip}}
          @customRenderers={{customRenderers}}
          @markdownItPlugins={{plugins}}
          data-test-chip
        />
      </template>,
    );

    for (const root of ['[data-test-plain]', '[data-test-chip]']) {
      assert
        .dom(`${root} a`)
        .hasText('DOCS')
        .hasAttribute('href', 'https://ibm.com?from=chat');
      await click(`${root} a`);
    }

    assert.deepEqual(clicks, ['https://ibm.com', 'https://ibm.com']);
  });

  test('table and codeBlock blocks render what Markdown finds', async function (assert) {
    const content = doc(
      paragraph(text('| A |\n| --- |\n| 1 |\n\n```js\nlet x;\n```')),
    );

    await render(
      <template>
        <UserMessageContent @content={{content}} data-test-own>
          <:table as |table|>
            <p data-test-table>{{table.rows.length}} row</p>
          </:table>
          <:codeBlock as |codeBlock|>
            <p data-test-code>{{codeBlock.language}}</p>
          </:codeBlock>
        </UserMessageContent>
        <UserMessageContent @content={{content}} data-test-default />
      </template>,
    );

    assert.dom('[data-test-table]').hasText('1 row');
    assert.dom('[data-test-code]').hasText('js');
    assert.dom('[data-test-default] .cds-aichat-table-container').exists();
    assert.dom('[data-test-default] .cds-aichat-code-snippet').exists();
  });

  test('...attributes land on the root', async function (assert) {
    const content = doc(paragraph(text('x')));

    await render(
      <template>
        <UserMessageContent @content={{content}} data-test-umc class="extra" />
      </template>,
    );

    assert
      .dom('.cds-aichat-user-message-content')
      .hasAttribute('data-test-umc')
      .hasClass('extra');
  });

  module('splitRunBreaks', function () {
    test('splits the newlines at the edges from the body', function (assert) {
      assert.deepEqual(splitRunBreaks('\n\nab\n', false, false), {
        leading: '\n\n',
        body: 'ab',
        trailing: '\n',
      });
    });

    test('leaves a break at the start of the first run for the renderer to drop', function (assert) {
      assert.deepEqual(splitRunBreaks('\nab', true, false), {
        leading: '',
        body: '\nab',
        trailing: '',
      });
    });

    test('leaves a break at the end of the last run for the renderer to drop', function (assert) {
      assert.deepEqual(splitRunBreaks('ab\n', false, true), {
        leading: '',
        body: 'ab\n',
        trailing: '',
      });
    });

    test('a run of only breaks counts each break once', function (assert) {
      assert.deepEqual(splitRunBreaks('\n\n', false, false), {
        leading: '\n\n',
        body: '',
        trailing: '',
      });
      assert.deepEqual(splitRunBreaks('\n\n', false, true), {
        leading: '',
        body: '\n\n',
        trailing: '',
      });
    });
  });
});
