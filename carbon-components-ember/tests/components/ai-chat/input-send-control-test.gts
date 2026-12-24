import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, find, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import InputSendControl from '#src/components/ai-chat/input-send-control.gts';
import PromptLineShell from '#src/components/ai-chat/prompt-line-shell.gts';
import { findButton } from '../../helpers';

/** What PromptLineAutocomplete sends as the user moves through its list. */
async function navigate(navigated: boolean) {
  find('[data-test-list]')?.dispatchEvent(
    new CustomEvent('cds-aichat-autocomplete-navigated', {
      detail: { navigated },
      bubbles: true,
    }),
  );
  await settled();
}

module('Integration | Component | ai-chat/InputSendControl', (hooks) => {
  setupRenderingTest(hooks);

  test('it sends once there is something to send', async function (assert) {
    const hasValidInput = tracked(false);
    const send = () => assert.step('send');

    await render(
      <template>
        <InputSendControl
          @hasValidInput={{hasValidInput.value}}
          @onSend={{send}}
          @testId="send"
        />
      </template>,
    );

    assert.dom(findButton('Send')).isDisabled();
    assert.dom(findButton('Send')).hasAttribute('data-testid', 'send');
    assert.dom('.cds--popover-container').hasClass('cds--popover--top-end');

    const icon = find('button svg')?.innerHTML;

    hasValidInput.value = true;
    await settled();
    assert.notStrictEqual(
      find('button svg')?.innerHTML,
      icon,
      'the icon is filled',
    );

    await click(findButton('Send'));
    assert.verifySteps(['send']);
  });

  test('@disabled and @disableSend disable the send button', async function (assert) {
    const disabled = tracked(true);
    const disableSend = tracked(false);

    await render(
      <template>
        <InputSendControl
          @hasValidInput={{true}}
          @disabled={{disabled.value}}
          @disableSend={{disableSend.value}}
          @buttonLabel="Ask"
        />
      </template>,
    );

    assert.dom(findButton('Ask')).isDisabled();

    disabled.value = false;
    await settled();
    assert.dom(findButton('Ask')).isEnabled();

    disableSend.value = true;
    await settled();
    assert.dom(findButton('Ask')).isDisabled();
  });

  test('@isStopStreamingButtonVisible swaps in the stop button', async function (assert) {
    const isDisabled = tracked(false);
    const stop = () => assert.step('stop');

    await render(
      <template>
        <InputSendControl
          @isStopStreamingButtonVisible={{true}}
          @isStopStreamingButtonDisabled={{isDisabled.value}}
          @onStopStreaming={{stop}}
        />
      </template>,
    );

    assert.dom('button').exists({ count: 1 });

    await click(findButton('Stop response'));
    assert.verifySteps(['stop']);

    isDisabled.value = true;
    await settled();
    assert.dom(findButton('Stop response')).isDisabled();
  });

  test('it does not send while the user moves through the suggestions', async function (assert) {
    const send = () => assert.step('send');

    await render(
      <template>
        <PromptLineShell>
          <:autocompleteContent><div
              data-test-list
            ></div></:autocompleteContent>
          <:sendControl>
            <InputSendControl @hasValidInput={{true}} @onSend={{send}} />
          </:sendControl>
        </PromptLineShell>
      </template>,
    );

    const press = () => {
      const event = new PointerEvent('pointerdown', {
        bubbles: true,
        cancelable: true,
      });

      findButton('Send').dispatchEvent(event);

      return event;
    };

    await navigate(true);
    assert.dom(findButton('Send')).isDisabled();
    assert.true(press().defaultPrevented, 'the editor keeps the focus');

    // The press closes the list, so the button is enabled for its click.
    await navigate(false);
    await click(findButton('Send'), { detail: 1 });
    assert.verifySteps([], 'the click of a press on the list is dropped');

    assert.false(press().defaultPrevented);
    await click(findButton('Send'), { detail: 1 });
    assert.verifySteps(['send'], 'the next one sends');

    await navigate(true);
    press();
    await navigate(false);
    await click(findButton('Send'), { detail: 0 });
    assert.verifySteps(['send'], "so does the keyboard's");
  });

  test('right to left, the tooltip lines up with the other side', async function (assert) {
    await render(
      <template>
        <div dir="rtl"><InputSendControl /></div>
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--top-start');
  });
});
