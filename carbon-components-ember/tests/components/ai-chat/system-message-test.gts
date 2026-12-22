import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import SystemMessage from '#src/components/ai-chat/system-message.gts';
import Headset from '#src/components/icons/headset.ts';

import type { TOC } from '@ember/component/template-only';

// An icon of the caller's that names itself.
const LabelledIcon: TOC<{ Element: SVGSVGElement }> = <template>
  <svg role="img" aria-label="Agent" ...attributes></svg>
</template>;

module('Integration | Component | ai-chat/SystemMessage', (hooks) => {
  setupRenderingTest(hooks);

  test('it is a status line holding the default block, with no aria-live', async function (assert) {
    await render(
      <template>
        <SystemMessage>Agent joined</SystemMessage>
      </template>,
    );

    assert
      .dom('.cds-aichat-system-message')
      .hasAttribute('role', 'status')
      .doesNotHaveAttribute('aria-live');
    assert.dom('.cds-aichat-system-message__text').hasText('Agent joined');
    assert.dom('.cds-aichat-system-message__icon').doesNotExist();
  });

  test('by default it adds its own outer spacing', async function (assert) {
    await render(
      <template>
        <SystemMessage>x</SystemMessage>
      </template>,
    );

    const root = document.querySelector('.cds-aichat-system-message')!;

    assert.dom(root).doesNotHaveClass('cds-aichat-system-message--inline');
    assert.notStrictEqual(getComputedStyle(root).marginBlockStart, '0px');
  });

  test('@inline adds no outer margin', async function (assert) {
    await render(
      <template>
        <SystemMessage @inline={{true}}>x</SystemMessage>
      </template>,
    );

    const root = document.querySelector('.cds-aichat-system-message')!;

    assert.dom(root).hasClass('cds-aichat-system-message--inline');
    assert.strictEqual(getComputedStyle(root).marginBlockStart, '0px');
    assert.strictEqual(getComputedStyle(root).marginInlineStart, '0px');
  });

  test('@divider draws a line above the message', async function (assert) {
    await render(
      <template>
        <SystemMessage>a</SystemMessage>
        <SystemMessage @divider={{true}}>b</SystemMessage>
      </template>,
    );

    const [plain, divided] = Array.from(
      document.querySelectorAll('.cds-aichat-system-message'),
    ).map((el) => getComputedStyle(el).borderBlockStartWidth);

    assert.strictEqual(plain, '0px');
    assert.strictEqual(divided, '1px');
  });

  test('@responseStopped styles the text as the stopped indicator', async function (assert) {
    await render(
      <template>
        <SystemMessage @responseStopped={{true}}>Stopped</SystemMessage>
      </template>,
    );

    assert
      .dom('.cds-aichat-system-message__text')
      .hasClass('cds-aichat-system-message__text--response-stopped');
    assert.strictEqual(
      getComputedStyle(
        document.querySelector('.cds-aichat-system-message__text')!,
      ).fontStyle,
      'italic',
    );
  });

  test('without @responseStopped the text is upright', async function (assert) {
    await render(
      <template>
        <SystemMessage>x</SystemMessage>
      </template>,
    );

    assert
      .dom('.cds-aichat-system-message__text')
      .doesNotHaveClass('cds-aichat-system-message__text--response-stopped');
  });

  test('@icon renders before the text, hidden from assistive technology', async function (assert) {
    await render(
      <template>
        <SystemMessage @icon={{Headset}}>x</SystemMessage>
      </template>,
    );

    assert
      .dom('.cds-aichat-system-message__icon svg')
      .hasAttribute('aria-hidden', 'true');
    assert.strictEqual(
      document.querySelector('.cds-aichat-system-message__icon')!
        .nextElementSibling,
      document.querySelector('.cds-aichat-system-message__text'),
    );
  });

  test("an @icon that names itself is hidden too, as upstream's always is", async function (assert) {
    await render(
      <template>
        <SystemMessage @icon={{LabelledIcon}}>The agent joined</SystemMessage>
      </template>,
    );

    assert
      .dom('.cds-aichat-system-message__icon')
      .hasAttribute('aria-hidden', 'true');
  });

  test('...attributes land on the root', async function (assert) {
    await render(
      <template>
        <SystemMessage data-test-system class="extra">x</SystemMessage>
      </template>,
    );

    assert
      .dom('.cds-aichat-system-message')
      .hasAttribute('data-test-system')
      .hasClass('extra');
  });
});
