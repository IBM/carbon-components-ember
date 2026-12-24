import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render } from '@ember/test-helpers';
import StopStreamingButton from '#src/components/ai-chat/stop-streaming-button.gts';

module('Integration | Component | ai-chat/StopStreamingButton', (hooks) => {
  setupRenderingTest(hooks);

  test('its tooltip names it, and it takes clicks and attributes', async function (assert) {
    const stop = () => assert.step('stop');

    await render(
      <template>
        <StopStreamingButton
          data-test-stop
          @label="Stop response"
          @tooltipAlignment="top-end"
          {{on "click" stop}}
        />
      </template>,
    );

    assert.dom('.cds--tooltip-content').hasText('Stop response');
    assert.dom('.cds--popover-container').hasClass('cds--popover--top-end');
    assert.dom('button').hasAttribute('data-test-stop');
    assert.dom('.cds-aichat-stop-streaming-button__icon svg').exists();

    await click('button');
    assert.verifySteps(['stop']);
  });

  test('@disabled disables it', async function (assert) {
    await render(
      <template>
        <StopStreamingButton @label="Stop response" @disabled={{true}} />
      </template>,
    );

    assert.dom('button').isDisabled();
    assert
      .dom('.cds-aichat-stop-streaming-button__icon')
      .hasClass('cds-aichat-stop-streaming-button__icon--disabled');
  });
});
