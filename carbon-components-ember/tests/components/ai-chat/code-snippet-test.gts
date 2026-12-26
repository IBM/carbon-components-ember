import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  waitUntil,
  find,
  findAll,
  settled,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { hasPendingWaiters } from '@ember/test-waiters';
import Component from '@glimmer/component';
import { EditorView } from '@codemirror/view';
import { language as codeLanguage } from '@codemirror/language';
import { languages } from '@codemirror/language-data';
import CodeSnippet from '#src/components/ai-chat/code-snippet.gts';
import { resetCodeMirrorRuntimeForTests } from '#src/components/ai-chat/-code-snippet/codemirror-loader.ts';
import { Add } from '#src/icons.ts';
import { nonce, setupClipboard } from '../../helpers';

async function waitForEditor() {
  // The very first invocation of this helper in the whole suite is the only
  // one that pays for a genuinely cold dynamic import() of the CodeMirror
  // runtime chunk over the dev server - resetCodeMirrorRuntimeForTests()
  // only clears this addon's own module-level promise/runtime variables,
  // not the browser's underlying ES-module graph cache, so every later
  // "cold-seeming" mount actually resolves from that cache almost
  // instantly. A real cold fetch+parse+eval can exceed waitUntil's default
  // 1000ms timeout under CI load, so give it more headroom here.
  await waitUntil(() => find('.cm-content'), { timeout: 5000 });
}

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

// Makes a language's grammar arrive late, as over a slow network. Returns the
// restore.
function delayLanguage(name: string, ms: number) {
  const description = languages.find((entry) => entry.name === name)!;
  const load = description.load.bind(description);

  description.load = () => sleep(ms).then(load);

  return () => {
    delete (description as { load?: unknown }).load;
  };
}

module('Integration | Component | ai-chat/CodeSnippet', (hooks) => {
  setupRenderingTest(hooks);
  const clipboard = setupClipboard(hooks);

  hooks.afterEach(() => {
    // The CodeMirror runtime chunk is a module-level singleton (mirroring
    // `-prompt-line/rich-loader.ts`'s own precedent) - without resetting it,
    // the first test to mount a snippet permanently warms it for every
    // later test in this file.
    resetCodeMirrorRuntimeForTests();
  });

  test('renders @code inside the CodeMirror editor', async function (assert) {
    await render(<template><CodeSnippet @code="const x = 1;" /></template>);

    await waitForEditor();

    assert.dom('.cm-content').hasText('const x = 1;');
    assert.dom('.cds-aichat-snippet__editor-skeleton').doesNotExist();
  });

  test('an external (controlled) @code change updates the editor via a throttled diff, not a full reset', async function (assert) {
    class State {
      @tracked code = 'line one';
    }
    const state = new State();

    class Host extends Component {
      state = state;
      <template><CodeSnippet @code={{this.state.code}} /></template>
    }

    await render(<template><Host /></template>);
    await waitForEditor();
    assert.dom('.cm-content').hasText('line one');

    state.code = 'line one\nline two';
    await settled();
    // The content-sync throttle's leading edge applies immediately. Each
    // source line becomes its own `.cm-line` DOM node with no literal
    // newline character joining them, so assert per-line rather than on
    // `.cm-content`'s concatenated `textContent`.
    await waitUntil(
      () => document.querySelectorAll('.cm-content .cm-line').length === 2,
    );
    const lines = [...document.querySelectorAll('.cm-content .cm-line')].map(
      (el) => el.textContent,
    );

    assert.deepEqual(lines, ['line one', 'line two']);
  });

  test('@editable renders an editable surface and fires @onChange on edit', async function (assert) {
    const calls: string[] = [];
    const onChange = (value: string) => calls.push(value);

    await render(
      <template>
        <CodeSnippet @code="" @editable={{true}} @onChange={{onChange}} />
      </template>,
    );
    await waitForEditor();

    assert
      .dom('.cds-aichat-snippet-container')
      .hasAttribute('aria-multiline', 'true');
    assert
      .dom('.cds-aichat-snippet-container')
      .hasAttribute('aria-readonly', 'false');
    assert.dom('.cm-content').hasAttribute('contenteditable', 'true');

    const content = find('.cm-content') as HTMLElement;

    content.focus();
    document.execCommand('insertText', false, 'hi');
    await settled();

    assert.true(
      calls.includes('hi'),
      `expected an @onChange call with 'hi', got ${JSON.stringify(calls)}`,
    );
  });

  test('a non-editable snippet has no contenteditable surface', async function (assert) {
    await render(<template><CodeSnippet @code="const x = 1;" /></template>);
    await waitForEditor();

    assert.dom('.cm-content').hasAttribute('contenteditable', 'false');
  });

  test('@hideHeader hides the toolbar', async function (assert) {
    await render(
      <template><CodeSnippet @code="x" @hideHeader={{true}} /></template>,
    );
    await waitForEditor();

    assert.dom('.cds-aichat-snippet__header').doesNotExist();
  });

  test('the copy action is the first toolbar action unless @hideCopyButton is set', async function (assert) {
    await render(<template><CodeSnippet @code="const x = 1;" /></template>);
    await waitForEditor();

    assert
      .dom('.cds-aichat-toolbar__actions-container button')
      .exists({ count: 1 });
  });

  test('@hideCopyButton removes the copy action', async function (assert) {
    await render(
      <template>
        <CodeSnippet @code="const x = 1;" @hideCopyButton={{true}} />
      </template>,
    );
    await waitForEditor();

    assert.dom('.cds-aichat-toolbar__actions-container button').doesNotExist();
  });

  test('clicking the copy action copies @code to the clipboard', async function (assert) {
    await render(<template><CodeSnippet @code="const x = 1;" /></template>);
    await waitForEditor();

    await click('.cds-aichat-toolbar__actions-container button');
    assert.deepEqual(clipboard.copied, ['const x = 1;']);
  });

  test('@actions render after the copy action', async function (assert) {
    let clicks = 0;
    const actions = [
      { text: 'Regenerate', icon: Add, onClick: () => clicks++ },
    ];

    await render(
      <template><CodeSnippet @code="x" @actions={{actions}} /></template>,
    );
    await waitForEditor();

    assert
      .dom('.cds-aichat-toolbar__actions-container button')
      .exists({ count: 2 });
  });

  test('fixedActions come after the actions, and a decorator before them', async function (assert) {
    await render(
      <template>
        <CodeSnippet @code="x">
          <:fixedActions>
            <button type="button" data-test-fixed>Run</button>
          </:fixedActions>
          <:decorator><span data-test-decorator>AI</span></:decorator>
        </CodeSnippet>
      </template>,
    );
    await waitForEditor();

    const copy = find('.cds-aichat-toolbar__actions-container button')!;
    const isBefore = (a: Element, b: Element) =>
      Boolean(a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING);

    assert.true(isBefore(find('[data-test-decorator]')!, copy));
    assert.true(isBefore(copy, find('[data-test-fixed]')!));
  });

  test('the header keeps its height when the code fills its container', async function (assert) {
    await render(
      <template>
        <style nonce={{nonce}}>
          .test-frame {
            block-size: 600px;
          }
        </style>
        <CodeSnippet @code="const x = 1;" />
        <div class="test-frame">
          <CodeSnippet
            @code="const x = 1;"
            @maxCollapsedNumberOfRows={{0}}
            @maxExpandedNumberOfRows={{0}}
          />
        </div>
      </template>,
    );
    await waitForEditor();

    const [header, filling] = findAll('.cds-aichat-snippet__header').map(
      (element) => element.getBoundingClientRect().height,
    );

    assert.strictEqual(filling, header);
  });

  test('@disabled applies the disabled modifier class', async function (assert) {
    await render(
      <template><CodeSnippet @code="x" @disabled={{true}} /></template>,
    );
    await waitForEditor();

    assert.dom('.cds-aichat-code-snippet--disabled').exists();
  });

  test('destroying the component tears down the CodeMirror editor without error', async function (assert) {
    await render(<template><CodeSnippet @code="const x = 1;" /></template>);
    await waitForEditor();

    await render(<template></template>);
    assert.dom('.cm-content').doesNotExist();
  });

  test('@language + @highlight + @detectLanguage locks in and renders the language label', async function (assert) {
    await render(
      <template>
        <CodeSnippet
          @code="const x = 1;"
          @language="javascript"
          @highlight={{true}}
          @detectLanguage={{true}}
        />
      </template>,
    );
    await waitForEditor();
    await waitUntil(() => find('.cds-aichat-snippet__language'));

    assert.dom('.cds-aichat-snippet__language').hasText('JavaScript');
  });

  test('without @detectLanguage or @language, no language label renders', async function (assert) {
    await render(
      <template>
        <CodeSnippet @code="const x = 1;" @highlight={{true}} />
      </template>,
    );
    await waitForEditor();

    assert.dom('.cds-aichat-snippet__language').doesNotExist();
  });

  test('pure content-based language detection locks in a language label after the detection delay', async function (assert) {
    const pythonCode = [
      'def greet(name):',
      '    if name:',
      '        print(name)',
    ].join('\n');

    // render() settles only after the detection delay, so look before then.
    const rendered = render(
      <template>
        <CodeSnippet @code={{pythonCode}} @detectLanguage={{true}} />
      </template>,
    );

    await waitForEditor();

    assert
      .dom('.cds-aichat-snippet__language')
      .doesNotExist('no @language was given, so nothing is locked in yet');

    // The delay holds a test waiter, so a story's screenshot waits for it.
    await waitUntil(() => !hasPendingWaiters(), { timeout: 5000 });
    assert.dom('.cds-aichat-snippet__language').hasText('Python');
    await rendered;
  });

  test('@maxCollapsedNumberOfRows shows a "Show more" button once content exceeds it, and toggling it expands/collapses the container', async function (assert) {
    const manyLines = Array.from(
      { length: 20 },
      (_, i) => `const line${i} = ${i};`,
    ).join('\n');

    await render(
      <template>
        <CodeSnippet @code={{manyLines}} @maxCollapsedNumberOfRows={{3}} />
      </template>,
    );
    await waitForEditor();

    await waitUntil(() => find('.cds-aichat-snippet__footer button'));
    assert.dom('.cds-aichat-snippet-container--collapsed').exists();
    assert.dom('.cds-aichat-snippet__footer button').hasText('Show more');

    await click('.cds-aichat-snippet__footer button');
    assert.dom('.cds-aichat-snippet-container--collapsed').doesNotExist();
    assert.dom('.cds-aichat-snippet__footer button').hasText('Show less');

    await click('.cds-aichat-snippet__footer button');
    assert.dom('.cds-aichat-snippet-container--collapsed').exists();
    assert.dom('.cds-aichat-snippet__footer button').hasText('Show more');
  });

  test('@language="diff" colors inserted/deleted lines via the diff decorator', async function (assert) {
    const diffCode = [
      'diff --git a/file.txt b/file.txt',
      '--- a/file.txt',
      '+++ b/file.txt',
      '@@ -1,2 +1,2 @@',
      '-old line',
      '+new line',
    ].join('\n');

    await render(
      <template>
        <CodeSnippet @code={{diffCode}} @language="diff" @highlight={{true}} />
      </template>,
    );
    await waitForEditor();

    await waitUntil(
      () => find('.cm-diff-line-inserted') && find('.cm-diff-line-deleted'),
    );
    assert.dom('.cm-diff-line-inserted').hasText('+new line');
    assert.dom('.cm-diff-line-deleted').hasText('-old line');
    // Metadata lines starting with `+++`/`---` are not colored as insert/delete.
    const insertedLines = [
      ...document.querySelectorAll('.cm-diff-line-inserted'),
    ].map((el) => el.textContent);
    const deletedLines = [
      ...document.querySelectorAll('.cm-diff-line-deleted'),
    ].map((el) => el.textContent);

    assert.false(insertedLines.includes('+++ b/file.txt'));
    assert.false(deletedLines.includes('--- a/file.txt'));
  });

  test('changing @editable, @hideLineNumbers or @hideFold rebuilds the editor', async function (assert) {
    const editable = tracked(false);
    const hideLineNumbers = tracked(false);
    const hideFold = tracked(false);

    await render(
      <template>
        <CodeSnippet
          @code="const x = 1;"
          @editable={{editable.value}}
          @hideLineNumbers={{hideLineNumbers.value}}
          @hideFold={{hideFold.value}}
        />
      </template>,
    );
    await waitForEditor();
    assert.dom('.cm-content').hasAttribute('contenteditable', 'false');
    assert.dom('.cm-lineNumbers').exists();
    assert.dom('.cm-foldGutter').exists();

    editable.value = true;
    await waitUntil(() => find('.cm-content[contenteditable="true"]'));
    assert.dom('.cm-content').hasAttribute('contenteditable', 'true');

    hideLineNumbers.value = true;
    // No .cm-content exists between destroying the editor and recreating it.
    await waitUntil(() => find('.cm-content') && !find('.cm-lineNumbers'));
    assert.dom('.cm-lineNumbers').doesNotExist();

    hideFold.value = true;
    await waitUntil(() => find('.cm-content') && !find('.cm-foldGutter'));
    assert.dom('.cm-foldGutter').doesNotExist();
    assert.dom('.cm-content').hasText('const x = 1;');
  });

  test('two snippets load the same language together', async function (assert) {
    const warnings: unknown[] = [];
    const { warn } = console;

    console.warn = (...args: unknown[]) => warnings.push(args);

    try {
      await render(
        <template>
          <CodeSnippet
            @code="fn main() {}"
            @language="rust"
            @highlight={{true}}
          />
          <CodeSnippet
            @code="fn main() {}"
            @language="rust"
            @highlight={{true}}
          />
        </template>,
      );
      await waitUntil(() => findAll('.cm-content').length === 2, {
        timeout: 5000,
      });
    } finally {
      console.warn = warn;
    }

    assert.deepEqual(warnings, []);

    for (const content of findAll('.cm-content')) {
      assert.dom('.cm-line span', content).exists('it is highlighted');
    }
  });

  test('changing @language re-resolves the language', async function (assert) {
    const language = tracked('javascript');

    await render(
      <template>
        <CodeSnippet
          @code="x = 1"
          @language={{language.value}}
          @highlight={{true}}
          @detectLanguage={{true}}
        />
      </template>,
    );
    await waitForEditor();
    await waitUntil(() => find('.cds-aichat-snippet__language'));
    assert.dom('.cds-aichat-snippet__language').hasText('JavaScript');

    language.value = 'python';
    await waitUntil(
      () => find('.cds-aichat-snippet__language')?.textContent === 'Python',
    );
    assert.dom('.cds-aichat-snippet__language').hasText('Python');
  });

  test('changing @ariaLabelReadOnly relabels the editor', async function (assert) {
    const label = tracked('Example code');

    await render(
      <template>
        <CodeSnippet @code="const x = 1;" @ariaLabelReadOnly={{label.value}} />
      </template>,
    );
    await waitForEditor();
    assert.dom('.cm-content').hasAttribute('aria-label', 'Example code');

    label.value = 'Updated code';
    await waitUntil(
      () => find('.cm-content')?.getAttribute('aria-label') === 'Updated code',
    );
    assert.dom('.cm-content').hasAttribute('aria-label', 'Updated code');
  });

  test("the editor's own text follows the app's language", async function (assert) {
    const language = tracked('en');
    const german: Record<string, string> = {
      'carbon.ai-chat.code-snippet.fold-collapse-label': 'Zuklappen',
      'carbon.ai-chat.code-snippet.folded-code': 'zugeklappter Code',
      'carbon.ai-chat.code-snippet.unfold': 'aufklappen',
    };

    this.owner.lookup('service:carbon.i18n').configure({
      translate: (id) => (language.value === 'de' ? german[id] : undefined),
    });

    await render(
      <template>
        <CodeSnippet
          @code="function a() {
  return 1;
}

function b() {
  return 2;
}"
          @language="javascript"
          @highlight={{true}}
        />
      </template>,
    );
    await waitForEditor();

    const marker = (label: string) =>
      find(`.cm-foldGutter [role="button"][aria-label="${label}"]`);

    await waitUntil(() => marker('Collapse code block'), { timeout: 5000 });
    await click(marker('Collapse code block')!);
    assert
      .dom('.cm-foldPlaceholder')
      .hasAttribute('aria-label', 'folded code')
      .hasAttribute('title', 'unfold');

    const editor = find('.cm-editor');

    language.value = 'de';
    await waitUntil(() => marker('Zuklappen'));
    assert
      .dom('.cm-foldPlaceholder')
      .exists({ count: 1 }, 'the code stays folded')
      .hasAttribute('aria-label', 'zugeklappter Code')
      .hasAttribute('title', 'aufklappen');
    assert.strictEqual(find('.cm-editor'), editor, 'the editor stays');
  });

  test('arguments set again to the same values keep what was typed', async function (assert) {
    const message = tracked({ code: 'original', editable: true });

    await render(
      <template>
        <CodeSnippet
          @code={{message.value.code}}
          @editable={{message.value.editable}}
        />
      </template>,
    );
    await waitForEditor();

    const editor = find('.cm-content') as HTMLElement;

    editor.focus();
    document.execCommand('insertText', false, 'typed ');
    await settled();

    message.value = { ...message.value };
    await settled();

    assert.strictEqual(document.activeElement, editor, 'the same editor');
    assert.dom(editor).hasText('typed original');

    message.value = { ...message.value, code: 'replaced' };
    await waitUntil(() => editor.textContent === 'replaced');
    assert.dom(editor).hasText('replaced');
  });

  test('a @language that changes while the editor loads applies', async function (assert) {
    const show = tracked(false);
    const language = tracked('haskell');
    const restore = delayLanguage('Haskell', 300);

    try {
      await render(
        <template>
          {{#if show.value}}
            <CodeSnippet
              @code="x = 1"
              @language={{language.value}}
              @highlight={{true}}
            />
          {{/if}}
        </template>,
      );
      show.value = true;
      await sleep(100);
      assert.dom('.cm-content').doesNotExist('still loading');

      language.value = 'ruby';
      await waitForEditor();
      await settled();
    } finally {
      restore();
    }

    assert.dom('.cds-aichat-snippet__language').hasText('Ruby');
  });

  test('the last @language wins when an earlier one loads later', async function (assert) {
    const language = tracked('javascript');

    await render(
      <template>
        <CodeSnippet
          @code="x = 1"
          @language={{language.value}}
          @highlight={{true}}
        />
      </template>,
    );
    await waitForEditor();

    const view = EditorView.findFromDOM(find('.cm-editor') as HTMLElement)!;
    const restore = delayLanguage('Fortran', 300);

    try {
      language.value = 'fortran';
      await sleep(10);
      language.value = 'javascript';
      await sleep(600);
      await settled();
    } finally {
      restore();
    }

    assert.strictEqual(view.state.facet(codeLanguage)?.name, 'javascript');
  });

  test('a detected grammar that loads late does not replace @language', async function (assert) {
    const code = tracked('');
    const language = tracked<string | undefined>(undefined);

    await render(
      <template>
        <CodeSnippet
          @code={{code.value}}
          @language={{language.value}}
          @highlight={{true}}
        />
      </template>,
    );
    await waitForEditor();

    const view = EditorView.findFromDOM(find('.cm-editor') as HTMLElement)!;
    const restore = delayLanguage('Python', 300);

    try {
      code.value =
        "def add(a, b):\n    return a + b\n\nif __name__ == '__main__':\n    print(add(1, 2))";
      await sleep(50);
      language.value = 'javascript';
      await sleep(600);
      await settled();
    } finally {
      restore();
    }

    assert.strictEqual(view.state.facet(codeLanguage)?.name, 'javascript');
  });

  test('one removed while its language loads leaves no editor behind', async function (assert) {
    const show = tracked(true);
    const restore = delayLanguage('Haskell', 300);
    // eslint-disable-next-line @typescript-eslint/unbound-method -- saved to restore after stubbing
    const { addEventListener, removeEventListener } = window;
    let listening = 0;

    // A CodeMirror view listens for "scrollend" until it's destroyed.
    window.addEventListener = (
      ...args: Parameters<typeof addEventListener>
    ) => {
      listening += args[0] === 'scrollend' ? 1 : 0;
      addEventListener.apply(window, args);
    };

    window.removeEventListener = (
      ...args: Parameters<typeof removeEventListener>
    ) => {
      listening -= args[0] === 'scrollend' ? 1 : 0;
      removeEventListener.apply(window, args);
    };

    try {
      await render(
        <template>
          {{#if show.value}}
            <CodeSnippet
              @code="x = 1"
              @language="haskell"
              @highlight={{true}}
            />
          {{/if}}
        </template>,
      );
      await sleep(50);
      show.value = false;
      await sleep(600);
      await settled();
    } finally {
      restore();
      window.addEventListener = addEventListener;
      window.removeEventListener = removeEventListener;
    }

    assert.strictEqual(listening, 0);
  });
});
