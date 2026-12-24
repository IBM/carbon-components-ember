import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, find, rerender } from '@ember/test-helpers';
import ChainOfThoughtToggle from '#src/components/ai-chat/chain-of-thought-toggle.gts';
import { tracked } from '@glimmer/tracking';

module('Integration | Component | ai-chat/ChainOfThoughtToggle', (hooks) => {
  setupRenderingTest(hooks);

  test('uncontrolled: it toggles its own label/aria-expanded on click', async function (assert) {
    await render(
      <template><ChainOfThoughtToggle @panelId="my-panel" /></template>,
    );

    assert.dom('button').hasAttribute('aria-expanded', 'false');
    assert.dom('button').hasAttribute('aria-controls', 'my-panel');
    assert
      .dom('.cds-aichat-chain-of-thought-toggle__label')
      .hasText('Show chain of thought');

    await click('button');
    assert.dom('button').hasAttribute('aria-expanded', 'true');
    assert
      .dom('.cds-aichat-chain-of-thought-toggle__label')
      .hasText('Hide chain of thought');
  });

  test('@onToggle makes it controlled: it follows @open and reports clicks instead of managing its own state', async function (assert) {
    const open = tracked(false);
    let reportedOpen: boolean | undefined;

    const onToggle = (value: boolean) => {
      reportedOpen = value;
    };

    await render(
      <template>
        <ChainOfThoughtToggle @open={{open.value}} @onToggle={{onToggle}} />
      </template>,
    );

    assert.dom('button').hasAttribute('aria-expanded', 'false');

    await click('button');

    // Clicking reports the intended next state, but does not itself change
    // the rendered state — the consumer must feed it back via @open.
    assert.strictEqual(reportedOpen, true);
    assert.dom('button').hasAttribute('aria-expanded', 'false');

    open.value = true;
    await rerender();

    assert.dom('button').hasAttribute('aria-expanded', 'true');
  });

  test('custom labels and disabled state', async function (assert) {
    await render(
      <template>
        <ChainOfThoughtToggle
          @open={{true}}
          @openLabelText="Custom open"
          @closedLabelText="Custom closed"
          @disabled={{true}}
        />
      </template>,
    );

    assert
      .dom('.cds-aichat-chain-of-thought-toggle__label')
      .hasText('Custom open');
    assert.dom('button').isDisabled();
  });

  test('an @open seed without @onToggle is only an initial value, not a permanent lock', async function (assert) {
    await render(<template><ChainOfThoughtToggle @open={{true}} /></template>);

    assert.dom('button').hasAttribute('aria-expanded', 'true');
    assert
      .dom('.cds-aichat-chain-of-thought-toggle__label')
      .hasText('Hide chain of thought');

    await click('button');
    assert
      .dom('button')
      .hasAttribute(
        'aria-expanded',
        'false',
        'click flips it, unlike a truly controlled usage',
      );
    assert
      .dom('.cds-aichat-chain-of-thought-toggle__label')
      .hasText('Show chain of thought');
  });

  test('its chevron points down while open', async function (assert) {
    await render(<template><ChainOfThoughtToggle /></template>);
    const chevron = find('svg')!;

    // Its rotation is a transition, so end it.
    const turn = () => {
      chevron.getAnimations().forEach((animation) => animation.finish());

      const { a, b } = new DOMMatrix(getComputedStyle(chevron).transform);

      return Math.round((Math.atan2(b, a) * 180) / Math.PI);
    };

    assert.strictEqual(turn(), -90);

    await click('button');
    assert.strictEqual(turn(), 0);

    await click('button');
    assert.strictEqual(turn(), -90);
  });
});
