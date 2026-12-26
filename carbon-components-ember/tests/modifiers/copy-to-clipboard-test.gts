import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, find, render } from '@ember/test-helpers';
import Toggletip from '#src/components/toggletip.gts';
import copyToClipboard from '#src/modifiers/copy-to-clipboard.ts';
import { setupClipboard } from '../helpers';

module('Integration | Modifier | copyToClipboard', (hooks) => {
  setupRenderingTest(hooks);
  const clipboard = setupClipboard(hooks);

  test('copies @text on click and reports success', async function (assert) {
    const copied: string[] = [];
    const onSuccess = (text: string) => copied.push(text);

    await render(
      <template>
        <button
          type="button"
          {{copyToClipboard text="hello" onSuccess=onSuccess}}
        >Copy</button>
      </template>,
    );
    await click('button');

    assert.deepEqual(clipboard.copied, ['hello']);
    assert.deepEqual(copied, ['hello']);
  });

  test('reads a text function when clicked', async function (assert) {
    let value = 'first';
    const text = () => value;

    await render(
      <template>
        <button type="button" {{copyToClipboard text=text}}>Copy</button>
      </template>,
    );
    value = 'second';
    await click('button');

    assert.deepEqual(clipboard.copied, ['second']);
  });

  test('copies an input target by id, using its value', async function (assert) {
    await render(
      <template>
        <input id="key" value="secret-key" />
        <button type="button" {{copyToClipboard target="key"}}>Copy</button>
      </template>,
    );
    await click('button');

    assert.deepEqual(clipboard.copied, ['secret-key']);
  });

  test('skips visually hidden text in a target element', async function (assert) {
    const target = document.createElement('p');

    target.innerHTML =
      'Token <span class="cds--visually-hidden">(hidden)</span>abc';

    await render(
      <template>
        <button type="button" {{copyToClipboard target=target}}>Copy</button>
      </template>,
    );
    await click('button');

    assert.deepEqual(clipboard.copied, ['Token abc']);
  });

  test('falls back to execCommand when the Clipboard API rejects', async function (assert) {
    clipboard.denied = true;
    const copied: string[] = [];
    const onSuccess = (text: string) => copied.push(text);
    // eslint-disable-next-line @typescript-eslint/unbound-method -- restored below
    const execCommand = document.execCommand;
    const data = new DataTransfer();
    let prevented = false;

    // As the browser does, without the user gesture a test lacks.
    document.execCommand = () => {
      const event = new ClipboardEvent('copy', {
        bubbles: true,
        cancelable: true,
        clipboardData: data,
      });

      prevented = !document.body.dispatchEvent(event);

      return true;
    };

    try {
      await render(
        <template>
          <button
            type="button"
            {{copyToClipboard text="hello" onSuccess=onSuccess}}
          >Copy</button>
        </template>,
      );
      await click('button');
    } finally {
      document.execCommand = execCommand;
    }

    assert.strictEqual(data.getData('text/plain'), 'hello');
    assert.true(prevented, "instead of the page's selection");
    assert.deepEqual(copied, ['hello']);
  });

  test('the execCommand fallback selects something for a browser that needs it, and puts the selection back', async function (assert) {
    clipboard.denied = true;
    // eslint-disable-next-line @typescript-eslint/unbound-method -- restored below
    const execCommand = document.execCommand;
    const selection = document.getSelection()!;
    const data = new DataTransfer();

    // As in Safari.
    document.execCommand = () => {
      if (!selection.isCollapsed) {
        document.body.dispatchEvent(
          new ClipboardEvent('copy', { bubbles: true, clipboardData: data }),
        );
      }

      return !selection.isCollapsed;
    };

    try {
      await render(
        <template>
          <button type="button" {{copyToClipboard text="hello"}}>Copy</button>
        </template>,
      );
      selection.collapse(find('button'), 0);
      await click('button');
    } finally {
      document.execCommand = execCommand;
    }

    assert.strictEqual(data.getData('text/plain'), 'hello');
    assert.true(selection.isCollapsed);
    assert.strictEqual(selection.anchorNode, find('button'));
    assert.dom('button').isFocused();
  });

  test('the execCommand fallback leaves focus where it is, so a toggletip stays open', async function (assert) {
    clipboard.denied = true;
    // eslint-disable-next-line @typescript-eslint/unbound-method -- restored below
    const execCommand = document.execCommand;
    let blurs = 0;
    const onBlur = () => blurs++;

    document.execCommand = () => {
      document.body.dispatchEvent(
        new ClipboardEvent('copy', {
          bubbles: true,
          clipboardData: new DataTransfer(),
        }),
      );

      return true;
    };

    try {
      await render(
        <template>
          <Toggletip as |t|>
            <t.Button @label="info">i</t.Button>
            <t.Content>
              <button
                type="button"
                id="copy"
                {{on "focusout" onBlur}}
                {{copyToClipboard text="hello"}}
              >Copy</button>
            </t.Content>
          </Toggletip>
        </template>,
      );
      await click('.cds--toggletip-button');
      await click('#copy');
    } finally {
      document.execCommand = execCommand;
    }

    assert.strictEqual(blurs, 0);
    assert.dom('#copy').isFocused();
    assert.dom('.cds--toggletip').hasClass('cds--toggletip--open');
  });

  test('reports an error when both ways fail', async function (assert) {
    clipboard.denied = true;
    const failed: [string, unknown][] = [];
    const onError = (text: string, error: unknown) =>
      failed.push([text, error]);
    // eslint-disable-next-line @typescript-eslint/unbound-method -- restored below
    const execCommand = document.execCommand;

    document.execCommand = () => false;

    try {
      await render(
        <template>
          <button
            type="button"
            {{copyToClipboard text="hello" onError=onError}}
          >Copy</button>
        </template>,
      );
      await click('button');
    } finally {
      document.execCommand = execCommand;
    }

    assert.strictEqual(failed[0]?.[0], 'hello');
    assert.strictEqual(
      (failed[0]?.[1] as DOMException).name,
      'NotAllowedError',
    );
  });
});
