import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  fillIn,
  find,
  findAll,
  render,
  rerender,
  triggerKeyEvent,
} from '@ember/test-helpers';
import { trackedObject } from '@ember/reactive/collections';
import Accordion from '#src/components/accordion.gts';
import ChainOfThought from '#src/components/ai-chat/chain-of-thought.gts';
import ChainOfThoughtToggle from '#src/components/ai-chat/chain-of-thought-toggle.gts';
import ChatHistoryPanelMenu from '#src/components/ai-chat/chat-history-panel-menu.gts';
import ReasoningSteps from '#src/components/ai-chat/reasoning-steps.gts';
import ReasoningStepsToggle from '#src/components/ai-chat/reasoning-steps-toggle.gts';
import Transcript from '#src/components/ai-chat/transcript.gts';
import Checkbox from '#src/components/checkbox.gts';
import ComboBox from '#src/components/combo-box.gts';
import Dropdown from '#src/components/dropdown.gts';
import ExpandableTile from '#src/components/tile/expandable-tile.gts';
import FilterableMultiSelect from '#src/components/filterable-multi-select.gts';
import Menu from '#src/components/menu.gts';
import MultiSelect from '#src/components/multi-select.gts';
import NumberInput from '#src/components/number-input.gts';
import OverflowMenu from '#src/components/overflow-menu.gts';
import Pagination from '#src/components/pagination.gts';
import PaginationNav from '#src/components/pagination-nav.gts';
import PasswordInput from '#src/components/password-input.gts';
import ProgressIndicator from '#src/components/progress-indicator.gts';
import RadioButtonGroup from '#src/components/radio-button/radio-button-group.gts';
import Search from '#src/components/search.gts';
import Select from '#src/components/select.gts';
import SelectableTag from '#src/components/selectable-tag.gts';
import SelectableTile from '#src/components/tile/selectable-tile.gts';
import SideNavMenu from '#src/components/ui-shell/side-nav-menu.gts';
import Slider from '#src/components/slider.gts';
import Tabs from '#src/components/tabs.gts';
import TextArea from '#src/components/text-area.gts';
import TextInput from '#src/components/text-input.gts';
import TileGroup from '#src/components/tile/tile-group.gts';
import TimePicker from '#src/components/time-picker.gts';
import TimePickerSelect from '#src/components/time-picker/time-picker-select.gts';
import Toggle from '#src/components/toggle.gts';
import Toggletip from '#src/components/toggletip.gts';
import TreeView from '#src/components/tree-view.gts';

import type { ComponentLike } from '@glint/template';

/**
 * The arguments a component keeps its state from, given it by the test:
 * `value` is the one that controls it (`@checked`, `@selectedItem`), and
 * `initial` the one that only sets it at first (`@defaultChecked`).
 */
interface State<T> {
  value?: T;
  initial?: T;
  onChange?: () => void;
}

interface Case<T> {
  /** The component, with its arguments bound to the state. */
  component: (state: State<T>) => ComponentLike;
  /** Two values, and what `read` gives for each. */
  a: [value: T, shown: string];
  b: [value: T, shown: string];
  /** Changes the state as a user does, and what `read` gives then. */
  pick: () => Promise<unknown>;
  picked: string;
  read: () => string;
  /** It has an argument that only sets the state at first. */
  initial?: boolean;
  /** It has one that controls the state. True unless set. */
  controlled?: boolean;
  /** That one is required, and controls it only with a change handler. */
  required?: boolean;
  /**
   * With a change handler that leaves `value` as it is, whether the state
   * stays, or moves as Carbon React's does. Set unless `controlled` is false.
   */
  holds?: boolean;
}

const abc = ['a', 'b', 'c'];
const four = [0, 1, 2, 3];

const values = (selector: string) => () =>
  findAll(selector)
    .map((element) => (element as HTMLInputElement).value)
    .join();
const attribute = (selector: string, name: string) => () =>
  findAll(selector)
    .map((element) => element.getAttribute(name))
    .join();
const checked = (selector: string) => () =>
  findAll(selector)
    .map((element) => (element as HTMLInputElement).checked)
    .join();
const clickNth = (selector: string, index: number) => () =>
  click(findAll(selector)[index]!);

const pickOption = async (index: number) => {
  if (!find('[role="option"]')) {
    await click('button.cds--list-box__menu-icon, button.cds--list-box__field');
  }

  await click(findAll('[role="option"]')[index]!);
};

const define = <T,>(testCase: Case<T>) => testCase as Case<unknown>;

const text = {
  a: ['a', 'a'] as [string, string],
  b: ['b', 'b'] as [string, string],
  pick: () => fillIn('#field', 'typed'),
  picked: 'typed',
  read: values('#field'),
  initial: true,
  holds: true,
};

const cases: Record<string, Case<unknown>> = {
  'AI Chat ChainOfThought step': define<boolean>({
    component: (s) => <template>
      <ChainOfThought @open={{true}} as |Step|>
        <Step @title="T" @open={{s.value}} @onToggle={{s.onChange}}>Body</Step>
      </ChainOfThought>
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds-aichat-chain-of-thought-step button'),
    picked: 'true',
    read: attribute(
      '.cds-aichat-chain-of-thought-step button',
      'aria-expanded',
    ),
    holds: false,
  }),
  'AI Chat ChainOfThoughtToggle': define<boolean>({
    component: (s) => <template>
      <ChainOfThoughtToggle @open={{s.value}} @onToggle={{s.onChange}} />
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds-aichat-chain-of-thought-toggle'),
    picked: 'true',
    read: attribute('.cds-aichat-chain-of-thought-toggle', 'aria-expanded'),
    holds: true,
  }),
  'AI Chat ReasoningSteps step': define<boolean>({
    component: (s) => <template>
      <ReasoningSteps @open={{true}} as |Step|>
        <Step @title="T" @open={{s.value}} @onToggle={{s.onChange}}>Body</Step>
      </ReasoningSteps>
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds-aichat-reasoning-step button'),
    picked: 'true',
    read: attribute('.cds-aichat-reasoning-step button', 'aria-expanded'),
    holds: false,
  }),
  'AI Chat ReasoningStepsToggle': define<boolean>({
    component: (s) => <template>
      <ReasoningStepsToggle @open={{s.value}} @onToggle={{s.onChange}} />
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds-aichat-reasoning-steps-toggle'),
    picked: 'true',
    read: attribute('.cds-aichat-reasoning-steps-toggle', 'aria-expanded'),
    holds: true,
  }),
  'AI Chat Transcript': define<boolean>({
    component: (s) => <template>
      <Transcript
        @text="Hello"
        @expanded={{s.value}}
        @onToggle={{s.onChange}}
      />
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds-aichat-transcript__toggle'),
    picked: 'true',
    read: attribute('.cds-aichat-transcript__toggle', 'aria-expanded'),
    holds: true,
  }),
  'AI Chat ChatHistoryPanelMenu': define<boolean>({
    component: (s) => <template>
      <ChatHistoryPanelMenu
        @title="T"
        @expanded={{s.value}}
        @onToggle={{s.onChange}}
      />
    </template>,
    a: [false, 'false'],
    b: [true, 'true'],
    pick: () => click('.cds--side-nav__submenu'),
    picked: 'false',
    read: attribute('.cds--side-nav__submenu', 'aria-expanded'),
    holds: true,
  }),
  Accordion: define<boolean>({
    component: (s) => <template>
      <Accordion as |Item|>
        <Item @title="T" @open={{s.value}} @onHeadingClick={{s.onChange}} />
      </Accordion>
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds--accordion__heading'),
    picked: 'true',
    read: attribute('.cds--accordion__heading', 'aria-expanded'),
    holds: false,
  }),
  Checkbox: define<boolean>({
    component: (s) => <template>
      <Checkbox
        @labelText="L"
        @checked={{s.value}}
        @defaultChecked={{s.initial}}
        @onChange={{s.onChange}}
      />
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('input'),
    picked: 'true',
    read: checked('input'),
    initial: true,
    holds: true,
  }),
  ComboBox: define<string>({
    component: (s) => <template>
      <ComboBox
        @titleText="T"
        @items={{abc}}
        @selectedItem={{s.value}}
        @initialSelectedItem={{s.initial}}
        @onChange={{s.onChange}}
      />
    </template>,
    a: ['a', 'a'],
    b: ['b', 'b'],
    pick: () => pickOption(2),
    picked: 'c',
    read: values('input'),
    initial: true,
    holds: false,
  }),
  Dropdown: define<string>({
    component: (s) => <template>
      <Dropdown
        @titleText="T"
        @label="None"
        @items={{abc}}
        @selectedItem={{s.value}}
        @initialSelectedItem={{s.initial}}
        @onChange={{s.onChange}}
      />
    </template>,
    a: ['a', 'a'],
    b: ['b', 'b'],
    pick: () => pickOption(2),
    picked: 'c',
    read: () => find('.cds--list-box__label')!.textContent.trim(),
    initial: true,
    holds: true,
  }),
  ExpandableTile: define<boolean>({
    component: (s) => <template>
      <ExpandableTile @expanded={{s.value}} @onClick={{handler s}} />
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds--tile__chevron'),
    picked: 'true',
    read: attribute('.cds--tile__chevron', 'aria-expanded'),
    holds: false,
  }),
  FilterableMultiSelect: define<string[]>({
    component: (s) => <template>
      <FilterableMultiSelect
        @id="field"
        @titleText="T"
        @open={{true}}
        @items={{abc}}
        @selectedItems={{s.value}}
        @initialSelectedItems={{s.initial}}
        @onChange={{s.onChange}}
      />
    </template>,
    a: [['a', 'b'], '2'],
    b: [[], ''],
    pick: () => pickOption(2),
    picked: '1',
    read: () => find('.cds--tag--filter')?.textContent.trim() ?? '',
    initial: true,
    holds: true,
  }),
  MenuItemRadioGroup: define<string>({
    component: (s) => <template>
      <Menu @open={{true}} @label="M" as |_Item _Selectable RadioGroup|>
        <RadioGroup
          @label="L"
          @items={{abc}}
          @selectedItem={{s.value}}
          @defaultSelectedItem={{s.initial}}
          @onChange={{s.onChange}}
        />
      </Menu>
    </template>,
    a: ['a', 'true,false,false'],
    b: ['b', 'false,true,false'],
    pick: () => click(menuItems('menuitemradio')[2]!),
    picked: 'false,false,true',
    read: () => ariaChecked('menuitemradio'),
    initial: true,
    holds: true,
  }),
  MenuItemSelectable: define<boolean>({
    component: (s) => <template>
      <Menu @open={{true}} @label="M" as |_Item Selectable|>
        <Selectable
          @label="L"
          @selected={{s.value}}
          @defaultSelected={{s.initial}}
          @onChange={{s.onChange}}
        />
      </Menu>
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click(menuItems('menuitemcheckbox')[0]!),
    picked: 'true',
    read: () => ariaChecked('menuitemcheckbox'),
    initial: true,
    holds: true,
  }),
  MultiSelect: define<string[]>({
    component: (s) => <template>
      <MultiSelect
        @id="field"
        @titleText="T"
        @label="None"
        @items={{abc}}
        @selectedItems={{s.value}}
        @initialSelectedItems={{s.initial}}
        @onChange={{s.onChange}}
      />
    </template>,
    a: [['a', 'b'], '2'],
    b: [[], ''],
    pick: () => pickOption(2),
    picked: '1',
    read: () => find('.cds--tag--filter')?.textContent.trim() ?? '',
    initial: true,
    holds: true,
  }),
  NumberInput: define<number>({
    component: (s) => <template>
      <NumberInput
        @label="L"
        @value={{s.value}}
        @defaultValue={{s.initial}}
        @onChange={{s.onChange}}
      />
    </template>,
    a: [5, '5'],
    b: [0, '0'],
    pick: () => click('.up-icon'),
    picked: '1',
    read: values('input'),
    initial: true,
    holds: true,
  }),
  OverflowMenu: define<boolean>({
    component: (s) => <template>
      <OverflowMenu @open={{s.value}} @onOpen={{s.onChange}} as |Item|>
        <Item @itemText="I" />
      </OverflowMenu>
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds--overflow-menu'),
    picked: 'true',
    read: attribute('.cds--overflow-menu', 'aria-expanded'),
    holds: false,
  }),
  Pagination: define<number>({
    component: (s) => <template>
      <Pagination
        @totalItems={{50}}
        @page={{s.value}}
        @onChange={{s.onChange}}
      />
    </template>,
    a: [3, '3'],
    b: [4, '4'],
    pick: () => fillIn('.cds--pagination__right select', '2'),
    picked: '2',
    read: values('.cds--pagination__right select'),
    holds: false,
  }),
  'Pagination (@pageSize)': define<number>({
    component: (s) => <template>
      <Pagination
        @totalItems={{50}}
        @pageSizes={{pageSizes}}
        @pageSize={{s.value}}
        @onChange={{s.onChange}}
      />
    </template>,
    a: [20, '20'],
    b: [10, '10'],
    pick: () => fillIn('.cds--pagination__left select', '50'),
    picked: '50',
    read: values('.cds--pagination__left select'),
    holds: false,
  }),
  PaginationNav: define<number>({
    component: (s) => <template>
      <PaginationNav
        @totalItems={{4}}
        @itemsShown={{4}}
        @page={{s.value}}
        @onChange={{s.onChange}}
      />
    </template>,
    a: [1, ',page,,'],
    b: [0, 'page,,,'],
    pick: clickNth('.cds--pagination-nav__page', 3),
    picked: ',,,page',
    read: attribute('.cds--pagination-nav__page', 'aria-current'),
    holds: false,
  }),
  PasswordInput: define<string>({
    ...text,
    component: (s) => <template>
      <PasswordInput
        @id="field"
        @labelText="L"
        @value={{s.value}}
        @defaultValue={{s.initial}}
        {{on "input" (handler s)}}
      />
    </template>,
  }),
  'PasswordInput type': define<'password' | 'text'>({
    component: (s) => <template>
      <PasswordInput
        @labelText="L"
        @type={{s.value}}
        @onTogglePasswordVisibility={{s.onChange}}
      />
    </template>,
    a: ['text', 'text'],
    b: ['password', 'password'],
    pick: () => click('button'),
    picked: 'text',
    read: attribute('input', 'type'),
    holds: false,
  }),
  ProgressIndicator: define<number>({
    component: (s) => <template>
      <ProgressIndicator
        @currentIndex={{s.value}}
        @onChange={{s.onChange}}
        as |Step|
      >
        {{#each abc as |label|}}<Step @label={{label}} />{{/each}}
      </ProgressIndicator>
    </template>,
    a: [1, 'false,true,false'],
    b: [0, 'true,false,false'],
    pick: clickNth('.cds--progress-step-button', 2),
    // Only @currentIndex moves it, as in Carbon React.
    picked: 'true,false,false',
    read: () =>
      findAll('.cds--progress-step')
        .map((step) => step.classList.contains('cds--progress-step--current'))
        .join(),
    holds: true,
  }),
  RadioButtonGroup: define<string>({
    component: (s) => <template>
      <RadioButtonGroup
        @legendText="G"
        @valueSelected={{s.value}}
        @defaultSelected={{s.initial}}
        @onChange={{s.onChange}}
        as |Radio|
      >
        {{#each abc as |value|}}
          <Radio @value={{value}} @labelText={{value}} />
        {{/each}}
      </RadioButtonGroup>
    </template>,
    a: ['a', 'true,false,false'],
    b: ['b', 'false,true,false'],
    pick: clickNth('input', 2),
    picked: 'false,false,true',
    read: checked('input'),
    initial: true,
    holds: false,
  }),
  Search: define<string>({
    ...text,
    component: (s) => <template>
      <Search
        @id="field"
        @labelText="L"
        @value={{s.value}}
        @defaultValue={{s.initial}}
        {{on "input" (handler s)}}
      />
    </template>,
  }),
  Select: define<string>({
    component: (s) => <template>
      <Select
        @labelText="L"
        @value={{s.value}}
        @defaultValue={{s.initial}}
        {{on "change" (handler s)}}
        as |Item|
      >
        {{#each abc as |value|}}
          <Item @value={{value}} @text={{value}} />
        {{/each}}
      </Select>
    </template>,
    a: ['b', 'b'],
    b: ['a', 'a'],
    pick: () => fillIn('select', 'c'),
    picked: 'c',
    read: values('select'),
    initial: true,
    holds: true,
  }),
  SelectableTag: define<boolean>({
    component: (s) => <template>
      <SelectableTag
        @text="T"
        @selected={{s.value}}
        @defaultSelected={{s.initial}}
        @onChange={{s.onChange}}
      />
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds--tag--selectable'),
    picked: 'true',
    read: attribute('.cds--tag--selectable', 'aria-pressed'),
    initial: true,
    holds: true,
  }),
  SelectableTile: define<boolean>({
    component: (s) => <template>
      <SelectableTile @selected={{s.value}} @onChange={{s.onChange}} />
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds--tile--selectable'),
    picked: 'true',
    read: attribute('.cds--tile--selectable', 'aria-checked'),
    holds: true,
  }),
  SideNavMenu: define<boolean>({
    component: (s) => <template>
      <SideNavMenu @title="T" @defaultExpanded={{s.initial}} />
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds--side-nav__submenu'),
    picked: 'true',
    read: attribute('.cds--side-nav__submenu', 'aria-expanded'),
    initial: true,
    controlled: false,
  }),
  Slider: define<number>({
    component: (s) => <template>
      <Slider
        @labelText="L"
        @min={{0}}
        @max={{100}}
        @value={{valueOrZero s}}
        @onChange={{s.onChange}}
      />
    </template>,
    a: [10, '10'],
    b: [0, '0'],
    pick: () => triggerKeyEvent('[role="slider"]', 'keydown', 'ArrowRight'),
    picked: '1',
    read: attribute('[role="slider"]', 'aria-valuenow'),
    required: true,
    holds: true,
  }),
  Tabs: define<number>({
    component: (s) => <template>
      <Tabs
        @selectedIndex={{s.value}}
        @defaultSelectedIndex={{s.initial}}
        @onChange={{s.onChange}}
        as |TabList TabPanels|
      >
        <TabList aria-label="L" as |Tab|>
          {{#each four as |tab|}}<Tab>{{tab}}</Tab>{{/each}}
        </TabList>
        <TabPanels as |TabPanel|>
          {{#each four as |tab|}}<TabPanel>{{tab}}</TabPanel>{{/each}}
        </TabPanels>
      </Tabs>
    </template>,
    a: [1, 'false,true,false,false'],
    b: [0, 'true,false,false,false'],
    pick: clickNth('[role="tab"]', 3),
    picked: 'false,false,false,true',
    read: attribute('[role="tab"]', 'aria-selected'),
    initial: true,
    holds: true,
  }),
  TextArea: define<string>({
    ...text,
    component: (s) => <template>
      <TextArea
        @id="field"
        @labelText="L"
        @value={{s.value}}
        @defaultValue={{s.initial}}
        {{on "input" (handler s)}}
      />
    </template>,
  }),
  TextInput: define<string>({
    ...text,
    component: (s) => <template>
      <TextInput
        @id="field"
        @labelText="L"
        @value={{s.value}}
        @defaultValue={{s.initial}}
        {{on "input" (handler s)}}
      />
    </template>,
  }),
  TileGroup: define<string>({
    component: (s) => <template>
      <TileGroup
        @legend="G"
        @name="tiles"
        @valueSelected={{s.value}}
        @defaultSelected={{s.initial}}
        @onChange={{s.onChange}}
        as |Tile|
      >
        {{#each abc as |value|}}
          <Tile @value={{value}}>{{value}}</Tile>
        {{/each}}
      </TileGroup>
    </template>,
    a: ['a', 'true,false,false'],
    b: ['b', 'false,true,false'],
    pick: clickNth('input', 2),
    picked: 'false,false,true',
    read: checked('input'),
    initial: true,
    holds: true,
  }),
  TimePicker: define<string>({
    ...text,
    component: (s) => <template>
      <TimePicker
        @id="field"
        @labelText="L"
        @value={{s.value}}
        @defaultValue={{s.initial}}
        {{on "input" (handler s)}}
      />
    </template>,
  }),
  TimePickerSelect: define<string>({
    component: (s) => <template>
      <TimePickerSelect
        @value={{s.value}}
        @defaultValue={{s.initial}}
        {{on "change" (handler s)}}
      >
        {{#each abc as |value|}}
          <option value={{value}}>{{value}}</option>
        {{/each}}
      </TimePickerSelect>
    </template>,
    a: ['b', 'b'],
    b: ['a', 'a'],
    pick: () => fillIn('select', 'c'),
    picked: 'c',
    read: values('select'),
    initial: true,
    holds: true,
  }),
  Toggle: define<boolean>({
    component: (s) => <template>
      <Toggle
        @id="field"
        @labelText="L"
        @toggled={{s.value}}
        @defaultToggled={{s.initial}}
        @onToggle={{s.onChange}}
      />
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('#field'),
    picked: 'true',
    read: attribute('#field', 'aria-checked'),
    initial: true,
    holds: true,
  }),
  Toggletip: define<boolean>({
    component: (s) => <template>
      <Toggletip @defaultOpen={{s.initial}} as |t|>
        <t.Button @label="L">i</t.Button>
        <t.Content>C</t.Content>
      </Toggletip>
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds--toggletip-button'),
    picked: 'true',
    read: attribute('.cds--toggletip-button', 'aria-expanded'),
    initial: true,
    controlled: false,
  }),
  TreeView: define<string[]>({
    component: (s) => <template>
      <TreeView
        @label="T"
        @selected={{s.value}}
        @onSelect={{s.onChange}}
        as |Node|
      >
        {{#each abc as |id|}}<Node @id={{id}} @label={{id}} />{{/each}}
      </TreeView>
    </template>,
    a: [['a'], 'true,false,false'],
    b: [['b'], 'false,true,false'],
    pick: () => click('#c'),
    picked: 'false,false,true',
    read: attribute('[role="treeitem"]', 'aria-selected'),
    holds: false,
  }),
  'TreeView (@active)': define<string>({
    component: (s) => <template>
      <TreeView
        @label="T"
        @active={{s.value}}
        @onActivate={{s.onChange}}
        as |Node|
      >
        {{#each abc as |id|}}<Node @id={{id}} @label={{id}} />{{/each}}
      </TreeView>
    </template>,
    a: ['a', 'true,false,false'],
    b: ['b', 'false,true,false'],
    pick: () => click('#c'),
    picked: 'false,false,true',
    read: () =>
      findAll('[role="treeitem"]')
        .map((node) => node.classList.contains('cds--tree-node--active'))
        .join(),
    holds: false,
  }),
  TreeNode: define<boolean>({
    component: (s) => <template>
      <TreeView @label="T" as |Node|>
        <Node
          @id="a"
          @label="A"
          @isExpanded={{s.value}}
          @onToggle={{s.onChange}}
          as |Child|
        ><Child @label="B" /></Node>
      </TreeView>
    </template>,
    a: [true, 'true'],
    b: [false, 'false'],
    pick: () => click('.cds--tree-parent-node__toggle'),
    picked: 'true',
    read: attribute('#a', 'aria-expanded'),
    holds: true,
  }),
};

const pageSizes = [10, 20, 50];
const valueOrZero = (state: State<number>) => state.value ?? 0;

// `{{on}}` needs a function, with or without a handler in the test.
function handler(state: State<unknown>) {
  return () => state.onChange?.();
}

// Menu renders outside the test's element.
function menuItems(role: string) {
  return [...document.querySelectorAll(`[role="${role}"]`)];
}

function ariaChecked(role: string) {
  return menuItems(role)
    .map((item) => item.getAttribute('aria-checked'))
    .join();
}

module('Integration | Arguments that set state', (hooks) => {
  setupRenderingTest(hooks);

  for (const [name, testCase] of Object.entries(cases)) {
    const { component, a, b, pick, picked, read, holds } = testCase;

    module(name, () => {
      if (testCase.initial) {
        test('the initial value is only that', async function (assert) {
          const state = trackedObject<State<unknown>>({ initial: a[0] });

          await render(component(state));
          assert.strictEqual(read(), a[1]);
          state.initial = b[0];
          await rerender();
          assert.strictEqual(read(), a[1], 'changing it moves nothing');
        });
      }

      test('it keeps its own state, and reports a change once', async function (assert) {
        const onChange = () => assert.step('change');
        const state = trackedObject<State<unknown>>(
          testCase.required ? { value: b[0] } : { onChange },
        );

        await render(component(state));
        await pick();
        assert.strictEqual(read(), picked);

        const reports = !testCase.required && testCase.controlled !== false;

        assert.verifySteps(reports ? ['change'] : []);
      });

      if (testCase.controlled === false) {
        return;
      }

      test('it follows its argument, with and without a handler', async function (assert) {
        for (const onChange of [undefined, () => {}]) {
          const state = trackedObject<State<unknown>>({
            value: a[0],
            onChange,
          });

          await render(component(state));
          assert.strictEqual(read(), a[1]);
          state.value = b[0];
          await rerender();
          assert.strictEqual(read(), b[1]);
          state.value = a[0];
          await rerender();
          assert.strictEqual(read(), a[1]);
        }
      });

      test('it follows its argument after a change that left it as it was', async function (assert) {
        const state = trackedObject<State<unknown>>({
          value: b[0],
          onChange: () => assert.step('change'),
        });

        await render(component(state));
        await pick();

        assert.verifySteps(['change']);
        assert.strictEqual(read(), holds ? b[1] : picked);

        state.onChange = undefined;
        state.value = a[0];
        await rerender();
        assert.strictEqual(read(), a[1]);
        state.value = b[0];
        await rerender();
        assert.strictEqual(read(), b[1]);
      });

      if (holds) {
        test('it drops a change its argument turned down', async function (assert) {
          const state = trackedObject<State<unknown>>({
            value: b[0],
            onChange: () => {},
          });

          await render(component(state));
          await pick();
          state.onChange = undefined;
          await rerender();
          assert.strictEqual(read(), b[1]);
        });
      }
    });
  }
});
