import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  fillIn,
  find,
  findAll,
  triggerKeyEvent,
  blur,
  settled,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import ChatHistoryPanelItemInput from '#src/components/ai-chat/chat-history-panel-item-input.gts';
import { nonce } from '../../helpers';

module(
  'Integration | Component | ai-chat/ChatHistoryPanelItemInput',
  (hooks) => {
    setupRenderingTest(hooks);

    test('seeds the input from @value, and the save button starts disabled', async function (assert) {
      await render(
        <template><ChatHistoryPanelItemInput @value="My chat" /></template>,
      );

      assert
        .dom('.cds-aichat-history-panel-item-input input')
        .hasValue('My chat');
      assert.dom('.cds-aichat-history-panel-item-input__save').isDisabled();
    });

    test('the buttons stay side by side in a narrow panel', async function (assert) {
      await render(
        <template>
          <style nonce={{nonce}}>
            .test-panel {
              inline-size: 200px;
            }
          </style>
          <div class="test-panel">
            <ChatHistoryPanelItemInput @value="My chat" />
          </div>
        </template>,
      );

      const [cancel, save] = findAll('button').map((button) =>
        button.getBoundingClientRect(),
      );

      assert.strictEqual(save!.top, cancel!.top);
      assert.strictEqual(save!.left, cancel!.right);
    });

    test('only the field is outlined when the name is invalid', async function (assert) {
      await render(
        <template>
          <ChatHistoryPanelItemInput
            @value="My chat"
            @invalid={{true}}
            @invalidMessage="Too long"
          />
        </template>,
      );
      await blur('input');

      assert.dom('input').hasStyle({ outlineStyle: 'none' });
      assert
        .dom('.cds-aichat-history-panel-item-input__field')
        .hasStyle({ outlineStyle: 'solid', outlineColor: 'rgb(218, 30, 40)' })
        .includesText('Too long');
    });

    test('@tooltipAlignment places the tooltips of both buttons', async function (assert) {
      const align = tracked<'bottom' | undefined>(undefined);

      await render(
        <template>
          <ChatHistoryPanelItemInput
            @value="My chat"
            @tooltipAlignment={{align.value}}
          />
        </template>,
      );
      assert.dom('.cds--popover--top').exists({ count: 2 });

      align.value = 'bottom';
      await settled();
      assert.dom('.cds--popover--bottom').exists({ count: 2 });
      assert.dom('.cds--popover--top').doesNotExist();
    });

    test('typing calls @onChange and enables save once the value differs from the seed', async function (assert) {
      const calls: string[] = [];
      const onChange = (value: string) => calls.push(value);

      await render(
        <template>
          <ChatHistoryPanelItemInput @value="My chat" @onChange={{onChange}} />
        </template>,
      );

      await fillIn('.cds-aichat-history-panel-item-input input', 'New name');
      assert.deepEqual(calls, ['New name']);
      assert.dom('.cds-aichat-history-panel-item-input__save').isNotDisabled();

      await fillIn('.cds-aichat-history-panel-item-input input', 'My chat');
      assert.dom('.cds-aichat-history-panel-item-input__save').isDisabled();
    });

    test('clicking save calls @onSave with the new value', async function (assert) {
      const calls: string[] = [];
      const onSave = (value: string) => calls.push(value);

      await render(
        <template>
          <ChatHistoryPanelItemInput @value="My chat" @onSave={{onSave}} />
        </template>,
      );

      await fillIn('.cds-aichat-history-panel-item-input input', 'New name');
      await click('.cds-aichat-history-panel-item-input__save');
      assert.deepEqual(calls, ['New name']);
    });

    test('clicking cancel calls @onCancel', async function (assert) {
      let calls = 0;
      const onCancel = () => calls++;

      await render(
        <template>
          <ChatHistoryPanelItemInput @value="My chat" @onCancel={{onCancel}} />
        </template>,
      );

      await click('.cds-aichat-history-panel-item-input__cancel');
      assert.strictEqual(calls, 1);
    });

    test('Escape cancels, Enter saves when the value has changed and is valid', async function (assert) {
      const cancelCalls: number[] = [];
      const saveCalls: string[] = [];
      const onCancel = () => cancelCalls.push(1);
      const onSave = (value: string) => saveCalls.push(value);

      await render(
        <template>
          <ChatHistoryPanelItemInput
            @value="My chat"
            @onCancel={{onCancel}}
            @onSave={{onSave}}
          />
        </template>,
      );

      await triggerKeyEvent(
        '.cds-aichat-history-panel-item-input input',
        'keydown',
        'Escape',
      );
      assert.strictEqual(cancelCalls.length, 1);

      await fillIn('.cds-aichat-history-panel-item-input input', 'New name');
      await triggerKeyEvent(
        '.cds-aichat-history-panel-item-input input',
        'keydown',
        'Enter',
      );
      assert.deepEqual(saveCalls, ['New name']);
    });

    test('Enter cancels instead of saving when the value has not changed', async function (assert) {
      const cancelCalls: number[] = [];
      const saveCalls: string[] = [];
      const onCancel = () => cancelCalls.push(1);
      const onSave = (value: string) => saveCalls.push(value);

      await render(
        <template>
          <ChatHistoryPanelItemInput
            @value="My chat"
            @onCancel={{onCancel}}
            @onSave={{onSave}}
          />
        </template>,
      );

      await triggerKeyEvent(
        '.cds-aichat-history-panel-item-input input',
        'keydown',
        'Enter',
      );
      assert.strictEqual(cancelCalls.length, 1);
      assert.strictEqual(saveCalls.length, 0);
    });

    test('blurring out (without a button click) saves when the value changed', async function (assert) {
      const saveCalls: string[] = [];
      const onSave = (value: string) => saveCalls.push(value);

      await render(
        <template>
          <ChatHistoryPanelItemInput @value="My chat" @onSave={{onSave}} />
        </template>,
      );

      await fillIn('.cds-aichat-history-panel-item-input input', 'New name');
      await blur('.cds-aichat-history-panel-item-input input');
      assert.deepEqual(saveCalls, ['New name']);
    });

    test('the keys of an IME composition neither save nor cancel', async function (assert) {
      const save = () => assert.step('save');
      const cancel = () => assert.step('cancel');

      await render(
        <template>
          <ChatHistoryPanelItemInput
            @value="One"
            @onSave={{save}}
            @onCancel={{cancel}}
          />
        </template>,
      );
      await fillIn('input', 'にほん');
      const escaped: Event[] = [];
      const collect = (event: Event) => escaped.push(event);

      document.addEventListener('keydown', collect);

      try {
        // Firefox marks the keydown as composing; Safari's only has keyCode 229.
        const inits: KeyboardEventInit[] = [
          { isComposing: true },
          { keyCode: 229 },
        ];

        for (const init of inits) {
          find('input')!.dispatchEvent(
            new KeyboardEvent('keydown', {
              key: 'Enter',
              bubbles: true,
              ...init,
            }),
          );
          await settled();

          const escape = new KeyboardEvent('keydown', {
            key: 'Escape',
            bubbles: true,
            cancelable: true,
            ...init,
          });

          find('input')!.dispatchEvent(escape);
          assert.true(escape.defaultPrevented, 'a dialog gets no cancel');
          assert.false(escaped.includes(escape), 'nor what is around it');
        }
      } finally {
        document.removeEventListener('keydown', collect);
      }

      assert.verifySteps([]);
    });

    test('@invalid disables save and shows @invalidMessage', async function (assert) {
      await render(
        <template>
          <ChatHistoryPanelItemInput
            @value="My chat"
            @invalid={{true}}
            @invalidMessage="Name already used"
          />
        </template>,
      );

      assert.dom('.cds-aichat-history-panel-item-input__save').isDisabled();
      assert
        .dom('.cds-aichat-history-panel-item-input__invalid-message')
        .hasText('Name already used');
    });
  },
);
