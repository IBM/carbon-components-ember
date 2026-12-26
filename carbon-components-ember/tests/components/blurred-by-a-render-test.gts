import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  blur,
  click,
  fillIn,
  find,
  focus,
  render,
  settled,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import ComboBox from '#src/components/combo-box.gts';
import DatePicker from '#src/components/date-picker.gts';
import DefinitionTooltip from '#src/components/definition-tooltip.gts';
import Dropdown from '#src/components/dropdown.gts';
import FilterableMultiSelect from '#src/components/filterable-multi-select.gts';
import Menu from '#src/components/menu.gts';
import MenuButton from '#src/components/menu-button.gts';
import MultiSelect from '#src/components/multi-select.gts';
import NumberInput from '#src/components/number-input.gts';
import OverflowMenu from '#src/components/overflow-menu.gts';
import Popover from '#src/components/popover.gts';
import PreviewDatePicker from '#src/components/preview-date-picker.gts';
import Slider from '#src/components/slider.gts';
import Toggletip from '#src/components/toggletip.gts';
import Tooltip from '#src/components/tooltip.gts';
import ChatHistoryPanelItemInput from '#src/components/ai-chat/chat-history-panel-item-input.gts';
import TableToolbarSearch from '#src/components/table/table-toolbar-search.gts';
import HeaderMenu from '#src/components/ui-shell/header-menu.gts';
import HeaderPanel from '#src/components/ui-shell/header-panel.gts';
import SideNav from '#src/components/ui-shell/side-nav.gts';
import SideNavSwitcher from '#src/components/ui-shell/side-nav-switcher.gts';
import { waitForAnimationFrame } from '../helpers/index.ts';

import type { TOC } from '@ember/component/template-only';

const items = ['Apple', 'Apricot', 'Banana'];
const range = ['01/10/2024', '01/20/2024'];

// A Menu renders outside the test's element.
const focusMenuItem = () =>
  focus(document.querySelector('[role="menuitem"]') as HTMLElement);

interface CaseSignature {
  Args: { report: (name: string) => () => void };
}

interface Case {
  name: string;
  Case: TOC<CaseSignature>;
  use: () => Promise<void>;
}

const cases: Case[] = [
  {
    name: 'ComboBox',
    Case: <template>
      <ComboBox
        @titleText="Fruit"
        @items={{items}}
        @onChange={{@report "change"}}
      />
    </template>,
    use: async () => {
      await focus('input');
      await fillIn('input', 'a');
    },
  },
  {
    name: 'ComboBox, cleared and closed',
    Case: <template>
      <ComboBox
        @titleText="Fruit"
        @items={{items}}
        @initialSelectedItem="Apple"
        @onChange={{@report "change"}}
      />
    </template>,
    use: async () => {
      await focus('input');
      await fillIn('input', '');
      await click('.cds--list-box__menu-icon');
    },
  },
  {
    name: 'MultiSelect',
    Case: <template>
      <MultiSelect
        @label="Fruit"
        @items={{items}}
        @onMenuChange={{@report "menu change"}}
      />
    </template>,
    use: async () => {
      await focus('button');
      await click('button');
    },
  },
  {
    name: 'FilterableMultiSelect',
    Case: <template>
      <FilterableMultiSelect
        @titleText="Fruit"
        @items={{items}}
        @onMenuChange={{@report "menu change"}}
        @onInputValueChange={{@report "input value change"}}
      />
    </template>,
    use: async () => {
      await focus('input');
      await fillIn('input', 'a');
    },
  },
  {
    name: 'Dropdown',
    Case: <template>
      <Dropdown
        @titleText="Fruit"
        @label="Pick"
        @items={{items}}
        @onChange={{@report "change"}}
      />
    </template>,
    use: async () => {
      await focus('button');
      await click('button');
    },
  },
  {
    name: 'NumberInput, as text',
    Case: <template>
      <NumberInput
        @id="number"
        @label="Amount"
        @type="text"
        @defaultValue={{1}}
        @onChange={{@report "change"}}
      />
    </template>,
    use: async () => {
      await focus('input');
      await fillIn('input', '1234');
    },
  },
  {
    name: 'Slider',
    Case: <template>
      <Slider
        @labelText="Amount"
        @min={{0}}
        @max={{100}}
        @value={{10}}
        @onChange={{@report "change"}}
        @onRelease={{@report "release"}}
      />
    </template>,
    use: async () => {
      await focus('input');
      (find('input') as HTMLInputElement).value = '500';
    },
  },
  {
    name: 'TableToolbarSearch',
    Case: <template>
      <TableToolbarSearch @onExpand={{@report "expand"}} />
    </template>,
    use: () => focus('input'),
  },
  {
    name: 'Menu',
    Case: <template>
      <Menu
        @label="Menu"
        @open={{true}}
        @onClose={{@report "close"}}
        as |MenuItem|
      >
        <MenuItem @label="Cut" />
      </Menu>
    </template>,
    use: focusMenuItem,
  },
  {
    name: 'MenuButton',
    Case: <template>
      <MenuButton @label="Actions" as |MenuItem|>
        <MenuItem @label="Cut" />
      </MenuButton>
    </template>,
    use: async () => {
      await click('button');
      await focusMenuItem();
    },
  },
  {
    name: 'OverflowMenu',
    Case: <template>
      <OverflowMenu
        @iconDescription="Actions"
        @onClose={{@report "close"}}
        as |OverflowMenuItem|
      >
        <OverflowMenuItem @itemText="Cut" />
      </OverflowMenu>
    </template>,
    use: async () => {
      await click('button');
      await focusMenuItem();
    },
  },
  {
    name: 'Popover',
    Case: <template>
      <Popover
        @open={{true}}
        @onRequestClose={{@report "request close"}}
        as |PopoverContent trigger|
      >
        <button type="button" {{trigger}}>Trigger</button>
        <PopoverContent><input aria-label="In it" /></PopoverContent>
      </Popover>
    </template>,
    use: () => focus('input'),
  },
  {
    name: 'Toggletip',
    Case: <template>
      <Toggletip as |t|>
        <t.Button>i</t.Button>
        <t.Content>Text</t.Content>
      </Toggletip>
    </template>,
    use: async () => {
      await focus('button');
      await click('button');
    },
  },
  {
    name: 'Tooltip',
    Case: <template>
      <Tooltip @label="Tip" as |trigger|>
        <button type="button" {{trigger}}>Trigger</button>
      </Tooltip>
    </template>,
    use: () => focus('button'),
  },
  {
    name: 'DefinitionTooltip',
    Case: <template>
      <DefinitionTooltip @definition="What it means">Term</DefinitionTooltip>
    </template>,
    use: () => focus('button'),
  },
  {
    name: 'DatePicker',
    Case: <template>
      <DatePicker
        @datePickerType="range"
        @onChange={{@report "change"}}
        @onClose={{@report "close"}}
        as |Input|
      >
        <Input @labelText="Start" />
        <Input @labelText="End" />
      </DatePicker>
    </template>,
    use: async () => {
      await focus('input');
      await click('input');
    },
  },
  {
    name: 'DatePicker with a range',
    Case: <template>
      <DatePicker
        @datePickerType="range"
        @value={{range}}
        @onChange={{@report "change"}}
        as |Input|
      >
        <Input @labelText="Start" />
        <Input @labelText="End" />
      </DatePicker>
    </template>,
    use: () => focus('input'),
  },
  {
    name: 'DatePicker with a typed date',
    Case: <template>
      <DatePicker
        @datePickerType="range"
        @onChange={{@report "change"}}
        as |Input|
      >
        <Input @labelText="Start" />
        <Input @labelText="End" />
      </DatePicker>
    </template>,
    use: async () => {
      await focus('input');
      await fillIn('input', '01/15/2024');
    },
  },
  {
    name: 'PreviewDatePicker',
    Case: <template>
      <PreviewDatePicker
        @datePickerType="single"
        @onChange={{@report "change"}}
        @onClose={{@report "close"}}
        as |Input|
      >
        <Input @labelText="Date" />
      </PreviewDatePicker>
    </template>,
    use: async () => {
      await focus('input');
      await click('input');
    },
  },
  {
    name: 'PreviewDatePicker without a calendar',
    Case: <template>
      <PreviewDatePicker
        @datePickerType="simple"
        @onChange={{@report "change"}}
        as |Input|
      >
        <Input @labelText="Date" />
      </PreviewDatePicker>
    </template>,
    use: () => focus('input'),
  },
  {
    name: 'ChatHistoryPanelItemInput',
    Case: <template>
      <ChatHistoryPanelItemInput
        @value="My chat"
        @onCancel={{@report "cancel"}}
        @onSave={{@report "save"}}
      />
    </template>,
    use: async () => {
      await focus('input');
      await fillIn('input', 'Other');
    },
  },
  {
    name: 'HeaderMenu',
    Case: <template>
      <HeaderMenu @menuLinkName="Menu" as |HeaderMenuItem|>
        <HeaderMenuItem href="#">Item</HeaderMenuItem>
      </HeaderMenu>
    </template>,
    use: async () => {
      await click('a');
      await focus('a');
    },
  },
  {
    name: 'HeaderPanel',
    Case: <template>
      <HeaderPanel
        @expanded={{true}}
        @onHeaderPanelFocus={{@report "header panel focus"}}
      >
        <button type="button">In it</button>
      </HeaderPanel>
    </template>,
    use: () => focus('button'),
  },
  {
    name: 'SideNav',
    Case: <template>
      <SideNav
        aria-label="Side"
        @defaultExpanded={{true}}
        @isPersistent={{false}}
        @onToggle={{@report "toggle"}}
        @onSideNavBlur={{@report "side nav blur"}}
      >
        <button type="button">In it</button>
      </SideNav>
    </template>,
    use: () => focus('button'),
  },
  {
    name: 'SideNavSwitcher',
    Case: <template>
      <SideNavSwitcher
        @labelText="Account"
        @options={{items}}
        @onChange={{@report "change"}}
      />
    </template>,
    use: () => focus('select'),
  },
];

const focusOnRender = modifier((element: HTMLElement) => element.focus());

module('Integration | blurred by a render', function (hooks) {
  setupRenderingTest(hooks);

  for (const { name, Case, use } of cases) {
    // Chrome blurs a focused element that a render removes, before Ember
    // tears its component down. React runs no handlers for what it unmounts.
    test(`${name}, removed, reports nothing`, async function (assert) {
      const isRendered = tracked(true);
      const calls: string[] = [];
      const report = (event: string) => () => void calls.push(event);

      await render(
        <template>
          {{#if isRendered.value}}
            <Case @report={{report}} />
          {{/if}}
        </template>,
      );
      await use();
      // Menu and ChatHistoryPanelItemInput take focus in the next frame.
      await waitForAnimationFrame();
      assert.notStrictEqual(document.activeElement, document.body);
      calls.length = 0;

      isRendered.value = false;
      await settled();

      assert.strictEqual(document.activeElement, document.body);
      assert.deepEqual(calls, []);
    });

    // As a Modal does as it opens.
    test(`${name}, as something rendered takes focus`, async function (assert) {
      const isRendered = tracked(false);
      const calls = tracked(0);
      // As an app does that renders what it's told.
      const report = () => () => void calls.value++;

      await render(
        <template>
          <p>{{calls.value}}</p>
          <Case @report={{report}} />
          {{#if isRendered.value}}
            <textarea aria-label="Other" {{focusOnRender}}></textarea>
          {{/if}}
        </template>,
      );
      await use();
      await waitForAnimationFrame();

      isRendered.value = true;
      await settled();

      assert.dom('textarea').isFocused();
    });
  }

  // The browser clears it once the event is over.
  test("callbacks can read the event's currentTarget", async function (assert) {
    const targets: Record<string, Element | null> = {};

    const record = (name: string) => (event: Event) => {
      targets[name] = event.currentTarget as Element | null;
    };

    let last: Event | undefined;

    const keep = (event: Event) => (last = event);

    await render(
      <template>
        <NumberInput
          @id="number"
          @label="Amount"
          @onBlur={{record "number"}}
          @onStepperBlur={{record "stepper"}}
          {{on "blur" keep}}
        />
        <TableToolbarSearch @persistent={{true}} @onBlur={{record "search"}} />
        <SideNavSwitcher
          @labelText="Account"
          @options={{items}}
          @onChange={{record "switcher"}}
        />
      </template>,
    );

    for (const [name, selector] of [
      ['number', '#number'],
      ['stepper', '.up-icon'],
      ['search', '.cds--search-input'],
      ['switcher', 'select'],
    ] as const) {
      await focus(selector);
      await blur(selector);
      assert.true(targets[name]?.contains(find(selector)), name);
    }

    assert.strictEqual(last?.currentTarget, null, 'only during the callback');
  });
});
