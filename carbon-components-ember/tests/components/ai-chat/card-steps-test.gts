import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import CardSteps from '#src/components/ai-chat/card-steps.gts';

import type { CardStep } from '#src/components/ai-chat/card-steps.gts';

module('Integration | Component | ai-chat/CardSteps', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders a title/description per step', async function (assert) {
    const steps: CardStep[] = [
      { title: 'Step 1', description: 'First step' },
      { title: 'Step 2' },
    ];

    await render(<template><CardSteps @steps={{steps}} /></template>);

    assert.dom('.cds-aichat-card-step').exists({ count: 2 });
    assert
      .dom('.cds-aichat-card-step:first-child .cds-aichat-card-step-title')
      .hasText('Step 1');
    assert
      .dom(
        '.cds-aichat-card-step:first-child .cds-aichat-card-step-description',
      )
      .hasText('First step');
    assert
      .dom('.cds-aichat-card-step:last-child .cds-aichat-card-step-description')
      .doesNotExist();
  });

  test('it renders a plain label for a step with no kind', async function (assert) {
    const steps: CardStep[] = [{ title: 'Step', label: 'Queued' }];

    await render(<template><CardSteps @steps={{steps}} /></template>);

    assert.dom('.cds-aichat-card-step-indicator').doesNotExist();
    assert.dom('.cds-aichat-card-step').hasText('Queued Step');
  });

  test('it renders an IconIndicator for a kind other than in-progress', async function (assert) {
    const steps: CardStep[] = [
      { title: 'Step', kind: 'succeeded', label: 'Done' },
    ];

    await render(<template><CardSteps @steps={{steps}} /></template>);

    assert.dom('.cds-aichat-card-step-indicator svg').exists();
    assert.dom('.cds-aichat-card-step-indicator').hasText('Done');
    assert
      .dom('.cds-aichat-card-step-indicator .cds--icon-indicator')
      .hasText('', "the label is beside the icon, in the step's own type");
  });

  test('it renders a loading spinner for the in-progress kind', async function (assert) {
    const steps: CardStep[] = [
      { title: 'Step', kind: 'in-progress', label: 'Working' },
    ];

    await render(<template><CardSteps @steps={{steps}} /></template>);

    assert.dom('.cds-aichat-card-step-indicator .cds--loading').exists();
    assert.dom('.cds-aichat-card-step-indicator').hasText('Loading Working');
  });
});
