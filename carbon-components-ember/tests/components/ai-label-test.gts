import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, find, focus } from '@ember/test-helpers';
import AILabel from '#src/components/ai-label.gts';
import { findButton, nonce } from '../helpers';

module('Integration | Component | AILabel', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a default label', async function (assert) {
    await render(<template><AILabel /></template>);

    assert.dom('.cds--ai-label').exists();
    assert
      .dom('.cds--ai-label__button')
      .hasClass('cds--ai-label__button--xs')
      .hasClass('cds--ai-label__button--default')
      .hasAttribute('aria-expanded', 'false');
    assert.dom('.cds--ai-label__text').hasText('AI');
    assert
      .dom('.cds--ai-label__button')
      .hasAria('label', 'AI Show information');
  });

  test('opens to the bottom and auto-aligns by default, as Carbon React does', async function (assert) {
    await render(<template><AILabel /></template>);

    assert
      .dom('.cds--popover-container')
      .hasClass('cds--popover--bottom')
      .hasClass('cds--popover--auto-align')
      .hasClass('cds--autoalign');
  });

  test('@autoAlign={{false}} keeps the content on its side', async function (assert) {
    await render(<template><AILabel @autoAlign={{false}} /></template>);

    assert
      .dom('.cds--popover-container')
      .doesNotHaveClass('cds--popover--auto-align')
      .doesNotHaveClass('cds--autoalign');
  });

  module('the offset along the alignment axis', () => {
    // How far left of its button a label's content starts. The labels sit
    // away from the container's edge, so auto-align has no reason to move
    // them.
    const offsetIn = (selector: string) => {
      const button = find(
        `${selector} .cds--ai-label__button`,
      )!.getBoundingClientRect();
      const content = find(
        `${selector} .cds--popover-content`,
      )!.getBoundingClientRect();

      return Math.round(content.left - button.left);
    };

    test('is -24px for a small label, as in Carbon React', async function (assert) {
      await render(
        <template>
          <style nonce={{nonce}}>
            .offset-test__label {
              display: inline-block;
              margin-inline-start: 4rem;
            }
          </style>
          <div class="offset-test__label" data-test-xs>
            <AILabel @align="bottom-start" @defaultOpen={{true}} as |label|>
              <label.Content>Explanation</label.Content>
            </AILabel>
          </div>
        </template>,
      );

      assert.strictEqual(offsetIn('[data-test-xs]'), -24);
    });

    test('is 0 for a larger label', async function (assert) {
      await render(
        <template>
          <style nonce={{nonce}}>
            .offset-test__label {
              display: inline-block;
              margin-inline-start: 4rem;
            }
          </style>
          <div class="offset-test__label" data-test-default>
            <AILabel
              @size="md"
              @align="bottom-start"
              @defaultOpen={{true}}
              as |label|
            >
              <label.Content>Explanation</label.Content>
            </AILabel>
          </div>
          <div class="offset-test__label" data-test-zero>
            <AILabel
              @size="md"
              @align="bottom-start"
              @alignmentAxisOffset={{0}}
              @defaultOpen={{true}}
              as |label|
            >
              <label.Content>Explanation</label.Content>
            </AILabel>
          </div>
        </template>,
      );

      assert.strictEqual(
        offsetIn('[data-test-default]'),
        offsetIn('[data-test-zero]'),
      );
    });

    test('is @alignmentAxisOffset when given', async function (assert) {
      await render(
        <template>
          <style nonce={{nonce}}>
            .offset-test__label {
              display: inline-block;
              margin-inline-start: 4rem;
            }
          </style>
          <div class="offset-test__label" data-test-given>
            <AILabel
              @align="bottom-start"
              @alignmentAxisOffset={{-40}}
              @defaultOpen={{true}}
              as |label|
            >
              <label.Content>Explanation</label.Content>
            </AILabel>
          </div>
        </template>,
      );

      assert.strictEqual(offsetIn('[data-test-given]'), -40);
    });
  });

  test('should take its text, size and label from args', async function (assert) {
    await render(
      <template>
        <AILabel @aiText="KI" @size="mini" @ariaLabel="Mehr erfahren" />
      </template>,
    );

    assert.dom('.cds--ai-label__text').hasText('KI');
    assert
      .dom('.cds--ai-label__button')
      .hasClass('cds--ai-label__button--mini')
      .hasAria('label', 'KI Mehr erfahren');
  });

  test('should show an inline label with its text', async function (assert) {
    await render(
      <template>
        <AILabel @kind="inline" @size="md" @textLabel="Text goes here" />
      </template>,
    );

    assert
      .dom('.cds--ai-label__button')
      .hasClass('cds--ai-label__button--inline')
      .hasClass('cds--ai-label__button--inline-with-content')
      .hasText('AI Text goes here');
    assert.dom('.cds--ai-label__additional-text').hasText('Text goes here');
  });

  test('should open its content and actions', async function (assert) {
    await render(
      <template>
        <AILabel as |label|>
          <label.Content data-test-content>
            <p>Explanation</p>
            <label.Actions data-test-actions>
              <button type="button">View details</button>
            </label.Actions>
          </label.Content>
        </AILabel>
      </template>,
    );

    await click('.cds--ai-label__button');

    assert.dom('.cds--ai-label__button').hasAttribute('aria-expanded', 'true');
    assert.dom('[data-test-content]').hasClass('cds--ai-label-content');
    assert.dom('[data-test-content]').containsText('Explanation');
    assert.dom('[data-test-actions]').hasClass('cds--ai-label-actions');
  });

  test('should show a revert button in place of the label', async function (assert) {
    const onRevertClick = () => assert.step('revert');

    await render(
      <template>
        <AILabel @revertActive={{true}} @onRevertClick={{onRevertClick}} />
      </template>,
    );

    assert.dom('.cds--ai-label').hasClass('cds--ai-label--revert');
    assert.dom('.cds--ai-label__button').doesNotExist();

    await click(findButton('Revert to AI input'));
    assert.verifySteps(['revert']);
  });

  test('@onRevertClick gets the click event', async function (assert) {
    let received: unknown;
    const onRevertClick = (event: MouseEvent) => (received = event);

    await render(
      <template>
        <AILabel @revertActive={{true}} @onRevertClick={{onRevertClick}} />
      </template>,
    );

    await click(findButton('Revert to AI input'));
    assert.true(received instanceof MouseEvent);
  });

  test('an empty @textLabel falls back on the aria label', async function (assert) {
    await render(
      <template><AILabel @textLabel="" @ariaLabel="More" /></template>,
    );

    assert.dom('.cds--ai-label__button').hasAria('label', 'AI More');
  });

  test('@dropShadow and @highContrast go to the content, and the revert button tooltip', async function (assert) {
    await render(
      <template>
        <AILabel @dropShadow={{true}} @highContrast={{false}} />
        <AILabel
          @revertActive={{true}}
          @dropShadow={{true}}
          @highContrast={{false}}
          @className="reverting"
        />
      </template>,
    );

    assert
      .dom('.cds--toggletip')
      .hasClass('cds--popover--drop-shadow')
      .doesNotHaveClass('cds--popover--high-contrast');
    assert
      .dom('.reverting .cds--popover-container')
      .hasClass('cds--popover--drop-shadow')
      .doesNotHaveClass('cds--popover--high-contrast');
  });

  test("the revert button's tooltip has high contrast and no drop shadow by default", async function (assert) {
    await render(<template><AILabel @revertActive={{true}} /></template>);

    assert
      .dom('.cds--popover-container')
      .hasClass('cds--popover--high-contrast')
      .doesNotHaveClass('cds--popover--drop-shadow');
  });

  test("@defaultOpen opens the revert button's tooltip, as in Carbon React", async function (assert) {
    await render(
      <template>
        <AILabel @revertActive={{true}} @defaultOpen={{true}} />
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--open');
  });

  test('@border, @backgroundToken and @isTabTip go to the toggletip', async function (assert) {
    await render(
      <template>
        <AILabel
          @border={{true}}
          @backgroundToken="background"
          @highContrast={{false}}
          @isTabTip={{true}}
        />
      </template>,
    );

    assert
      .dom('.cds--toggletip')
      .hasClass('cds--popover--border')
      .hasClass('cds--popover--background-token__background')
      .hasClass('cds--popover--tab-tip');
  });

  test('@onRequestClose is called when focus leaves the label', async function (assert) {
    const onRequestClose = () => assert.step('close');

    await render(
      <template>
        <button type="button" id="outside">outside</button>
        <AILabel @defaultOpen={{true}} @onRequestClose={{onRequestClose}} />
      </template>,
    );

    await focus('.cds--ai-label__button');
    await focus('#outside');
    assert.verifySteps(['close']);
  });

  test('class and attributes go on the toggletip, @className on the wrapper, as Carbon React does', async function (assert) {
    await render(
      <template>
        <AILabel @className="my-label" class="my-toggletip" data-test-label />
      </template>,
    );

    assert.dom('.cds--ai-label').hasClass('my-label');
    assert
      .dom('.cds--toggletip')
      .hasClass('my-toggletip')
      .hasAttribute('data-test-label');
  });

  test('with @revertActive, attributes go on the revert button', async function (assert) {
    await render(
      <template><AILabel @revertActive={{true}} data-test-label /></template>,
    );

    assert.strictEqual(
      findButton('Revert to AI input'),
      document.querySelector('[data-test-label]'),
    );
  });
});
