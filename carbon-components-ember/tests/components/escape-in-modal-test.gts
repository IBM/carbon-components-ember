import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  fillIn,
  focus,
  render,
  triggerKeyEvent,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import ChainOfThought from '#src/components/ai-chat/chain-of-thought.gts';
import ChatHistoryPanelItemInput from '#src/components/ai-chat/chat-history-panel-item-input.gts';
import ReasoningSteps from '#src/components/ai-chat/reasoning-steps.gts';
import Card from '#src/components/card.gts';
import ComboBox from '#src/components/combo-box.gts';
import DefinitionTooltip from '#src/components/definition-tooltip.gts';
import Dropdown from '#src/components/dropdown.gts';
import FilterableMultiSelect from '#src/components/filterable-multi-select.gts';
import Menu from '#src/components/menu.gts';
import Modal from '#src/components/modal.gts';
import MultiSelect from '#src/components/multi-select.gts';
import ActionableNotification from '#src/components/notification/actionable-notification.gts';
import Popover from '#src/components/popover.gts';
import Search from '#src/components/search.gts';
import Toggletip from '#src/components/toggletip.gts';
import Tooltip from '#src/components/tooltip.gts';
import { pressEscape, waitForAnimationFrame } from '../helpers';

const items = ['Apple', 'Banana', 'Cherry'];

// A part that uses an Escape prevents it, so the Modal gets no `cancel`.
module('Integration | Escape in a Modal', function (hooks) {
  setupRenderingTest(hooks);

  test('Tooltip', async function (assert) {
    let requests = 0;
    const requestClose = () => void requests++;

    await render(
      <template>
        <Modal
          @open={{true}}
          @modalHeading="Add"
          @passiveModal={{true}}
          @onRequestClose={{requestClose}}
        >
          <div id="part">
            <Tooltip @label="Close">
              <button type="button" id="trigger">Trigger</button>
            </Tooltip>
          </div>
        </Modal>
      </template>,
    );

    await focus('#trigger');
    assert.dom('#part .cds--tooltip').hasClass('cds--popover--open');
    assert.strictEqual(await pressEscape('#trigger'), 0);
    assert.dom('#part .cds--tooltip').doesNotHaveClass('cds--popover--open');
    assert.strictEqual(requests, 0);

    // With nothing left to close, Escape asks the Modal to close.
    assert.strictEqual(await pressEscape('#trigger'), 1);
    assert.strictEqual(requests, 1);
  });

  test('Toggletip', async function (assert) {
    let requests = 0;
    const requestClose = () => void requests++;

    await render(
      <template>
        <Modal
          @open={{true}}
          @modalHeading="Add"
          @passiveModal={{true}}
          @onRequestClose={{requestClose}}
        >
          <div id="part">
            <Toggletip @defaultOpen={{true}} as |t|>
              <t.Button>i</t.Button>
              <t.Content><p>Some more information</p></t.Content>
            </Toggletip>
          </div>
        </Modal>
      </template>,
    );

    assert.strictEqual(await pressEscape('#part .cds--popover-content'), 0);
    assert
      .dom('#part .cds--popover-container')
      .doesNotHaveClass('cds--popover--open');
    assert.strictEqual(requests, 0);

    // With nothing left to close, Escape asks the Modal to close.
    assert.strictEqual(await pressEscape('#part .cds--toggletip-button'), 1);
    assert.strictEqual(requests, 1);
  });

  test('DefinitionTooltip', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Add" @passiveModal={{true}}>
          <DefinitionTooltip @definition="Locator">URL</DefinitionTooltip>
        </Modal>
      </template>,
    );

    await triggerKeyEvent('.cds--definition-term', 'keydown', 'Enter');
    assert.dom('.cds--definition-term').hasAria('expanded', 'true');
    assert.strictEqual(await pressEscape('.cds--definition-term'), 0);
    assert.dom('.cds--definition-term').hasAria('expanded', 'false');
  });

  test('Popover', async function (assert) {
    const open = tracked(true);
    const close = () => (open.value = false);

    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Add" @passiveModal={{true}}>
          <Popover
            @open={{open.value}}
            @onRequestClose={{close}}
            as |PopoverContent trigger|
          >
            <button type="button" {{trigger}}>Trigger</button>
            <PopoverContent>
              <button type="button" id="inner">Inner</button>
            </PopoverContent>
          </Popover>
        </Modal>
      </template>,
    );

    assert.strictEqual(await pressEscape('#inner'), 0);
    assert.false(open.value);
  });

  test('Search', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Add" @passiveModal={{true}}>
          <Search @labelText="Search" @defaultValue="abc" />
        </Modal>
      </template>,
    );

    assert.strictEqual(await pressEscape('input.cds--search-input'), 0);
    assert.dom('input.cds--search-input').hasValue('');
  });

  test('ActionableNotification', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Add" @passiveModal={{true}}>
          <ActionableNotification @title="Expiring" />
        </Modal>
      </template>,
    );

    assert.strictEqual(await pressEscape('.cds--actionable-notification'), 0);
    assert.dom('.cds--actionable-notification').doesNotExist();
  });

  test('Dropdown, ComboBox and MultiSelect on a closed field', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Add" @passiveModal={{true}}>
          <div id="dropdown">
            <Dropdown @titleText="Fruit" @label="Choose" @items={{items}} />
          </div>
          <div id="combo-box">
            <ComboBox @titleText="Fruit" @items={{items}} />
          </div>
          <div id="multi-select">
            <MultiSelect
              @label="Choose"
              @items={{items}}
              @initialSelectedItems={{items}}
            />
          </div>
        </Modal>
      </template>,
    );

    assert.strictEqual(
      await pressEscape('#dropdown .cds--list-box__field'),
      0,
      'Dropdown',
    );
    assert.strictEqual(
      await pressEscape('#combo-box [role="combobox"]'),
      0,
      'ComboBox',
    );
    assert.strictEqual(
      await pressEscape('#multi-select button.cds--list-box__field'),
      0,
      'MultiSelect',
    );
    assert
      .dom('#multi-select .cds--tag')
      .doesNotExist('it clears the closed field');
  });

  test('FilterableMultiSelect', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Add" @passiveModal={{true}}>
          <FilterableMultiSelect @items={{items}} />
        </Modal>
      </template>,
    );

    await fillIn('input[role="combobox"]', 'ap');
    assert.strictEqual(await pressEscape('input[role="combobox"]'), 0);
    assert
      .dom('input[role="combobox"]')
      .hasValue('')
      .hasAttribute('aria-expanded', 'false');
  });

  test('Menu', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Add" @passiveModal={{true}}>
          <Menu @label="Edit" @open={{true}} as |MenuItem|>
            <MenuItem @label="Cut" />
          </Menu>
        </Modal>
      </template>,
    );

    await waitForAnimationFrame();
    assert.strictEqual(await pressEscape('[role="menu"]'), 0);
  });

  test("Card's decorator", async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Add" @passiveModal={{true}}>
          <Card as |card|>
            <card.Header>
              <:default><card.Title>Title</card.Title></:default>
              <:decorator as |AILabel|><AILabel /></:decorator>
            </card.Header>
          </Card>
        </Modal>
      </template>,
    );

    assert.strictEqual(await pressEscape('.cds--card__decorator button'), 0);
  });

  test('ChatHistoryPanelItemInput', async function (assert) {
    let cancels = 0;
    const cancel = () => void cancels++;

    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Add" @passiveModal={{true}}>
          <ChatHistoryPanelItemInput
            @value="Trip planning"
            @onCancel={{cancel}}
          />
        </Modal>
      </template>,
    );

    assert.strictEqual(
      await pressEscape('.cds-aichat-history-panel-item-input input'),
      0,
    );
    assert.strictEqual(cancels, 1, 'it cancels the rename');
  });

  test('ChainOfThought and ReasoningSteps', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @modalHeading="Add" @passiveModal={{true}}>
          <ChainOfThought as |Step|>
            <Step @title="Step">Body</Step>
          </ChainOfThought>
          <ReasoningSteps @open={{true}} as |Step|>
            <Step @title="Step">Body</Step>
          </ReasoningSteps>
        </Modal>
      </template>,
    );

    const steps = [
      '.cds-aichat-chain-of-thought-step__header',
      '.cds-aichat-reasoning-step__trigger',
    ];

    for (const step of steps) {
      await click(step);
      assert.dom(step).hasAttribute('aria-expanded', 'true');
      assert.strictEqual(await pressEscape(step), 0, step);
      assert.dom(step).hasAttribute('aria-expanded', 'false');
    }
  });
});
