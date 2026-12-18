import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click } from '@ember/test-helpers';
import closeOnOutsideClick from '#src/modifiers/close-on-outside-click.ts';

module('Integration | Modifier | closeOnOutsideClick', (hooks) => {
  setupRenderingTest(hooks);

  test('calls back for a click outside, not one inside or one `inside` counts', async function (assert) {
    let calls = 0;
    const onOutsideClick = () => void calls++;
    const elsewhere = document.createElement('div');

    document.body.append(elsewhere);
    const inside = (node: Node) => elsewhere.contains(node);

    try {
      await render(
        <template>
          <div id="outside"></div>
          <div {{closeOnOutsideClick onOutsideClick inside=inside}}>
            <span id="child"></span>
          </div>
        </template>,
      );

      await click('#child');
      await click(elsewhere);
      assert.strictEqual(calls, 0);

      await click('#outside');
      assert.strictEqual(calls, 1);
    } finally {
      elsewhere.remove();
    }
  });

  test('a click in a shadow root counts as inside the element there', async function (assert) {
    let calls = 0;
    const onOutsideClick = () => void calls++;
    const host = document.createElement('div');

    document.body.append(host);
    const root = host.attachShadow({ mode: 'open' });

    // A click crosses out of a shadow root, as `click()`'s events don't.
    const press = (target: Element) => {
      for (const type of ['pointerdown', 'mousedown', 'mouseup', 'click']) {
        target.dispatchEvent(
          new MouseEvent(type, { bubbles: true, composed: true, detail: 1 }),
        );
      }
    };

    try {
      await render(
        <template>
          {{#in-element root insertBefore=null}}
            <div {{closeOnOutsideClick onOutsideClick}}>
              <span id="child"></span>
            </div>
          {{/in-element}}
        </template>,
      );

      press(root.querySelector('#child')!);
      assert.strictEqual(calls, 0);

      press(host);
      assert.strictEqual(calls, 1);
    } finally {
      host.remove();
    }
  });
});
