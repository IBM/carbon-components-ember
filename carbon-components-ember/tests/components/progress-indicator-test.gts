import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, find, settled } from '@ember/test-helpers';
import { trackedObject } from '@ember/reactive/collections';
import ProgressIndicator from '#src/components/progress-indicator.gts';
import { tracked } from '@glimmer/tracking';

import type { RenderingTestContext } from '@ember/test-helpers';

module('Integration | Component | ProgressIndicator', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a list of steps', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <ProgressIndicator @currentIndex={{1}} as |Step|>
          <Step @label="First step" />
          <Step @label="Second step" />
          <Step @label="Third step" />
        </ProgressIndicator>
      </template>,
    );

    assert.dom('ul.cds--progress').exists();
    assert.dom('li.cds--progress-step').exists({ count: 3 });
  });

  test('should mark steps before currentIndex as complete', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <ProgressIndicator @currentIndex={{1}} as |Step|>
          <Step @label="First step" />
          <Step @label="Second step" />
          <Step @label="Third step" />
        </ProgressIndicator>
      </template>,
    );

    const steps = this.element.querySelectorAll('li.cds--progress-step');

    assert.dom(steps[0]).hasClass('cds--progress-step--complete');
    assert.dom(steps[1]).hasClass('cds--progress-step--current');
    assert.dom(steps[2]).hasClass('cds--progress-step--incomplete');
  });

  test('should render a vertical progress indicator', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <ProgressIndicator @vertical={{true}} as |Step|>
          <Step @label="First step" />
        </ProgressIndicator>
      </template>,
    );

    assert.dom('ul.cds--progress').hasClass('cds--progress--vertical');
  });

  test('should space steps equally', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <ProgressIndicator @spaceEqually={{true}} as |Step|>
          <Step @label="First step" />
        </ProgressIndicator>
      </template>,
    );

    assert.dom('ul.cds--progress').hasClass('cds--progress--space-equal');
  });

  test('should render invalid and disabled steps', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <ProgressIndicator @currentIndex={{1}} as |Step|>
          <Step @label="First step" @invalid={{true}} />
          <Step @label="Second step" @disabled={{true}} />
        </ProgressIndicator>
      </template>,
    );

    const steps = this.element.querySelectorAll('li.cds--progress-step');

    assert
      .dom(steps[0]?.querySelector('svg'))
      .hasClass('cds--progress__warning');
    assert.dom(steps[1]).hasClass('cds--progress-step--disabled');
    assert.dom(steps[1]?.querySelector('button')).isDisabled();
  });

  test('should call onChange with the clicked step index', async function (this: RenderingTestContext, assert) {
    const currentIndex = tracked(1);
    const onChange = (index: number) => (currentIndex.value = index);

    await render(
      <template>
        <ProgressIndicator
          @currentIndex={{currentIndex.value}}
          @onChange={{onChange}}
          as |Step|
        >
          <Step @label="First step" />
          <Step @label="Second step" />
          <Step @label="Third step" />
        </ProgressIndicator>
      </template>,
    );

    const steps = this.element.querySelectorAll('li.cds--progress-step button');

    await click(steps[0]!);
    assert.strictEqual(currentIndex.value, 0);

    await click(steps[2]!);
    assert.strictEqual(currentIndex.value, 2);
  });

  test('should not call onChange when clicking the current step', async function (this: RenderingTestContext, assert) {
    let called = false;
    const onChange = () => (called = true);

    await render(
      <template>
        <ProgressIndicator @currentIndex={{1}} @onChange={{onChange}} as |Step|>
          <Step @label="First step" />
          <Step @label="Second step" />
        </ProgressIndicator>
      </template>,
    );

    const steps = this.element.querySelectorAll('li.cds--progress-step button');

    await click(steps[1]!);
    assert.false(called, 'onChange should not be called');
  });

  test('should render secondary label', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <ProgressIndicator as |Step|>
          <Step @label="First step" @secondaryLabel="Optional" />
        </ProgressIndicator>
      </template>,
    );

    assert.dom('.cds--progress-optional').hasText('Optional');
  });

  test('a step puts attributes on its <button> and @className on its <li>, as Carbon React does', async function (assert) {
    await render(
      <template>
        <ProgressIndicator as |Step|>
          <Step @label="First" @className="my-step" data-test-step />
        </ProgressIndicator>
      </template>,
    );

    assert.dom('li.cds--progress-step').hasClass('my-step');
    assert
      .dom('button.cds--progress-step-button')
      .hasAttribute('data-test-step');
  });

  const currentStep = () =>
    find(
      '.cds--progress-step--current .cds--progress-label',
    )?.textContent?.trim();

  test('a step rendered later is counted where it is on the page', async function (assert) {
    const state = trackedObject({ business: false });

    await render(
      <template>
        <ProgressIndicator @currentIndex={{1}} as |Step|>
          <Step @label="Account" />
          {{#if state.business}}
            <Step @label="Company" />
          {{/if}}
          <Step @label="Payment" />
        </ProgressIndicator>
      </template>,
    );

    state.business = true;
    await settled();

    assert.strictEqual(currentStep(), 'Company');
  });

  test('a step drawn again for a new object keeps its place', async function (assert) {
    const state = trackedObject({
      steps: [{ label: 'Account' }, { label: 'Company' }, { label: 'Payment' }],
    });

    await render(
      <template>
        <ProgressIndicator @currentIndex={{1}} as |Step|>
          {{#each state.steps key="@identity" as |step|}}
            <Step @label={{step.label}} />
          {{/each}}
        </ProgressIndicator>
      </template>,
    );

    const [account, , payment] = state.steps;

    state.steps = [account!, { label: 'Company' }, payment!];
    await settled();

    assert.strictEqual(currentStep(), 'Company');
  });

  test('after a keyed reorder, steps are counted by their new places', async function (assert) {
    const state = trackedObject({
      labels: ['Account', 'Company', 'Payment'],
      current: 0,
    });
    const changed: number[] = [];
    const onChange = (index: number) => changed.push(index);

    await render(
      <template>
        <ProgressIndicator
          @currentIndex={{state.current}}
          @onChange={{onChange}}
          as |Step|
        >
          {{#each state.labels key="@identity" as |label|}}
            <Step @label={{label}} data-step={{label}} />
          {{/each}}
        </ProgressIndicator>
      </template>,
    );

    state.labels = ['Payment', 'Account', 'Company'];
    await settled();
    assert.strictEqual(currentStep(), 'Payment');
    await click('[data-step="Company"]');
    assert.deepEqual(changed, [2]);

    state.labels = ['Company', 'Payment', 'Account'];
    state.current = 1;
    await settled();
    assert.strictEqual(currentStep(), 'Payment');
  });

  test("Enter and Space are left to the step's button, which clicks", async function (assert) {
    await render(
      <template>
        <ProgressIndicator @currentIndex={{1}} as |Step|>
          <Step @label="Account" />
          <Step @label="Company" />
        </ProgressIndicator>
      </template>,
    );

    for (const key of ['Enter', ' ']) {
      const event = new KeyboardEvent('keydown', {
        key,
        bubbles: true,
        cancelable: true,
      });

      find('.cds--progress-step-button')!.dispatchEvent(event);
      assert.false(event.defaultPrevented, `"${key}" isn't cancelled`);
    }
  });
});
