import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  find,
  findAll,
  render,
  rerender,
  settled,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import Markdown from '#src/components/ai-chat/markdown.gts';
import { resetCodeMirrorRuntimeForTests } from '#src/components/ai-chat/-code-snippet/codemirror-loader.ts';
import { findButton } from '../../helpers';

import type { RenderingTestContext } from '@ember/test-helpers';
import type {
  MarkdownCustomRenderers,
  MarkdownItPlugin,
  MarkdownRendererChecklistToggleArgs,
  MarkdownRendererLinkArgs,
  MarkdownRendererTableArgs,
} from '#src/components/ai-chat/markdown.gts';
import type MarkdownIt from 'markdown-it';

// Renders `:wave:` as a span, or as what `options.html` says.
function wavePlugin(md: MarkdownIt, options?: { html?: string }) {
  md.inline.ruler.push('wave', (state, silent) => {
    if (!state.src.startsWith(':wave:', state.pos)) {
      return false;
    }

    if (!silent) {
      state.push('wave', '', 0);
    }

    state.pos += ':wave:'.length;

    return true;
  });
  md.renderer.rules['wave'] = () =>
    options?.html ?? '<span class="wave">👋</span>';
}

// Sets its own rules for what `customRenderers` and the blocks change.
function ownRulesPlugin(md: MarkdownIt) {
  md.renderer.rules.link_open = (tokens, index, options, _env, self) => {
    tokens[index]!.attrSet('data-plugin', 'link');

    return self.renderToken(tokens, index, options);
  };

  md.renderer.rules.image = () => '<span class="plugin-image"></span>';
  md.renderer.rules.fence = () => '<pre class="plugin-fence"></pre>';
}

// The first code block in the suite loads the editor.
async function waitForEditor() {
  await waitUntil(() => find('.cm-content'), { timeout: 5000 });
}

module('Integration | Component | ai-chat/Markdown', (hooks) => {
  setupRenderingTest(hooks);

  hooks.afterEach(() => resetCodeMirrorRuntimeForTests());

  test('it renders CommonMark to Carbon-styled HTML', async function (this: RenderingTestContext, assert) {
    const source =
      '# Title\n\nSome **bold** and *italic* text, plus a [link](https://example.com).';

    await render(<template><Markdown @markdown={{source}} /></template>);

    assert.dom('.cds-aichat-markdown h1').hasText('Title');
    assert.dom('.cds-aichat-markdown strong').hasText('bold');
    assert.dom('.cds-aichat-markdown em').hasText('italic');
    assert
      .dom('.cds-aichat-markdown a')
      .hasAttribute('href', 'https://example.com')
      .hasText('link');
  });

  test('it renders a table in a Table', async function (this: RenderingTestContext, assert) {
    const source = '| A | B |\n| --- | --- |\n| 1 | 2 |\n| 3 | 4 |';

    await render(<template><Markdown @markdown={{source}} /></template>);

    assert
      .dom('.cds-aichat-markdown .cds-aichat-table-container')
      .exists({ count: 1 });
    assert.dom('.cds-aichat-markdown table th').exists({ count: 2 });
    assert.dom('.cds-aichat-markdown table td').exists({ count: 4 });

    await click('th:first-child .cds--table-sort');
    await click('th:first-child .cds--table-sort');
    assert.dom('tbody tr:first-child td:first-child').hasText('3');
  });

  test("a table's cells keep their formatting and links", async function (this: RenderingTestContext, assert) {
    const customRenderers: MarkdownCustomRenderers = {
      link: ({ href }) => ({ href: `${href}?from=chat`, target: '_self' }),
    };
    const source =
      '| **A** |\n| --- |\n| [Carbon](https://carbondesignsystem.com) and `code` |\n| <b onclick="alert(1)">raw</b> |';

    await render(
      <template>
        <Markdown @markdown={{source}} @customRenderers={{customRenderers}} />
      </template>,
    );

    assert.dom('th strong').hasText('A');
    assert
      .dom('td a')
      .hasText('Carbon')
      .hasAttribute('href', 'https://carbondesignsystem.com?from=chat')
      .hasAttribute('target', '_self')
      .doesNotHaveAttribute('data-cds-aichat-link');
    assert.dom('td code').hasText('code');
    assert.dom('td b').hasText('raw').doesNotHaveAttribute('onclick');
  });

  test("a cell's links follow the link renderer while the table stays the same", async function (this: RenderingTestContext, assert) {
    const clicks: string[] = [];
    const rendererFor = (name: string): MarkdownCustomRenderers => ({
      link: ({ href }) => ({
        href: `${href}/${name}`,
        onClick: (event) => {
          event.preventDefault();
          clicks.push(name);
        },
      }),
    });
    const customRenderers = tracked(rendererFor('one'));
    const source = '| A |\n| --- |\n| [Carbon](https://example.com) |';

    await render(
      <template>
        <Markdown
          @markdown={{source}}
          @customRenderers={{customRenderers.value}}
        />
      </template>,
    );

    const link = find('td a')!;

    await click(link);
    customRenderers.value = rendererFor('two');
    await settled();

    assert.strictEqual(find('td a'), link);
    assert.dom(link).hasAttribute('href', 'https://example.com/two');

    await click(link);
    assert.deepEqual(clicks, ['one', 'two']);
  });

  test('a table that arrives later gets the pages its width has room for', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('Intro');
    const rows = Array.from({ length: 12 }, (_, index) => `| ${index + 1} |`);

    await render(
      <template><Markdown @markdown={{markdown.value}} /></template>,
    );

    markdown.value += `\n\n| A |\n| --- |\n${rows.join('\n')}`;
    await settled();

    assert.dom('tbody tr').exists({ count: 10 });
  });

  test("a table takes Markdown's table arguments", async function (this: RenderingTestContext, assert) {
    const rows = Array.from({ length: 12 }, (_, index) => `| ${index + 1} |`);
    const source = `| A |\n| --- |\n${rows.join('\n')}`;
    const supplementalText = ({ count }: { count: number }) => `/ ${count}`;
    const statusText = (info: { start: number; end: number; count: number }) =>
      `${info.start}..${info.end} (${info.count})`;

    await render(
      <template>
        <Markdown
          @markdown={{source}}
          @tableFilterPlaceholderText="Find"
          @tablePreviousPageText="Back"
          @tableNextPageText="Forward"
          @tableItemsPerPageText="Rows:"
          @tableDownloadLabelText="Save"
          @tableGetPaginationSupplementalText={{supplementalText}}
          @tableGetPaginationStatusText={{statusText}}
        />
      </template>,
    );

    assert
      .dom('.cds--search input')
      .hasAttribute('placeholder', 'Find')
      .exists({ count: 1 });
    assert
      .dom('.cds--pagination__button--backward')
      .hasAttribute('aria-label', 'Back');
    assert
      .dom('.cds--pagination__button--forward')
      .hasAttribute('aria-label', 'Forward');
    assert.dom('.cds--pagination').includesText('Rows:');
    assert.dom('.cds--pagination').includesText('1..10 (12)');
    assert.dom('.cds--pagination').includesText('/ 2');
    assert.dom('.cds--toolbar-content .cds--tooltip-content').hasText('Save');
  });

  test('@tableLocale sorts the rows', async function (this: RenderingTestContext, assert) {
    const source = '| A |\n| --- |\n| zebra |\n| äpple |';

    await render(
      <template><Markdown @markdown={{source}} @tableLocale="sv" /></template>,
    );
    await click('.cds--table-sort');

    assert.deepEqual(
      findAll('td').map((cell) => cell.textContent.trim()),
      ['zebra', 'äpple'],
    );
  });

  test("a table's rows keep their focus while the content after it streams", async function (this: RenderingTestContext, assert) {
    const markdown = tracked(
      '| A |\n| --- |\n| [Carbon](https://carbondesignsystem.com) |\n\nAfter',
    );

    await render(
      <template><Markdown @markdown={{markdown.value}} /></template>,
    );

    const link = find('td a') as HTMLAnchorElement;

    link.focus();
    markdown.value += ' it';
    await settled();

    assert.dom('.cds-aichat-markdown > p:last-child').hasText('After it');
    assert.strictEqual(find('td a'), link);
    assert.strictEqual(document.activeElement, link);

    markdown.value = markdown.value.replace('Carbon', 'Design');
    await settled();
    assert.dom('td a').hasText('Design', 'a changed cell renders again');
  });

  test('a table shows a skeleton while it streams', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('| A |\n| --- |\n| 1 |');

    await render(
      <template>
        <Markdown @markdown={{markdown.value}} @streaming={{true}} />
      </template>,
    );

    assert
      .dom('.cds-aichat-table-container [data-loading]')
      .hasText('', 'without the text it has so far');

    markdown.value += '\n\nAfter';
    await settled();

    assert.dom('.cds-aichat-table-container [data-loading]').doesNotExist();
    assert.dom('th').hasText('A');
    assert.dom('td').hasText('1');
  });

  test('it renders a fenced code block in a CodeSnippet', async function (this: RenderingTestContext, assert) {
    const source = '```js\nconst x = 1;\n```\n\n    indented';

    await render(<template><Markdown @markdown={{source}} /></template>);
    await waitForEditor();

    assert
      .dom('.cds-aichat-markdown .cds-aichat-code-snippet')
      .exists({ count: 1 });
    assert.dom('.cm-content').hasText('const x = 1;');
    assert
      .dom('.cds-aichat-markdown pre code')
      .hasText('indented', 'an indented block stays plain, as upstream');
  });

  test("a code block takes Markdown's codeSnippet arguments", async function (this: RenderingTestContext, assert) {
    const lines = Array.from({ length: 40 }, (_, index) => `line ${index}`);
    const source = `\`\`\`\n${lines.join('\n')}\n\`\`\``;
    const lineCount = ({ count }: { count: number }) => `${count} rows`;

    await render(
      <template>
        <Markdown
          @markdown={{source}}
          @codeSnippetHighlight={{false}}
          @codeSnippetShowMoreText="Expand"
          @codeSnippetShowLessText="Collapse"
          @codeSnippetCopyButtonTooltipContent="Copy it"
          @codeSnippetGetLineCountText={{lineCount}}
          @codeSnippetAriaLabelReadOnly="Code"
        />
      </template>,
    );
    await waitForEditor();
    await waitUntil(() => findButton('Expand'), { timeout: 5000 });

    assert
      .dom('.cds-aichat-snippet__linecount')
      .hasText('40 rows', "the fence's last newline isn't a line");
    assert.dom('.cm-content').hasAttribute('aria-label', 'Code');
    assert
      .dom('.cds-aichat-toolbar__actions-container .cds--tooltip-content')
      .hasText('Copy it');

    await click(findButton('Expand'));
    assert.dom(findButton('Collapse')).exists();
  });

  test("a code block's copy button says 'Copy code'", async function (this: RenderingTestContext, assert) {
    const source = '```\ncode\n```';

    await render(<template><Markdown @markdown={{source}} /></template>);
    await waitForEditor();

    assert
      .dom('.cds-aichat-toolbar__actions-container .cds--tooltip-content')
      .hasText('Copy code');
  });

  test("a plugin's own fence rule renders code blocks", async function (this: RenderingTestContext, assert) {
    const plugins = [ownRulesPlugin];
    const source = '```js\nconst x = 1;\n```';

    await render(
      <template>
        <Markdown @markdown={{source}} @markdownItPlugins={{plugins}} />
      </template>,
    );

    assert.dom('.cds-aichat-markdown pre.plugin-fence').exists({ count: 1 });
    assert.dom('.cds-aichat-code-snippet').doesNotExist();
  });

  test('the blocks can leave some tables and code blocks as they are', async function (this: RenderingTestContext, assert) {
    const source =
      '| Mine |\n| --- |\n| 1 |\n\n| Yours |\n| --- |\n| 2 |\n\n```mermaid\ngraph\n```\n\n```js\nconst x = 1;\n```';
    const isMine = (table: MarkdownRendererTableArgs) =>
      table.headers[0]?.text === 'Mine';

    await render(
      <template>
        <Markdown @markdown={{source}} @tableDownloadLabelText="Save">
          <:table as |table Default|>
            {{#if (isMine table)}}
              <p class="mine">{{table.slotName}}</p>
            {{else}}
              <Default class="yours" />
            {{/if}}
          </:table>
          <:codeBlock as |codeBlock Default|>
            {{#if (eq codeBlock.language "mermaid")}}
              <p class="diagram">{{codeBlock.code}}</p>
            {{else}}
              <Default />
            {{/if}}
          </:codeBlock>
        </Markdown>
      </template>,
    );
    await waitForEditor();

    assert.dom('.mine').exists({ count: 1 });
    assert.dom('.cds-aichat-table-container').exists({ count: 1 });
    assert.dom('.yours th').hasText('Yours');
    assert
      .dom('.yours .cds--toolbar-content .cds--tooltip-content')
      .hasText('Save', "it has Markdown's arguments");
    assert.dom('.diagram').hasText('graph');
    assert.dom('.cds-aichat-code-snippet').exists({ count: 1 });
    assert.dom('.cm-content').hasText('const x = 1;');
  });

  test('it renders `==highlight==` as <mark>', async function (this: RenderingTestContext, assert) {
    const source = 'This is ==important==.';

    await render(<template><Markdown @markdown={{source}} /></template>);

    assert.dom('.cds-aichat-markdown mark').hasText('important');
  });

  test('it renders GFM task-list checkboxes as read-only inputs', async function (this: RenderingTestContext, assert) {
    const source = '- [x] Done\n- [ ] Not done';

    await render(<template><Markdown @markdown={{source}} /></template>);

    const checkboxes = this.element.querySelectorAll<HTMLInputElement>(
      '.cds-aichat-markdown__checkbox',
    );

    assert.strictEqual(checkboxes.length, 2, 'renders both checkboxes');
    assert.true(checkboxes[0]?.checked, 'first item is checked');
    assert.true(checkboxes[0]?.disabled, 'checkboxes are read-only');
    assert.false(checkboxes[1]?.checked, 'second item is unchecked');
    assert.strictEqual(
      checkboxes[0]?.labels?.[0]?.textContent?.trim(),
      'Done',
      'each checkbox is labelled by its item text',
    );
  });

  test('it always sanitizes a <script> tag, regardless of @sanitizeHTML', async function (this: RenderingTestContext, assert) {
    const source = 'Look: <script>window.xssFired = true;</script>';

    await render(<template><Markdown @markdown={{source}} /></template>);

    assert.dom('.cds-aichat-markdown script').doesNotExist();
    assert.strictEqual(
      (window as unknown as { xssFired?: boolean }).xssFired,
      undefined,
      'the script never executed',
    );
  });

  test('it always sanitizes an onerror handler even with @sanitizeHTML={{true}}', async function (this: RenderingTestContext, assert) {
    const source = '<img src="x" onerror="window.xssFired = true">';

    await render(
      <template>
        <Markdown @markdown={{source}} @sanitizeHTML={{true}} />
      </template>,
    );

    assert.dom('.cds-aichat-markdown img').doesNotHaveAttribute('onerror');
  });

  test('a block link and a linkified URL open in a new tab', async function (this: RenderingTestContext, assert) {
    const source = '[one](https://example.com) and https://example.org';

    await render(<template><Markdown @markdown={{source}} /></template>);

    const links = this.element.querySelectorAll('.cds-aichat-markdown a');

    assert.strictEqual(links.length, 2);

    for (const link of links) {
      assert.strictEqual(link.getAttribute('target'), '_blank');
    }
  });

  test('a link whose attrs set another target still opens in a new tab', async function (this: RenderingTestContext, assert) {
    const source = '[one](https://example.com){{target=_self}}';

    await render(<template><Markdown @markdown={{source}} /></template>);

    assert.dom('.cds-aichat-markdown a').hasAttribute('target', '_blank');
  });

  test('a raw <a> loses a target other than _blank', async function (this: RenderingTestContext, assert) {
    const source = '<a href="https://example.com" target="_top">x</a>';

    await render(
      <template>
        <Markdown @markdown={{source}} @removeHTML={{false}} />
      </template>,
    );

    assert
      .dom('.cds-aichat-markdown a')
      .exists()
      .doesNotHaveAttribute('target');
  });

  test('rel="opener" from the attrs syntax loses opener and keeps other keywords', async function (this: RenderingTestContext, assert) {
    const source =
      '[one](https://example.com){{rel=opener}} [two](https://example.org){{rel="Opener nofollow"}}';

    await render(<template><Markdown @markdown={{source}} /></template>);

    const [one, two] = this.element.querySelectorAll('.cds-aichat-markdown a');

    assert.false(one?.hasAttribute('rel'));
    assert.strictEqual(two?.getAttribute('rel'), 'nofollow');
  });

  test('rel="opener" from raw HTML loses opener and keeps other keywords', async function (this: RenderingTestContext, assert) {
    const source =
      '<a href="https://example.com" target="_blank" rel="opener nofollow">x</a>';

    await render(
      <template>
        <Markdown @markdown={{source}} @removeHTML={{false}} />
      </template>,
    );

    assert
      .dom('.cds-aichat-markdown a')
      .hasAttribute('rel', 'nofollow')
      .hasAttribute('target', '_blank');
  });

  test('it does not link a `javascript:` URL', async function (this: RenderingTestContext, assert) {
    const source = '[click me](javascript:window.xssFired = true)';

    await render(<template><Markdown @markdown={{source}} /></template>);

    const link = this.element.querySelector('.cds-aichat-markdown a');

    assert.notOk(
      link?.getAttribute('href')?.startsWith('javascript:'),
      'no javascript: href reaches the DOM',
    );
  });

  test('@removeHTML strips raw HTML to literal text instead of parsing it', async function (this: RenderingTestContext, assert) {
    const source = '<b>not bold</b>';

    await render(
      <template>
        <Markdown @markdown={{source}} @removeHTML={{true}} />
      </template>,
    );

    assert.dom('.cds-aichat-markdown b').doesNotExist();
    assert.dom('.cds-aichat-markdown').includesText('<b>not bold</b>');
  });

  test('@streaming throttles re-render to roughly once per 100ms', async function (this: RenderingTestContext, assert) {
    class State {
      @tracked markdown = 'v1';
    }
    const state = new State();

    class Host extends Component {
      state = state;
      <template>
        <Markdown @markdown={{this.state.markdown}} @streaming={{true}} />
      </template>
    }

    await render(<template><Host /></template>);
    assert.dom('.cds-aichat-markdown').hasText('v1');

    state.markdown = 'v2';
    await rerender();
    assert
      .dom('.cds-aichat-markdown')
      .hasText('v1', 'update is throttled, not applied synchronously');

    await settled();
    assert
      .dom('.cds-aichat-markdown')
      .hasText('v2', 'update lands after the throttle window');
  });
  test('@markdownItPlugins run after the built-in plugins', async function (this: RenderingTestContext, assert) {
    const plugins: MarkdownItPlugin[] = [wavePlugin];

    await render(
      <template>
        <Markdown
          @markdown="Hi ==there== :wave:"
          @markdownItPlugins={{plugins}}
        />
      </template>,
    );

    assert.dom('.cds-aichat-markdown .wave').hasText('👋');
    assert.dom('.cds-aichat-markdown mark').hasText('there');
  });

  test('a plugin takes options, and its output is sanitized', async function (this: RenderingTestContext, assert) {
    const plugins: MarkdownItPlugin[] = [
      [wavePlugin, { html: '<img src="x" onerror="window.xssFired = true">' }],
    ];

    await render(
      <template>
        <Markdown @markdown=":wave:" @markdownItPlugins={{plugins}} />
      </template>,
    );

    assert.dom('.cds-aichat-markdown img').exists();
    assert.dom('.cds-aichat-markdown img').doesNotHaveAttribute('onerror');
  });

  test('a plugin takes parameters, and the same plugins make one instance', async function (this: RenderingTestContext, assert) {
    let uses = 0;

    const greetPlugin = (md: MarkdownIt, greeting: string, name: string) => {
      uses += 1;
      wavePlugin(md, {
        html: `<span class="greet">${greeting}, ${name}</span>`,
      });
    };

    const plugins: MarkdownItPlugin[] = [[greetPlugin, 'Hello', 'Ada']];
    const markdown = tracked(':wave:');

    await render(
      <template>
        <Markdown @markdown={{markdown.value}} @markdownItPlugins={{plugins}} />
      </template>,
    );

    assert.dom('.cds-aichat-markdown .greet').hasText('Hello, Ada');

    markdown.value = ':wave: again';
    await settled();
    assert.dom('.cds-aichat-markdown p').hasText('Hello, Ada again');
    assert.strictEqual(uses, 1);
  });

  test("a formula's annotation doesn't show as text", async function (this: RenderingTestContext, assert) {
    const plugins: MarkdownItPlugin[] = [
      [
        wavePlugin,
        {
          html: '<math><semantics><mi>x</mi><annotation encoding="application/x-tex">\\sqrt{x}</annotation></semantics></math>',
        },
      ],
    ];

    await render(
      <template>
        <Markdown @markdown=":wave:" @markdownItPlugins={{plugins}} />
      </template>,
    );

    assert.dom('.cds-aichat-markdown math mi').hasText('x');
    assert.dom('.cds-aichat-markdown').doesNotIncludeText('sqrt');
  });

  test('a link renderer changes the href, target, rel and attributes', async function (this: RenderingTestContext, assert) {
    const calls: MarkdownRendererLinkArgs[] = [];
    const customRenderers: MarkdownCustomRenderers = {
      link: (args) => {
        calls.push(args);

        return {
          href: `/redirect?url=${encodeURIComponent(args.href)}`,
          target: '_self',
          rel: 'nofollow',
          attributes: { 'data-tracked': 'true', onclick: 'alert(1)' },
        };
      },
    };

    await render(
      <template>
        <Markdown
          @markdown='[Carbon **design**](https://carbondesignsystem.com "Site")'
          @customRenderers={{customRenderers}}
        />
      </template>,
    );

    assert
      .dom('.cds-aichat-markdown a')
      .hasAttribute(
        'href',
        '/redirect?url=https%3A%2F%2Fcarbondesignsystem.com',
      )
      .hasAttribute('target', '_self')
      .hasAttribute('rel', 'nofollow')
      .hasAttribute('data-tracked', 'true')
      .doesNotHaveAttribute('onclick')
      .doesNotHaveAttribute('data-cds-aichat-link');
    assert.dom('.cds-aichat-markdown a strong').hasText('design');
    assert.strictEqual(calls.length, 1);
    assert.strictEqual(calls[0]?.href, 'https://carbondesignsystem.com');
    assert.strictEqual(calls[0]?.title, 'Site');
    assert.strictEqual(calls[0]?.text, 'Carbon design');
  });

  test("a link renderer's onClick gets the clicks, and null keeps the defaults", async function (this: RenderingTestContext, assert) {
    const clicked: string[] = [];
    const customRenderers: MarkdownCustomRenderers = {
      link: ({ href }) =>
        href.includes('first')
          ? {
              onClick: (event) => {
                event.preventDefault();
                clicked.push(href);
              },
            }
          : null,
    };

    await render(
      <template>
        <Markdown
          @markdown="[First](https://example.com/first) [Second](https://example.com/second)"
          @customRenderers={{customRenderers}}
        />
      </template>,
    );

    assert.dom('.cds-aichat-markdown a').hasAttribute('target', '_blank');
    await click('.cds-aichat-markdown a');
    assert.deepEqual(clicked, ['https://example.com/first']);
    assert
      .dom('.cds-aichat-markdown a:last-child')
      .hasAttribute('target', '_blank')
      .hasAttribute('href', 'https://example.com/second');
  });

  test("a link's clicks go to what the last render returned", async function (this: RenderingTestContext, assert) {
    const calls: string[] = [];
    const version = tracked('first');
    const customRenderers: MarkdownCustomRenderers = {
      link: () => {
        const current = version.value;

        return current === 'none'
          ? null
          : {
              onClick: (event) => {
                event.preventDefault();
                calls.push(current);
              },
            };
      },
    };
    const source = '[Link](#link)';

    await render(
      <template>
        <Markdown @markdown={{source}} @customRenderers={{customRenderers}} />
      </template>,
    );

    const link = this.element.querySelector('.cds-aichat-markdown a')!;

    // A click no renderer handles mustn't open a tab.
    this.element
      .querySelector('.cds-aichat-markdown')!
      .addEventListener('click', (event) => event.preventDefault());

    version.value = 'second';
    await settled();
    await click(link);
    assert.deepEqual(calls, ['second']);

    version.value = 'none';
    await settled();
    await click(link);
    assert.deepEqual(calls, ['second']);
    assert.strictEqual(
      this.element.querySelector('.cds-aichat-markdown a'),
      link,
    );
  });

  test("markdown can't turn off a renderer with Markdown's class", async function (this: RenderingTestContext, assert) {
    const clicked: string[] = [];
    const toggled: string[] = [];
    const customRenderers: MarkdownCustomRenderers = {
      link: ({ text }) => ({
        target: '_self',
        onClick: (event) => {
          event.preventDefault();
          clicked.push(text);
        },
      }),
      checklist: { onToggle: ({ label }) => toggled.push(label) },
    };
    const source =
      '[Link](#link){{class=cds-aichat-markdown}}\n\n<div class="cds-aichat-markdown cds-aichat-markdown__slot">\n\n- [ ] Item\n\n</div>';

    await render(
      <template>
        <Markdown @markdown={{source}} @customRenderers={{customRenderers}} />
      </template>,
    );

    assert
      .dom('a.cds-aichat-markdown')
      .hasAttribute('target', '_self')
      .doesNotHaveAttribute('data-cds-aichat-link');
    await click('a.cds-aichat-markdown');
    await click('.cds-aichat-markdown__slot .cds-aichat-markdown__checkbox');
    assert.deepEqual(clicked, ['Link']);
    assert.deepEqual(toggled, ['Item']);
  });

  test("a Markdown in a block keeps its own links' clicks", async function (this: RenderingTestContext, assert) {
    const clicked: string[] = [];
    const renderers = (name: string): MarkdownCustomRenderers => ({
      link: () => ({
        onClick: (event) => {
          event.preventDefault();
          clicked.push(name);
        },
      }),
    });
    const outer = renderers('outer');
    const inner = renderers('inner');
    const markdown = tracked('[Out](#out)\n\n| A |\n| --- |\n| 1 |');

    await render(
      <template>
        <Markdown @markdown={{markdown.value}} @customRenderers={{outer}}>
          <:table>
            <Markdown
              class="inner"
              @markdown="[In](#in)"
              @customRenderers={{inner}}
            />
          </:table>
        </Markdown>
      </template>,
    );

    markdown.value += '\n| 2 |';
    await settled();
    await click('.inner a');
    assert.deepEqual(clicked, ['inner']);
  });

  test("a link renderer's href is sanitized too", async function (this: RenderingTestContext, assert) {
    const customRenderers: MarkdownCustomRenderers = {
      link: () => ({ href: 'javascript:alert(1)' }),
    };

    await render(
      <template>
        <Markdown
          @markdown="[Link](https://example.com)"
          @customRenderers={{customRenderers}}
        />
      </template>,
    );

    assert.dom('.cds-aichat-markdown a').doesNotHaveAttribute('href');
  });

  test("markdown can't claim a link renderer's overrides or a block's slot", async function (this: RenderingTestContext, assert) {
    const customRenderers: MarkdownCustomRenderers = {
      link: () => ({ target: '_top' }),
    };
    const source =
      '<a href="https://example.com" data-cds-aichat-link="x-0">Raw</a>\n\n<div data-cds-aichat-slot="x:y">Fake</div>';

    await render(
      <template>
        <Markdown @markdown={{source}} @customRenderers={{customRenderers}}>
          <:table>Table</:table>
        </Markdown>
      </template>,
    );

    assert
      .dom('.cds-aichat-markdown a')
      .doesNotHaveAttribute('target')
      .doesNotHaveAttribute('data-cds-aichat-link');
    assert.dom('.cds-aichat-markdown').doesNotIncludeText('Table');
    assert
      .dom('.cds-aichat-markdown div')
      .hasText('Fake', 'a forged slot keeps its content')
      .doesNotHaveAttribute('data-cds-aichat-slot');
  });

  test('an image renderer changes the src and attributes', async function (this: RenderingTestContext, assert) {
    const customRenderers: MarkdownCustomRenderers = {
      image: ({ src, alt }) => ({
        src: `https://cdn.example.com/${src}`,
        attributes: { loading: 'lazy', 'data-alt': alt ?? '' },
      }),
    };

    await render(
      <template>
        <Markdown
          @markdown="![A *chart*](chart.png)"
          @customRenderers={{customRenderers}}
        />
      </template>,
    );

    assert
      .dom('.cds-aichat-markdown img')
      .hasAttribute('src', 'https://cdn.example.com/chart.png')
      .hasAttribute('alt', 'A chart')
      .hasAttribute('loading', 'lazy')
      .hasAttribute('data-alt', 'A chart');
  });

  test("an image renderer's alt replaces the markdown's", async function (this: RenderingTestContext, assert) {
    const customRenderers: MarkdownCustomRenderers = {
      image: ({ attributes }) => ({
        attributes: { alt: `${attributes['alt']}: sales by month` },
      }),
    };

    await render(
      <template>
        <Markdown
          @markdown="![Chart](chart.png)"
          @customRenderers={{customRenderers}}
        />
      </template>,
    );

    assert
      .dom('.cds-aichat-markdown img')
      .hasAttribute('alt', 'Chart: sales by month');
  });

  test("customRenderers and the blocks apply over a plugin's rules", async function (this: RenderingTestContext, assert) {
    const plugins: MarkdownItPlugin[] = [ownRulesPlugin];
    const customRenderers: MarkdownCustomRenderers = {
      link: () => ({ attributes: { 'data-renderer': 'link' } }),
      image: () => null,
    };
    const source =
      '[Link](https://example.com) ![Chart](chart.png)\n\n```\ncode\n```';

    await render(
      <template>
        <div class="with">
          <Markdown
            @markdown={{source}}
            @markdownItPlugins={{plugins}}
            @customRenderers={{customRenderers}}
          >
            <:codeBlock><output class="code"></output></:codeBlock>
          </Markdown>
        </div>
        <div class="without">
          <Markdown @markdown={{source}} @markdownItPlugins={{plugins}} />
        </div>
      </template>,
    );

    assert
      .dom('.with a')
      .hasAttribute('data-plugin', 'link')
      .hasAttribute('data-renderer', 'link')
      .hasAttribute('target', '_blank');
    assert.dom('.with img').hasAttribute('src', 'chart.png');
    assert.dom('.with .plugin-image').doesNotExist();
    assert.dom('.with .code').exists();
    assert.dom('.with .plugin-fence').doesNotExist();
    assert.dom('.without a').hasAttribute('data-plugin', 'link');
    assert.dom('.without .plugin-image').exists();
    assert.dom('.without .plugin-fence').exists();
  });

  test('a checklist renderer lets the user check items', async function (this: RenderingTestContext, assert) {
    const toggles: MarkdownRendererChecklistToggleArgs[] = [];
    const customRenderers: MarkdownCustomRenderers = {
      checklist: {
        onToggle: (args) => toggles.push(args),
        getChecked: ({ id }) => (id === '0' ? false : undefined),
      },
    };
    const source = '- [x] Done\n- [ ] Not done';

    await render(
      <template>
        <Markdown @markdown={{source}} @customRenderers={{customRenderers}} />
      </template>,
    );

    const checkboxes = this.element.querySelectorAll<HTMLInputElement>(
      '.cds-aichat-markdown__checkbox',
    );

    assert.false(checkboxes[0]?.disabled, 'the user can check them');
    assert.false(checkboxes[0]?.checked, 'getChecked overrides the markdown');
    assert.false(checkboxes[1]?.checked);

    await click(checkboxes[1]!);
    assert.deepEqual(toggles, [{ id: '1', label: 'Not done', checked: true }]);
  });

  test('a checkbox keeps its focus when getChecked reads tracked state', async function (this: RenderingTestContext, assert) {
    const done = tracked([] as string[]);
    const customRenderers: MarkdownCustomRenderers = {
      checklist: {
        onToggle: ({ id, checked }) => {
          done.value = checked
            ? [...done.value, id]
            : done.value.filter((item) => item !== id);
        },
        getChecked: ({ id }) => done.value.includes(id),
      },
    };
    const source = '- [ ] One\n- [ ] Two';

    await render(
      <template>
        <Markdown @markdown={{source}} @customRenderers={{customRenderers}} />
      </template>,
    );

    const checkbox = this.element.querySelector<HTMLInputElement>(
      '.cds-aichat-markdown__checkbox',
    )!;

    await click(checkbox);
    assert.deepEqual(done.value, ['0']);
    assert.strictEqual(
      this.element.querySelector('.cds-aichat-markdown__checkbox'),
      checkbox,
      'the checkbox stays',
    );
    assert.strictEqual(document.activeElement, checkbox);
    assert.dom(checkbox).isChecked().hasAttribute('checked');

    await click(checkbox);
    assert.deepEqual(done.value, []);
    assert.dom(checkbox).isNotChecked().doesNotHaveAttribute('checked');
  });

  test('an item the user checks stays checked while the content streams', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('- [ ] One');
    const customRenderers: MarkdownCustomRenderers = {
      checklist: { onToggle: () => {} },
    };

    await render(
      <template>
        <Markdown
          @markdown={{markdown.value}}
          @customRenderers={{customRenderers}}
        />
      </template>,
    );

    await click('.cds-aichat-markdown__checkbox');
    markdown.value += '\n- [ ] Two';
    await settled();

    assert.dom('.cds-aichat-markdown li:first-child input').isChecked();
    assert.dom('.cds-aichat-markdown li:last-child input').isNotChecked();
  });

  test('what the user checked stays with its item when the items around it change', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('- [ ] Buy bread\n- [ ] Call dentist');
    const customRenderers: MarkdownCustomRenderers = {
      checklist: { onToggle: () => {} },
    };
    const checked = () =>
      [
        ...this.element.querySelectorAll<HTMLInputElement>(
          '.cds-aichat-markdown__checkbox:checked',
        ),
      ].map((checkbox) => checkbox.closest('li')?.textContent?.trim());

    await render(
      <template>
        <Markdown
          @markdown={{markdown.value}}
          @customRenderers={{customRenderers}}
        />
      </template>,
    );

    await click('.cds-aichat-markdown li:first-child input');
    markdown.value = '- [ ] Call dentist';
    await settled();
    assert.deepEqual(checked(), [], 'a removed item takes its check with it');

    await click('.cds-aichat-markdown li:first-child input');
    markdown.value = '- [ ] Buy milk\n- [ ] Call dentist';
    await settled();
    assert.deepEqual(checked(), ['Call dentist'], 'an item added before it');

    markdown.value = '- [ ] Call dentist\n- [ ] Call dentist';
    await settled();
    assert.deepEqual(checked(), ['Call dentist'], 'only one of two alike');

    markdown.value = '- [ ] Pay rent\n- [ ] Water plants';
    await settled();
    assert.deepEqual(checked(), [], 'other items');
  });

  test('an item the user unchecks stays unchecked with its item', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('- [x] One\n- [x] Two');
    const customRenderers: MarkdownCustomRenderers = {
      checklist: { onToggle: () => {} },
    };

    await render(
      <template>
        <Markdown
          @markdown={{markdown.value}}
          @customRenderers={{customRenderers}}
        />
      </template>,
    );

    await click('.cds-aichat-markdown li:first-child input');
    markdown.value = '- [x] Zero\n- [x] One\n- [x] Two';
    await settled();

    assert.dom('.cds-aichat-markdown li:nth-child(1) input').isChecked();
    assert.dom('.cds-aichat-markdown li:nth-child(2) input').isNotChecked();
    assert.dom('.cds-aichat-markdown li:nth-child(3) input').isChecked();
  });

  test('getChecked has the last word on each render', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('- [ ] Buy bread\n- [ ] Call dentist');
    const customRenderers: MarkdownCustomRenderers = {
      checklist: {
        onToggle: () => {},
        getChecked: ({ label }) =>
          label === 'Call dentist' ? false : undefined,
      },
    };

    await render(
      <template>
        <Markdown
          @markdown={{markdown.value}}
          @customRenderers={{customRenderers}}
        />
      </template>,
    );

    await click('.cds-aichat-markdown li:first-child input');
    await click('.cds-aichat-markdown li:last-child input');
    markdown.value += '\n- [ ] Buy milk';
    await settled();

    assert.dom('.cds-aichat-markdown li:nth-child(1) input').isChecked();
    assert.dom('.cds-aichat-markdown li:nth-child(2) input').isNotChecked();
    assert.dom('.cds-aichat-markdown li:nth-child(3) input').isNotChecked();

    markdown.value = '- [ ] Call dentist';
    await settled();
    assert.dom('.cds-aichat-markdown__checkbox').isNotChecked();
  });

  test('what the user checked stays with its item when @removeHTML changes', async function (this: RenderingTestContext, assert) {
    const removeHTML = tracked(false);
    const source = '<input type="checkbox">\n\n- [ ] One\n- [ ] Two';
    const customRenderers: MarkdownCustomRenderers = {
      checklist: { onToggle: () => {} },
    };

    await render(
      <template>
        <Markdown
          @markdown={{source}}
          @removeHTML={{removeHTML.value}}
          @customRenderers={{customRenderers}}
        />
      </template>,
    );

    await click('.cds-aichat-markdown > input');
    await click('.cds-aichat-markdown li:last-child input');
    removeHTML.value = true;
    await settled();

    assert.dom('.cds-aichat-markdown > input').doesNotExist();
    assert.dom('.cds-aichat-markdown li:first-child input').isNotChecked();
    assert.dom('.cds-aichat-markdown li:last-child input').isChecked();
  });

  test('details the user opens stay open while the content streams', async function (this: RenderingTestContext, assert) {
    const markdown = tracked(
      '<details><summary>More</summary>Text</details>\n\nOne',
    );

    await render(
      <template><Markdown @markdown={{markdown.value}} /></template>,
    );

    await click('.cds-aichat-markdown summary');
    assert.dom('.cds-aichat-markdown details').hasAttribute('open');
    markdown.value += ' two';
    await settled();
    assert.dom('.cds-aichat-markdown details').hasAttribute('open');

    markdown.value =
      '<details><summary>First</summary>Text</details>\n\n<details><summary>More</summary>Text</details>';
    await settled();
    assert
      .dom('.cds-aichat-markdown details:first-of-type')
      .doesNotHaveAttribute('open');
    assert
      .dom('.cds-aichat-markdown details:last-of-type')
      .hasAttribute('open', '', 'they stay open where they move');

    markdown.value = '<details><summary>Other</summary>Text</details>';
    await settled();
    assert
      .dom('.cds-aichat-markdown details')
      .doesNotHaveAttribute('open', 'other details start closed');

    markdown.value = '<details open><summary>Open</summary>Text</details>';
    await settled();
    assert.dom('.cds-aichat-markdown details').hasAttribute('open');
    await click('.cds-aichat-markdown summary');
    markdown.value += '\n\nOne';
    await settled();
    assert
      .dom('.cds-aichat-markdown details')
      .doesNotHaveAttribute('open', 'details the user closes stay closed');
  });

  test("a Markdown in a block gets its own checklist's toggles", async function (this: RenderingTestContext, assert) {
    const outer: string[] = [];
    const inner: string[] = [];
    const outerRenderers: MarkdownCustomRenderers = {
      checklist: { onToggle: ({ label }) => outer.push(label) },
    };
    const innerRenderers: MarkdownCustomRenderers = {
      checklist: { onToggle: ({ label }) => inner.push(label) },
    };
    const source = '- [ ] Outer\n\n| A |\n| --- |\n| 1 |';

    await render(
      <template>
        <Markdown @markdown={{source}} @customRenderers={{outerRenderers}}>
          <:table>
            <Markdown
              class="inner"
              @markdown="- [ ] Inner"
              @customRenderers={{innerRenderers}}
            />
          </:table>
        </Markdown>
      </template>,
    );

    await click('.inner .cds-aichat-markdown__checkbox');
    assert.deepEqual(inner, ['Inner']);
    assert.deepEqual(outer, []);
  });

  test('the table block renders each table, and stays while the content changes', async function (this: RenderingTestContext, assert) {
    const markdown = tracked(
      'Intro\n\n| A | **B** |\n| --- | --- |\n| 1 | 2 |',
    );

    await render(
      <template>
        <Markdown @markdown={{markdown.value}}>
          <:table as |table|>
            <ul class="custom-table" data-slot={{table.slotName}}>
              {{#each table.headers as |cell|}}
                <li
                  class="header"
                  data-rich={{if cell.tokens "yes" "no"}}
                >{{cell.text}}</li>
              {{/each}}
              {{#each table.rows as |row|}}
                {{#each row as |cell|}}
                  <li class="cell">{{cell.text}}</li>
                {{/each}}
              {{/each}}
            </ul>
          </:table>
        </Markdown>
      </template>,
    );

    assert.dom('.cds-aichat-markdown table').doesNotExist();
    assert.dom('.cds-aichat-markdown p + div > .custom-table').exists();
    assert.dom('.custom-table .header').exists({ count: 2 });
    assert
      .dom('.custom-table .header:first-child')
      .hasAttribute('data-rich', 'no');
    assert
      .dom('.custom-table .header:nth-child(2)')
      .hasText('B')
      .hasAttribute('data-rich', 'yes');
    assert.dom('.custom-table .cell').exists({ count: 2 });

    const list = this.element.querySelector('.custom-table');

    markdown.value += '\n| 3 | 4 |\n\nAfter';
    await settled();

    assert.strictEqual(
      this.element.querySelector('.custom-table'),
      list,
      'the block stays rendered',
    );
    assert.dom('.custom-table .cell').exists({ count: 4 });
    assert.dom('.cds-aichat-markdown > p:last-child').hasText('After');
  });

  test('what a block renders keeps its focus while the content streams', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('Intro\n\n| A |\n| --- |\n| 1 |');

    await render(
      <template>
        <Markdown @markdown={{markdown.value}} @streaming={{true}}>
          <:table><button type="button" class="sort">Sort</button></:table>
        </Markdown>
      </template>,
    );

    const intro = this.element.querySelector(
      '.cds-aichat-markdown > p',
    )!.firstChild;
    const sort = this.element.querySelector<HTMLButtonElement>('.sort')!;

    sort.focus();
    markdown.value += '\n\nMore';
    await settled();

    assert.dom('.cds-aichat-markdown > p:last-child').hasText('More');
    assert.strictEqual(document.activeElement, sort, 'focus stays');
    assert.strictEqual(
      this.element.querySelector('.cds-aichat-markdown > p')!.firstChild,
      intro,
      'the text that stays is the same node',
    );
  });

  test('a block stays rendered when what surrounds it changes', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('Intro\n\n```\ncode\n```\n\nAfter');

    await render(
      <template>
        <Markdown @markdown={{markdown.value}}>
          <:codeBlock><button
              type="button"
              class="copy"
            >Copy</button></:codeBlock>
        </Markdown>
      </template>,
    );

    const copy = this.element.querySelector<HTMLButtonElement>('.copy')!;
    const quoted = 'Intro\n\n> ```\n> code\n> ```\n\nAfter';
    const steps: [string, string][] = [
      [quoted, '.cds-aichat-markdown > blockquote .copy'],
      ['Intro\n\n- ```\n  code\n  ```\n\nAfter', 'li .copy'],
      [quoted, '.cds-aichat-markdown > blockquote .copy'],
      [
        'Intro\n\n```\ncode\n```\n\nAfter',
        '.cds-aichat-markdown > .cds-aichat-markdown__slot > .copy',
      ],
    ];

    for (const [source, selector] of steps) {
      copy.focus();
      markdown.value = source;
      await settled();

      assert.strictEqual(this.element.querySelector(selector), copy, selector);
      assert.dom('.copy').exists({ count: 1 });
      assert.dom('.cds-aichat-markdown > p:last-child').hasText('After');

      if ('moveBefore' in Element.prototype) {
        assert.strictEqual(document.activeElement, copy, 'focus stays');
      }
    }
  });

  test('raw HTML can gain an attribute with a colon', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('<p>One</p>');

    await render(
      <template><Markdown @markdown={{markdown.value}} /></template>,
    );

    markdown.value = '<p xml:id="a">Two</p>';
    await settled();
    assert.dom('.cds-aichat-markdown p').hasText('Two');
  });

  test('a block goes when its table does', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('| A |\n| --- |\n| 1 |');
    let teardowns = 0;
    const probe = modifier(() => () => {
      teardowns += 1;
    });

    await render(
      <template>
        <Markdown @markdown={{markdown.value}}>
          <:table><p class="in-block" {{probe}}>Table</p></:table>
        </Markdown>
      </template>,
    );

    assert.dom('.in-block').exists();

    markdown.value = 'No table';
    await settled();

    assert.dom('.in-block').doesNotExist();
    assert.dom('.cds-aichat-markdown__slot').doesNotExist();
    assert.strictEqual(teardowns, 1);
    assert.dom('.cds-aichat-markdown').hasText('No table');
  });

  test("Markdown's styles stop at what a block renders", async function (this: RenderingTestContext, assert) {
    const source = '[Link](https://example.com)\n\n| A |\n| --- |\n| 1 |';

    await render(
      <template>
        <Markdown @markdown={{source}}>
          <:table>
            <table class="custom"><tbody><tr><td>1</td></tr></tbody></table>
          </:table>
        </Markdown>
      </template>,
    );

    const cell = this.element.querySelector('.custom td')!;
    const host = this.element.querySelector('.cds-aichat-markdown__slot')!;

    assert.strictEqual(getComputedStyle(cell).borderTopWidth, '0px');
    assert.notStrictEqual(
      getComputedStyle(host).marginBlockStart,
      '0px',
      'the host is spaced as a block',
    );
    assert.notStrictEqual(
      getComputedStyle(this.element.querySelector('.cds-aichat-markdown a')!)
        .textDecorationLine,
      'underline',
      "Markdown's own content keeps its styles",
    );
  });

  test('the table block says a streamed table at the end is loading', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('| A |\n| --- |\n| 1 |');

    await render(
      <template>
        <Markdown @markdown={{markdown.value}} @streaming={{true}}>
          <:table as |table|>
            <p class="loading">{{if table.isLoading "loading" "done"}}</p>
          </:table>
        </Markdown>
      </template>,
    );

    assert.dom('.loading').hasText('loading');

    markdown.value += '\n\nAfter';
    await settled();
    assert.dom('.loading').hasText('done');
  });

  test('the codeBlock block renders each fenced code block', async function (this: RenderingTestContext, assert) {
    const source = '```js title\nconst x = 1;\n```\n\n    indented';

    await render(
      <template>
        <Markdown @markdown={{source}}>
          <:codeBlock as |codeBlock|>
            <output
              class="code"
              data-language={{codeBlock.language}}
            >{{codeBlock.code}}</output>
          </:codeBlock>
        </Markdown>
      </template>,
    );

    assert
      .dom('.code')
      .hasAttribute('data-language', 'js')
      .hasText('const x = 1;');
    assert
      .dom('.cds-aichat-markdown pre code')
      .hasText('indented', 'an indented block renders the default way');
  });

  test('the codeBlock block follows a streamed code block', async function (this: RenderingTestContext, assert) {
    const markdown = tracked('```js\nconst x');

    await render(
      <template>
        <Markdown @markdown={{markdown.value}} @streaming={{true}}>
          <:codeBlock as |codeBlock|>
            <output
              class="code"
              data-streaming={{if codeBlock.isStreaming "yes" "no"}}
            >{{codeBlock.code}}</output>
          </:codeBlock>
        </Markdown>
      </template>,
    );

    assert
      .dom('.code')
      .hasText('const x')
      .hasAttribute('data-streaming', 'yes');

    const code = this.element.querySelector('.code');

    markdown.value += ' = 1;\n```';
    await settled();

    assert.dom('.code').hasText('const x = 1;');
    assert.strictEqual(this.element.querySelector('.code'), code);
  });

  test('it removes <style> elements, which would style the whole page', async function (this: RenderingTestContext, assert) {
    const source =
      'Hello\n\n<style>.outside { visibility: hidden }</style>\n\n<svg><style>.outside {}</style></svg>';

    await render(<template><Markdown @markdown={{source}} /></template>);

    assert.dom('.cds-aichat-markdown svg').exists();
    assert.dom('.cds-aichat-markdown style').doesNotExist();
  });
});
