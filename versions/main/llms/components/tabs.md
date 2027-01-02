# Tabs

`Tabs` holds the selection and yields `TabList` and `TabPanels`, as Carbon React's composed API. `TabList` yields a `Tab` for each tab, and an `IconTab` for a tab shown as an icon; `TabPanels` yields a `TabPanel` for each panel, and the nth tab controls the nth panel. The selection is uncontrolled (`@defaultSelectedIndex`) or controlled with `@selectedIndex` and `@onChange`. A `Tab` with `@href`, or `@route` (plus `@models` and `@query`), is a link, as Carbon React's `as` given a router `Link`: clicking it selects the tab and follows the link. `TabsVertical` takes the same selection args and yields `TabListVertical` and `TabPanels`, with the tabs in a column beside the panels from the md breakpoint up.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/tabs.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/tabs/usage) | [Accessibility](https://www.carbondesignsystem.com/components/tabs/accessibility)

```js
import { Tabs } from 'carbon-components-ember/components';
```

## Activation modes

By default, a tab is selected as soon as an arrow key moves focus to it. With `@activation="manual"` on `TabList`, the arrow keys only move focus, and <kbd>Enter</kbd> or <kbd>Space</kbd> selects the tab. Use it when showing a panel is slow, such as one that loads its data. [Manual](#manual) shows it.

## Tabs and the grid

A tab is as wide as its label, so tabs don't line up with a grid. `@fullWidth={{true}}` on a `TabList` with `@contained={{true}}` makes them share its width equally. It applies from the `lg` breakpoint up, and to at most 8 tabs.

To have each tab take whole columns, put the tabs in a `Column` whose span is a multiple of their number. Five tabs of two columns each:

```gts
<Grid @condensed={{true}} as |grid|>
  <grid.Column @lg={{10}}>
    <Tabs as |TabList TabPanels|>
      <TabList aria-label="Sections" @contained={{true}} @fullWidth={{true}} as |Tab|>…</TabList>
      <TabPanels as |TabPanel|>…</TabPanels>
    </Tabs>
  </grid.Column>
</Grid>
```

[Contained Full Width](#contained-full-width) shows them in a grid.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@defaultSelectedIndex` | `number` | `0` | Which tab is selected when first rendered, when `@selectedIndex` isn't given. |
| `@selectedIndex` | `number` |  | Which tab is selected. When given, it wins over the selection the user makes; pair it with `@onChange` to follow it. |
| `@onChange` | `(state: { selectedIndex: number; }) => void` |  | Called with the new `selectedIndex` whenever the selected tab changes. |
| `@dismissable` | `boolean` |  | Renders a close button on every tab. Give `@onTabCloseRequest` too, and remove the tab there. |
| `@onTabCloseRequest` | `(index: number) => void` |  | Called with the index of the tab whose close button or Delete key was used. |

## Blocks

- default block
  - yields `TabList` (component)
  - yields `TabPanels` (component)

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Tabs` yields `TabList` and `TabPanels`. Each `Tab` in the list controls the panel at the same position, and the arrow keys move between tabs and select them.

```gts
import {
  Button,
  Checkbox,
  FormGroup,
  Layer,
  Tabs,
  TextInput,
} from 'carbon-components-ember/components';

import type { IconComponent } from 'carbon-components-ember/components/icon';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

const ValidationForm = <template>
  <Layer>
    <form class="tabs-story__form" aria-label="Privacy policy">
      <FormGroup @legendText="Validation example">
        <Checkbox @labelText="Accept privacy policy" />
        <Button class="tabs-story__submit">Submit</Button>
        <TextInput
          @labelText="Text input label"
          @helperText="Optional help text"
        />
      </FormGroup>
    </form>
  </Layer>
</template>;

const DEFAULT_TABS = withPanels([
  { label: 'Dashboard' },
  { label: 'Monitoring' },
  { label: 'Activity' },
  { label: 'Settings' },
]);

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <Tabs
    @defaultSelectedIndex={{0}}
    @dismissable={{false}}
    @onChange={{onChange}}
    as |TabList TabPanels|
  >
    <TabList
      aria-label="List of tabs"
      @activation="automatic"
      @contained={{false}}
      @scrollDebounceWait={{200}}
      as |Tab|
    >
      {{#each DEFAULT_TABS as |tab|}}
        <Tab
          @disabled={{tab.disabled}}
          @renderIcon={{tab.icon}}
          @secondaryLabel={{tab.secondaryLabel}}
        >{{tab.label}}</Tab>
      {{/each}}
    </TabList>
    <TabPanels as |TabPanel|>
      {{#each DEFAULT_TABS as |tab|}}
        <TabPanel>
          {{~#if tab.form}}<ValidationForm />{{else}}{{tab.panel}}{{/if~}}
        </TabPanel>
      {{/each}}
    </TabPanels>
  </Tabs>
</template>
```

### Dismissable

`@dismissable` adds a close button to each tab. `@onTabCloseRequest` receives the closed tab's index, and the story removes it from its list and keeps the selection on the same tab. A disabled tab can't be closed.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Button, Tabs } from 'carbon-components-ember/components';

import type { IconComponent } from 'carbon-components-ember/components/icon';
import type { TabsSignature } from 'carbon-components-ember/components/tabs';
import type { TabsVerticalSignature } from 'carbon-components-ember/components/tabs-vertical';
import type { IconTabSignature } from 'carbon-components-ember/components/tabs/icon-tab';
import type { TabListSignature } from 'carbon-components-ember/components/tabs/tab-list';
import type { TabListVerticalSignature } from 'carbon-components-ember/components/tabs/tab-list-vertical';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

type StoryArgs = TabsSignature['Args'] &
  Pick<
    TabListSignature['Args'],
    | 'activation'
    | 'contained'
    | 'fullWidth'
    | 'size'
    | 'scrollDebounceWait'
    | 'scrollIntoView'
  > & { ariaLabel?: string; tabs: TabDef[] } & IconStoryArgs &
  VerticalStoryArgs;

// IconTab's args in the icon stories, under the names React's stories give
// them: the controls show them as `className`, `disabled` and `label`.
type IconStoryArgs = Pick<
  IconTabSignature['Args'],
  'badgeIndicator' | 'defaultOpen' | 'enterDelayMs' | 'leaveDelayMs'
> & {
  iconTabClassName?: string;
  iconTabDisabled?: boolean;
  iconTabLabel: IconTabSignature['Args']['label'];
};

// TabListVertical's sizes include `xl`, which TabList's don't, so the
// Vertical story's `size` control sets `verticalSize`.
type VerticalStoryArgs = Pick<TabsVerticalSignature['Args'], 'height'> & {
  className?: TabListVerticalSignature['Args']['className'];
  verticalSize?: TabListVerticalSignature['Args']['size'];
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

const DEFAULT_TABS = withPanels([
  { label: 'Dashboard' },
  { label: 'Monitoring' },
  { label: 'Activity' },
  { label: 'Settings' },
]);

function dismissableRender(initial: TabDef[]) {
  return (args: StoryArgs) => {
    const state = trackedObject({ tabs: initial, selectedIndex: 0 });

    const change = ({ selectedIndex }: { selectedIndex: number }) => {
      state.selectedIndex = selectedIndex;
      args.onChange?.({ selectedIndex });
    };

    const close = (index: number) => {
      if (state.tabs[index]?.disabled) {
        return;
      }

      const selected = state.tabs[state.selectedIndex];
      const tabs = state.tabs.filter((_tab, i) => i !== index);

      state.selectedIndex =
        index === state.selectedIndex
          ? tabs.findIndex((tab) => !tab.disabled)
          : tabs.indexOf(selected!);
      state.tabs = tabs;
      args.onTabCloseRequest?.(index);
    };

    const reset = () => {
      state.tabs = initial;
    };

    return <template>
      <Button class="tabs-story__reset" {{on "click" reset}}>Reset</Button>
      <Tabs
        @selectedIndex={{state.selectedIndex}}
        @onChange={{change}}
        @dismissable={{true}}
        @onTabCloseRequest={{close}}
        as |TabList TabPanels|
      >
        <TabList
          aria-label="List of tabs"
          @contained={{args.contained}}
          @size={{args.size}}
          as |Tab|
        >
          {{#each state.tabs as |tab|}}
            <Tab
              @disabled={{tab.disabled}}
              @renderIcon={{tab.icon}}
            >{{tab.label}}</Tab>
          {{/each}}
        </TabList>
        <TabPanels as |TabPanel|>
          {{#each state.tabs as |tab|}}
            <TabPanel>{{tab.label}}</TabPanel>
          {{/each}}
        </TabPanels>
      </Tabs>
    </template>;
  };
}

const DISMISSABLE_TABS = withPanels([
  { label: 'Dashboard' },
  { label: 'Monitoring' },
  { label: 'Activity' },
  { label: 'Settings', disabled: true },
]);

const args: StoryArgs = {
  ariaLabel: 'List of tabs',
  tabs: DEFAULT_TABS,
  defaultSelectedIndex: 0,
  contained: false,
  dismissable: false,
  activation: 'automatic',
  scrollDebounceWait: 200,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  iconTabLabel: 'New Notifications',
  onTabCloseRequest: (...values: unknown[]) =>
    console.log('onTabCloseRequest', ...values),
};

const Story = dismissableRender(DISMISSABLE_TABS)(args);

<template><Story /></template>
```

### Dismissable Contained

```gts
// As in an example above: dismissableRender.

import { trackedObject } from '@ember/reactive/collections';
import { Button, Tabs } from 'carbon-components-ember/components';

import type { IconComponent } from 'carbon-components-ember/components/icon';
import type { TabsSignature } from 'carbon-components-ember/components/tabs';
import type { TabsVerticalSignature } from 'carbon-components-ember/components/tabs-vertical';
import type { IconTabSignature } from 'carbon-components-ember/components/tabs/icon-tab';
import type { TabListSignature } from 'carbon-components-ember/components/tabs/tab-list';
import type { TabListVerticalSignature } from 'carbon-components-ember/components/tabs/tab-list-vertical';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

type StoryArgs = TabsSignature['Args'] &
  Pick<
    TabListSignature['Args'],
    | 'activation'
    | 'contained'
    | 'fullWidth'
    | 'size'
    | 'scrollDebounceWait'
    | 'scrollIntoView'
  > & { ariaLabel?: string; tabs: TabDef[] } & IconStoryArgs &
  VerticalStoryArgs;

// IconTab's args in the icon stories, under the names React's stories give
// them: the controls show them as `className`, `disabled` and `label`.
type IconStoryArgs = Pick<
  IconTabSignature['Args'],
  'badgeIndicator' | 'defaultOpen' | 'enterDelayMs' | 'leaveDelayMs'
> & {
  iconTabClassName?: string;
  iconTabDisabled?: boolean;
  iconTabLabel: IconTabSignature['Args']['label'];
};

// TabListVertical's sizes include `xl`, which TabList's don't, so the
// Vertical story's `size` control sets `verticalSize`.
type VerticalStoryArgs = Pick<TabsVerticalSignature['Args'], 'height'> & {
  className?: TabListVerticalSignature['Args']['className'];
  verticalSize?: TabListVerticalSignature['Args']['size'];
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

const DEFAULT_TABS = withPanels([
  { label: 'Dashboard' },
  { label: 'Monitoring' },
  { label: 'Activity' },
  { label: 'Settings' },
]);

const DISMISSABLE_TABS = withPanels([
  { label: 'Dashboard' },
  { label: 'Monitoring' },
  { label: 'Activity' },
  { label: 'Settings', disabled: true },
]);

const args: StoryArgs = {
  ariaLabel: 'List of tabs',
  tabs: DEFAULT_TABS,
  defaultSelectedIndex: 0,
  contained: true,
  dismissable: false,
  activation: 'automatic',
  scrollDebounceWait: 200,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  iconTabLabel: 'New Notifications',
  onTabCloseRequest: (...values: unknown[]) =>
    console.log('onTabCloseRequest', ...values),
};

const Story = dismissableRender(DISMISSABLE_TABS)(args);

<template><Story /></template>
```

### Dismissable With Icons

Dismissable tabs with `@renderIcon` on each `Tab`.

```gts
// As in an example above: dismissableRender.

import { trackedObject } from '@ember/reactive/collections';
import { Button, Tabs } from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import CloudMonitoring from 'carbon-components-ember/components/icons/cloud-monitoring';
import Dashboard from 'carbon-components-ember/components/icons/dashboard';
import Settings from 'carbon-components-ember/components/icons/settings';

import type { IconComponent } from 'carbon-components-ember/components/icon';
import type { TabsSignature } from 'carbon-components-ember/components/tabs';
import type { TabsVerticalSignature } from 'carbon-components-ember/components/tabs-vertical';
import type { IconTabSignature } from 'carbon-components-ember/components/tabs/icon-tab';
import type { TabListSignature } from 'carbon-components-ember/components/tabs/tab-list';
import type { TabListVerticalSignature } from 'carbon-components-ember/components/tabs/tab-list-vertical';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

type StoryArgs = TabsSignature['Args'] &
  Pick<
    TabListSignature['Args'],
    | 'activation'
    | 'contained'
    | 'fullWidth'
    | 'size'
    | 'scrollDebounceWait'
    | 'scrollIntoView'
  > & { ariaLabel?: string; tabs: TabDef[] } & IconStoryArgs &
  VerticalStoryArgs;

// IconTab's args in the icon stories, under the names React's stories give
// them: the controls show them as `className`, `disabled` and `label`.
type IconStoryArgs = Pick<
  IconTabSignature['Args'],
  'badgeIndicator' | 'defaultOpen' | 'enterDelayMs' | 'leaveDelayMs'
> & {
  iconTabClassName?: string;
  iconTabDisabled?: boolean;
  iconTabLabel: IconTabSignature['Args']['label'];
};

// TabListVertical's sizes include `xl`, which TabList's don't, so the
// Vertical story's `size` control sets `verticalSize`.
type VerticalStoryArgs = Pick<TabsVerticalSignature['Args'], 'height'> & {
  className?: TabListVerticalSignature['Args']['className'];
  verticalSize?: TabListVerticalSignature['Args']['size'];
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

const DEFAULT_TABS = withPanels([
  { label: 'Dashboard' },
  { label: 'Monitoring' },
  { label: 'Activity' },
  { label: 'Settings' },
]);

const args: StoryArgs = {
  ariaLabel: 'List of tabs',
  tabs: DEFAULT_TABS,
  defaultSelectedIndex: 0,
  contained: false,
  dismissable: false,
  activation: 'automatic',
  scrollDebounceWait: 200,
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  iconTabLabel: 'New Notifications',
  onTabCloseRequest: (...values: unknown[]) =>
    console.log('onTabCloseRequest', ...values),
};

const Story = dismissableRender(
  withPanels([
    { label: 'Dashboard', icon: Dashboard },
    { label: 'Monitoring', icon: CloudMonitoring },
    { label: 'Activity', icon: Activity },
    { label: 'Settings', icon: Settings, disabled: true },
  ]),
)(args);

<template><Story /></template>
```

### With Icons

`@renderIcon` on a `Tab` shows an icon beside its label. This story uses `@activation="manual"`.

```gts
// As in an example above: ValidationForm.

import {
  Button,
  Checkbox,
  FormGroup,
  Layer,
  Tabs,
  TextInput,
} from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import CloudMonitoring from 'carbon-components-ember/components/icons/cloud-monitoring';
import Dashboard from 'carbon-components-ember/components/icons/dashboard';
import IbmWatsonDiscovery from 'carbon-components-ember/components/icons/ibm-watson-discovery';
import Settings from 'carbon-components-ember/components/icons/settings';

import type { IconComponent } from 'carbon-components-ember/components/icon';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

// The second panel of most of React's stories holds a form.
const withForm = (tabs: TabDef[]) =>
  tabs.map((tab, index) => ({ ...tab, form: index === 1 }));

const ICON_TABS = withPanels([
  { label: 'Dashboard', icon: Dashboard },
  { label: 'Monitoring', icon: CloudMonitoring },
  { label: 'Activity', icon: Activity },
  { label: 'Analyze', icon: IbmWatsonDiscovery },
  { label: 'Settings', icon: Settings, disabled: true },
]);

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const tabs = withForm(ICON_TABS);

<template>
  <Tabs
    @defaultSelectedIndex={{0}}
    @dismissable={{false}}
    @onChange={{onChange}}
    as |TabList TabPanels|
  >
    <TabList
      aria-label="List of tabs"
      @activation="manual"
      @contained={{false}}
      @scrollDebounceWait={{200}}
      as |Tab|
    >
      {{#each tabs as |tab|}}
        <Tab
          @disabled={{tab.disabled}}
          @renderIcon={{tab.icon}}
          @secondaryLabel={{tab.secondaryLabel}}
        >{{tab.label}}</Tab>
      {{/each}}
    </TabList>
    <TabPanels as |TabPanel|>
      {{#each tabs as |tab|}}
        <TabPanel>
          {{~#if tab.form}}<ValidationForm />{{else}}{{tab.panel}}{{/if~}}
        </TabPanel>
      {{/each}}
    </TabPanels>
  </Tabs>
</template>
```

### Manual

`@activation="manual"` on `TabList`: the arrow keys only move focus, and Enter or Space selects the focused tab.

```gts
// As in an example above: ValidationForm.

import {
  Button,
  Checkbox,
  FormGroup,
  Layer,
  Tabs,
  TextInput,
} from 'carbon-components-ember/components';

import type { IconComponent } from 'carbon-components-ember/components/icon';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

// The second panel of most of React's stories holds a form.
const withForm = (tabs: TabDef[]) =>
  tabs.map((tab, index) => ({ ...tab, form: index === 1 }));

const ALL_TABS = withPanels([
  { label: 'Dashboard' },
  { label: 'Monitoring' },
  { label: 'Activity' },
  { label: 'Analyze' },
  { label: 'Settings', disabled: true },
]);

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const tabs = withForm(ALL_TABS);

<template>
  <Tabs
    @defaultSelectedIndex={{0}}
    @dismissable={{false}}
    @onChange={{onChange}}
    as |TabList TabPanels|
  >
    <TabList
      aria-label="List of tabs"
      @activation="manual"
      @contained={{false}}
      @scrollDebounceWait={{200}}
      as |Tab|
    >
      {{#each tabs as |tab|}}
        <Tab
          @disabled={{tab.disabled}}
          @renderIcon={{tab.icon}}
          @secondaryLabel={{tab.secondaryLabel}}
        >{{tab.label}}</Tab>
      {{/each}}
    </TabList>
    <TabPanels as |TabPanel|>
      {{#each tabs as |tab|}}
        <TabPanel>
          {{~#if tab.form}}<ValidationForm />{{else}}{{tab.panel}}{{/if~}}
        </TabPanel>
      {{/each}}
    </TabPanels>
  </Tabs>
</template>
```

### Icon 20 Only

With `@iconSize="lg"`, `TabList` sizes its `IconTab`s for 20px icons. Give each icon `@size={{20}}`.

```gts
import { Tabs } from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import Chat from 'carbon-components-ember/components/icons/chat';
import IbmWatsonDiscovery from 'carbon-components-ember/components/icons/ibm-watson-discovery';
import Notification from 'carbon-components-ember/components/icons/notification';

<template>
  <Tabs as |TabList TabPanels|>
    <TabList aria-label="List of tabs" @iconSize="lg" as |Tab IconTab|>
      <IconTab @label="Analyze" @disabled={{true}}>
        <IbmWatsonDiscovery @size={{20}} @ariaLabel="Analyze" />
      </IconTab>
      <IconTab @label="Activity">
        <Activity @size={{20}} @ariaLabel="Activity" />
      </IconTab>
      <IconTab
        class=""
        @badgeIndicator={{false}}
        @defaultOpen={{false}}
        @disabled={{false}}
        @label="New Notifications"
      >
        <Notification @size={{20}} @ariaLabel="Notification" />
      </IconTab>
      <IconTab @label="Chat">
        <Chat @size={{20}} @ariaLabel="Chat" />
      </IconTab>
    </TabList>
    <TabPanels as |TabPanel|>
      <TabPanel>Tab Panel 1</TabPanel>
      <TabPanel>Tab Panel 2</TabPanel>
      <TabPanel>Tab Panel 3</TabPanel>
      <TabPanel>Tab Panel 4</TabPanel>
    </TabPanels>
  </Tabs>
</template>
```

### Icon Only

`IconTab` is a tab shown as an icon, its block. Its `@label` names the tab and shows in a tooltip, as in `IconButton`. `TabList`'s `@iconSize` sizes the tabs for the icons: `default` for 16px ones, `lg` for 20px ones. `@badgeIndicator` shows a dot on the tab.

```gts
import { Tabs } from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import Chat from 'carbon-components-ember/components/icons/chat';
import IbmWatsonDiscovery from 'carbon-components-ember/components/icons/ibm-watson-discovery';
import Notification from 'carbon-components-ember/components/icons/notification';

<template>
  <Tabs as |TabList TabPanels|>
    <TabList
      aria-label="List of tabs"
      @iconSize="default"
      @size="md"
      as |Tab IconTab|
    >
      <IconTab @label="Analyze" @disabled={{true}}>
        <IbmWatsonDiscovery @ariaLabel="Analyze" />
      </IconTab>
      <IconTab @label="Activity">
        <Activity @ariaLabel="Activity" />
      </IconTab>
      <IconTab
        class=""
        @badgeIndicator={{false}}
        @defaultOpen={{false}}
        @disabled={{false}}
        @label="New Notifications"
      >
        <Notification @ariaLabel="Notification" />
      </IconTab>
      <IconTab @label="Chat">
        <Chat @ariaLabel="Chat" />
      </IconTab>
    </TabList>
    <TabPanels as |TabPanel|>
      <TabPanel>Tab Panel 1</TabPanel>
      <TabPanel>Tab Panel 2</TabPanel>
      <TabPanel>Tab Panel 3</TabPanel>
      <TabPanel>Tab Panel 4</TabPanel>
    </TabPanels>
  </Tabs>
</template>
```

### Contained

`@contained` on `TabList` renders contained tabs.

```gts
// As in an example above: ValidationForm.

import {
  Button,
  Checkbox,
  FormGroup,
  Layer,
  Tabs,
  TextInput,
} from 'carbon-components-ember/components';

import type { IconComponent } from 'carbon-components-ember/components/icon';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

// The second panel of most of React's stories holds a form.
const withForm = (tabs: TabDef[]) =>
  tabs.map((tab, index) => ({ ...tab, form: index === 1 }));

const ALL_TABS = withPanels([
  { label: 'Dashboard' },
  { label: 'Monitoring' },
  { label: 'Activity' },
  { label: 'Analyze' },
  { label: 'Settings', disabled: true },
]);

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const tabs = withForm(ALL_TABS);

<template>
  <Tabs
    @defaultSelectedIndex={{0}}
    @dismissable={{false}}
    @onChange={{onChange}}
    as |TabList TabPanels|
  >
    <TabList
      aria-label="List of tabs"
      @activation="automatic"
      @contained={{true}}
      @scrollDebounceWait={{200}}
      as |Tab|
    >
      {{#each tabs as |tab|}}
        <Tab
          @disabled={{tab.disabled}}
          @renderIcon={{tab.icon}}
          @secondaryLabel={{tab.secondaryLabel}}
        >{{tab.label}}</Tab>
      {{/each}}
    </TabList>
    <TabPanels as |TabPanel|>
      {{#each tabs as |tab|}}
        <TabPanel>
          {{~#if tab.form}}<ValidationForm />{{else}}{{tab.panel}}{{/if~}}
        </TabPanel>
      {{/each}}
    </TabPanels>
  </Tabs>
</template>
```

### Contained With Icons

Contained tabs with `@renderIcon` on each `Tab`.

```gts
// As in an example above: ValidationForm.

import {
  Button,
  Checkbox,
  FormGroup,
  Layer,
  Tabs,
  TextInput,
} from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import CloudMonitoring from 'carbon-components-ember/components/icons/cloud-monitoring';
import Dashboard from 'carbon-components-ember/components/icons/dashboard';
import IbmWatsonDiscovery from 'carbon-components-ember/components/icons/ibm-watson-discovery';
import Settings from 'carbon-components-ember/components/icons/settings';

import type { IconComponent } from 'carbon-components-ember/components/icon';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

// The second panel of most of React's stories holds a form.
const withForm = (tabs: TabDef[]) =>
  tabs.map((tab, index) => ({ ...tab, form: index === 1 }));

const ICON_TABS = withPanels([
  { label: 'Dashboard', icon: Dashboard },
  { label: 'Monitoring', icon: CloudMonitoring },
  { label: 'Activity', icon: Activity },
  { label: 'Analyze', icon: IbmWatsonDiscovery },
  { label: 'Settings', icon: Settings, disabled: true },
]);

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const tabs = withForm(ICON_TABS);

<template>
  <Tabs
    @defaultSelectedIndex={{0}}
    @dismissable={{false}}
    @onChange={{onChange}}
    as |TabList TabPanels|
  >
    <TabList
      aria-label="List of tabs"
      @activation="automatic"
      @contained={{true}}
      @scrollDebounceWait={{200}}
      as |Tab|
    >
      {{#each tabs as |tab|}}
        <Tab
          @disabled={{tab.disabled}}
          @renderIcon={{tab.icon}}
          @secondaryLabel={{tab.secondaryLabel}}
        >{{tab.label}}</Tab>
      {{/each}}
    </TabList>
    <TabPanels as |TabPanel|>
      {{#each tabs as |tab|}}
        <TabPanel>
          {{~#if tab.form}}<ValidationForm />{{else}}{{tab.panel}}{{/if~}}
        </TabPanel>
      {{/each}}
    </TabPanels>
  </Tabs>
</template>
```

### Contained With Secondary Labels

`@secondaryLabel` on a `Tab` adds a subtitle below its label. Contained tabs only.

```gts
// As in an example above: ValidationForm.

import {
  Button,
  Checkbox,
  FormGroup,
  Layer,
  Tabs,
  TextInput,
} from 'carbon-components-ember/components';

import type { IconComponent } from 'carbon-components-ember/components/icon';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

// The second panel of most of React's stories holds a form.
const withForm = (tabs: TabDef[]) =>
  tabs.map((tab, index) => ({ ...tab, form: index === 1 }));

const SECONDARY_LABEL_TABS = withPanels([
  { label: 'Engage', secondaryLabel: '(21/25)' },
  { label: 'Analyze', secondaryLabel: '(12/16)' },
  { label: 'Remediate', secondaryLabel: '(0/7)' },
  { label: 'Assets', secondaryLabel: '(4/12)' },
  { label: 'Monitoring', secondaryLabel: '(0/10)', disabled: true },
]);

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const tabs = withForm(SECONDARY_LABEL_TABS);

<template>
  <Tabs
    @defaultSelectedIndex={{0}}
    @dismissable={{false}}
    @onChange={{onChange}}
    as |TabList TabPanels|
  >
    <TabList
      aria-label="List of tabs"
      @activation="automatic"
      @contained={{true}}
      @scrollDebounceWait={{200}}
      as |Tab|
    >
      {{#each tabs as |tab|}}
        <Tab
          @disabled={{tab.disabled}}
          @renderIcon={{tab.icon}}
          @secondaryLabel={{tab.secondaryLabel}}
        >{{tab.label}}</Tab>
      {{/each}}
    </TabList>
    <TabPanels as |TabPanel|>
      {{#each tabs as |tab|}}
        <TabPanel>
          {{~#if tab.form}}<ValidationForm />{{else}}{{tab.panel}}{{/if~}}
        </TabPanel>
      {{/each}}
    </TabPanels>
  </Tabs>
</template>
```

### Contained With Secondary Labels And Icons

Contained tabs that combine `@secondaryLabel` and `@renderIcon`.

```gts
// As in an example above: ValidationForm.

import {
  Button,
  Checkbox,
  FormGroup,
  Layer,
  Tabs,
  TextInput,
} from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import CloudMonitoring from 'carbon-components-ember/components/icons/cloud-monitoring';
import Dashboard from 'carbon-components-ember/components/icons/dashboard';
import IbmWatsonDiscovery from 'carbon-components-ember/components/icons/ibm-watson-discovery';
import Settings from 'carbon-components-ember/components/icons/settings';

import type { IconComponent } from 'carbon-components-ember/components/icon';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

// The second panel of most of React's stories holds a form.
const withForm = (tabs: TabDef[]) =>
  tabs.map((tab, index) => ({ ...tab, form: index === 1 }));

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const tabs = withForm(
  withPanels([
    { label: 'Engage', secondaryLabel: '(21/25)', icon: Dashboard },
    { label: 'Analyze', secondaryLabel: '(12/16)', icon: CloudMonitoring },
    { label: 'Remediate', secondaryLabel: '(0/7)', icon: Activity },
    { label: 'Assets', secondaryLabel: '(4/12)', icon: IbmWatsonDiscovery },
    {
      label: 'Monitoring',
      secondaryLabel: '(0/10)',
      icon: Settings,
      disabled: true,
    },
  ]),
);

<template>
  <Tabs
    @defaultSelectedIndex={{0}}
    @dismissable={{false}}
    @onChange={{onChange}}
    as |TabList TabPanels|
  >
    <TabList
      aria-label="List of tabs"
      @activation="automatic"
      @contained={{true}}
      @scrollDebounceWait={{200}}
      as |Tab|
    >
      {{#each tabs as |tab|}}
        <Tab
          @disabled={{tab.disabled}}
          @renderIcon={{tab.icon}}
          @secondaryLabel={{tab.secondaryLabel}}
        >{{tab.label}}</Tab>
      {{/each}}
    </TabList>
    <TabPanels as |TabPanel|>
      {{#each tabs as |tab|}}
        <TabPanel>
          {{~#if tab.form}}<ValidationForm />{{else}}{{tab.panel}}{{/if~}}
        </TabPanel>
      {{/each}}
    </TabPanels>
  </Tabs>
</template>
```

### Contained Full Width

`@fullWidth` on a contained `TabList` stretches the tabs to fill the available width in equal shares.

```gts
// As in an example above: ValidationForm.

import {
  Button,
  Checkbox,
  FormGroup,
  Layer,
  Tabs,
  TextInput,
} from 'carbon-components-ember/components';

import type { IconComponent } from 'carbon-components-ember/components/icon';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

// The second panel of most of React's stories holds a form.
const withForm = (tabs: TabDef[]) =>
  tabs.map((tab, index) => ({ ...tab, form: index === 1 }));

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const tabs = withForm(
  withPanels([
    { label: 'TLS' },
    { label: 'Origin' },
    { label: 'Rate limiting', disabled: true },
    { label: 'WAF' },
    { label: 'IP Firewall' },
    { label: 'Firewall rules' },
    { label: 'Range' },
    { label: 'Mutual TLS' },
  ]),
);

<template>
  <Tabs
    @defaultSelectedIndex={{0}}
    @dismissable={{false}}
    @onChange={{onChange}}
    as |TabList TabPanels|
  >
    <TabList
      aria-label="List of tabs"
      @activation="automatic"
      @contained={{true}}
      @fullWidth={{true}}
      @scrollDebounceWait={{200}}
      as |Tab|
    >
      {{#each tabs as |tab|}}
        <Tab
          @disabled={{tab.disabled}}
          @renderIcon={{tab.icon}}
          @secondaryLabel={{tab.secondaryLabel}}
        >{{tab.label}}</Tab>
      {{/each}}
    </TabList>
    <TabPanels as |TabPanel|>
      {{#each tabs as |tab|}}
        <TabPanel>
          {{~#if tab.form}}<ValidationForm />{{else}}{{tab.panel}}{{/if~}}
        </TabPanel>
      {{/each}}
    </TabPanels>
  </Tabs>
</template>
```

### Vertical

`TabsVertical` lists the tabs in a column beside the panels, which `TabListVertical` makes as tall as the tallest panel unless `@height` sets the height. The up and down arrow keys move between the tabs, and a label too long for two lines is cut off, with a tooltip showing all of it. Below the md breakpoint the tabs are contained ones above the panels, as `TabList`'s.

```gts
import {
  Button,
  Checkbox,
  Layer,
  RadioButtonGroup,
  Stack,
  TabsVertical,
  TextInput,
} from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <TabsVertical
    @defaultSelectedIndex={{0}}
    @height=""
    @onChange={{onChange}}
    as |TabListVertical TabPanels|
  >
    <TabListVertical
      aria-label="List of tabs"
      @activation="automatic"
      @size="xl"
      as |Tab|
    >
      <Tab>Dashboard</Tab>
      <Tab>Extra long label that will go two lines then truncate when it goes
        beyond the Tab length</Tab>
      <Tab>Activity</Tab>
      <Tab>Analyze</Tab>
      <Tab>Investigate</Tab>
      <Tab>Learn</Tab>
      <Tab @disabled={{true}}>Settings</Tab>
    </TabListVertical>
    <TabPanels as |TabPanel|>
      <TabPanel>Tab Panel 1</TabPanel>
      <TabPanel>
        <Layer>
          <form class="tabs-story__form" aria-label="Details">
            <Stack @gap={{7}}>
              <TextInput @id="one" @labelText="First Name" />
              <TextInput @id="three" @labelText="Middle Initial" />
              <TextInput @id="two" @labelText="Last Name" />
              <RadioButtonGroup
                @legendText="Radio button heading"
                @name="formgroup-default-radio-button-group"
                @defaultSelected="radio-1"
                as |RadioButton|
              >
                <RadioButton
                  @labelText="Option 1"
                  @value="radio-1"
                  @id="radio-1"
                />
                <RadioButton
                  @labelText="Option 2"
                  @value="radio-2"
                  @id="radio-2"
                />
                <RadioButton
                  @labelText="Option 3"
                  @value="radio-3"
                  @id="radio-3"
                />
              </RadioButtonGroup>
              <Checkbox @id="checkbox-label-1" @labelText="Checkbox one" />
              <Checkbox @id="checkbox-label-2" @labelText="Checkbox two" />
              <Button>Submit</Button>
            </Stack>
          </form>
        </Layer>
      </TabPanel>
      <TabPanel>Tab Panel 3</TabPanel>
      <TabPanel>Tab Panel 4</TabPanel>
      <TabPanel>Tab Panel 5</TabPanel>
      <TabPanel>Tab Panel 6</TabPanel>
      <TabPanel>Tab Panel 7</TabPanel>
    </TabPanels>
  </TabsVertical>
</template>
```

### Skeleton

`TabsSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { TabsSkeleton } from 'carbon-components-ember/components';

<template><TabsSkeleton /></template>
```

### Sizes

```gts
import { Tabs } from 'carbon-components-ember/components';

<template>
  <Tabs as |TabList TabPanels|>
    <TabList aria-label="Small tabs" @size="sm" as |Tab|>
      <Tab>Tab Label 1</Tab>
      <Tab>Tab Label 2</Tab>
    </TabList>
    <TabPanels as |TabPanel|>
      <TabPanel>Content 1</TabPanel>
      <TabPanel>Content 2</TabPanel>
    </TabPanels>
  </Tabs>
  <br />
  <Tabs as |TabList TabPanels|>
    <TabList
      aria-label="Large contained tabs"
      @contained={{true}}
      @size="lg"
      as |Tab|
    >
      <Tab>Tab Label 1</Tab>
      <Tab>Tab Label 2</Tab>
    </TabList>
    <TabPanels as |TabPanel|>
      <TabPanel>Content 1</TabPanel>
      <TabPanel>Content 2</TabPanel>
    </TabPanels>
  </Tabs>
</template>
```

### With icons (renderIcon)

```gts
// As in an example above: ValidationForm.

import {
  Button,
  Checkbox,
  FormGroup,
  Layer,
  Tabs,
  TextInput,
} from 'carbon-components-ember/components';
import Star from 'carbon-components-ember/components/icons/star';
import UserAvatar from 'carbon-components-ember/components/icons/user-avatar';

import type { IconComponent } from 'carbon-components-ember/components/icon';

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
  form?: boolean;
};

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const tabs = withPanels([
  { label: 'Tab Label 1', icon: Star },
  { label: 'Tab Label 2', icon: UserAvatar },
]);

<template>
  <Tabs
    @defaultSelectedIndex={{0}}
    @dismissable={{false}}
    @onChange={{onChange}}
    as |TabList TabPanels|
  >
    <TabList
      aria-label="List of tabs"
      @activation="automatic"
      @contained={{false}}
      @scrollDebounceWait={{200}}
      as |Tab|
    >
      {{#each tabs as |tab|}}
        <Tab
          @disabled={{tab.disabled}}
          @renderIcon={{tab.icon}}
          @secondaryLabel={{tab.secondaryLabel}}
        >{{tab.label}}</Tab>
      {{/each}}
    </TabList>
    <TabPanels as |TabPanel|>
      {{#each tabs as |tab|}}
        <TabPanel>
          {{~#if tab.form}}<ValidationForm />{{else}}{{tab.panel}}{{/if~}}
        </TabPanel>
      {{/each}}
    </TabPanels>
  </Tabs>
</template>
```

### Controlled

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Tabs } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const state = trackedObject({ selected: 0 });

const change = ({ selectedIndex }: { selectedIndex: number }) => {
  state.selected = selectedIndex;
  onChange?.({ selectedIndex });
};

<template>
  <Tabs
    @selectedIndex={{state.selected}}
    @onChange={{change}}
    as |TabList TabPanels|
  >
    <TabList aria-label="List of tabs" as |Tab|>
      <Tab>Tab Label 1</Tab>
      <Tab @disabled={{true}}>Tab Label 2</Tab>
      <Tab>Tab Label 4 with a very long long label</Tab>
    </TabList>
    <TabPanels as |TabPanel|>
      <TabPanel>selected: {{state.selected}}</TabPanel>
      <TabPanel>selected: {{state.selected}}</TabPanel>
      <TabPanel>selected: {{state.selected}}</TabPanel>
    </TabPanels>
  </Tabs>
</template>
```

### With Links

Ember-only: `@href` makes each tab a link. In an app, `@route` links a tab to one of the app's routes through the router.

```gts
import { Tabs } from 'carbon-components-ember/components';

<template>
  <Tabs as |TabList TabPanels|>
    <TabList aria-label="List of tabs" as |Tab|>
      <Tab @href="#overview">Overview</Tab>
      <Tab @href="#activity">Activity</Tab>
      <Tab @href="#settings">Settings</Tab>
    </TabList>
    <TabPanels as |TabPanel|>
      <TabPanel>Overview</TabPanel>
      <TabPanel>Activity</TabPanel>
      <TabPanel>Settings</TabPanel>
    </TabPanels>
  </Tabs>
</template>
```

### TabContent

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Button, TabContent } from 'carbon-components-ember/components';

const state = trackedObject({ selected: 'a' });
const isSelected = (value: string) => state.selected === value;

const selectA = () => {
  state.selected = 'a';
};

const selectB = () => {
  state.selected = 'b';
};

<template>
  <Button @kind="secondary" {{on "click" selectA}}>Show A</Button>
  <Button @kind="secondary" {{on "click" selectB}}>Show B</Button>
  <TabContent @selected={{isSelected "a"}}>Content A</TabContent>
  <TabContent @selected={{isSelected "b"}}>Content B</TabContent>
</template>
```
