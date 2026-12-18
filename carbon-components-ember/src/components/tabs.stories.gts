import { trackedObject } from '@ember/reactive/collections';
import { expect, fn, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Button from './button.gts';
import TabContent from './tab-content.gts';
import Tabs from './tabs.gts';
import TabsSkeleton from './tabs-skeleton.gts';
import Activity from './icons/activity.ts';
import CloudMonitoring from './icons/cloud-monitoring.ts';
import Dashboard from './icons/dashboard.ts';
import IbmWatsonDiscovery from './icons/ibm-watson-discovery.ts';
import Settings from './icons/settings.ts';
import Star from './icons/star.ts';
import UserAvatar from './icons/user-avatar.ts';

import '#storybook/styles/tabs.css';

import type { TabsSignature } from './tabs.gts';
import type { TabListSignature } from './tabs/tab-list.gts';
import type { IconComponent } from './icon.gts';

// Parity gaps with Carbon React's Tabs stories:
// - `IconOnly` / `Icon20Only` (+ their visual snapshots): no IconTab and no
//   TabList `iconSize` (#1279).
// - `Vertical`: no TabsVertical / TabListVertical (#1280).
// - No TabList `left/rightOverflowButtonProps`.
// - In right-to-left, ArrowLeft moves to the next tab (React keeps
//   ArrowRight), as the ARIA tabs pattern recommends.
// - No story for React's `scrollDebounceWait` / `scrollIntoView` controls
//   beyond the Default story's.

type TabDef = {
  label: string;
  panel: string;
  disabled?: boolean;
  icon?: IconComponent;
  secondaryLabel?: string;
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
  > & { ariaLabel?: string; tabs: TabDef[] };

// Gives each tab the panel text React's stories use: "Tab Panel 1", ...
const withPanels = (defs: Omit<TabDef, 'panel'>[]): TabDef[] =>
  defs.map((def, index) => ({ ...def, panel: `Tab Panel ${index + 1}` }));

const DEFAULT_TABS = withPanels([
  { label: 'Dashboard' },
  { label: 'Monitoring' },
  { label: 'Activity' },
  { label: 'Settings' },
]);

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/Tabs',
  component: Tabs,
  parameters: {
    docs: {
      description: {
        component:
          "`Tabs` holds the selection and yields `TabList` and `TabPanels`, as Carbon React's composed API. `TabList` yields a `Tab` for each tab, `TabPanels` a `TabPanel` for each panel, and the nth tab controls the nth panel. The selection is uncontrolled (`@defaultSelectedIndex`) or controlled with `@selectedIndex` and `@onChange`. A `Tab` with `@href`, or `@route` (plus `@models` and `@query`), is a link, as Carbon React's `as` given a router `Link`: clicking it selects the tab and follows the link.",
      },
    },
  },
  args: {
    ariaLabel: 'List of tabs',
    tabs: DEFAULT_TABS,
    defaultSelectedIndex: 0,
    contained: false,
    dismissable: false,
    activation: 'automatic',
    scrollDebounceWait: 200,
    onChange: fn(),
  },
  argTypes: {
    activation: { control: 'select', options: ['automatic', 'manual'] },
    size: { control: 'select', options: ['sm', 'md', 'lg'] },
  },
  render: (args: StoryArgs) => <template>
    <Tabs
      @defaultSelectedIndex={{args.defaultSelectedIndex}}
      @selectedIndex={{args.selectedIndex}}
      @dismissable={{args.dismissable}}
      @onChange={{args.onChange}}
      @onTabCloseRequest={{args.onTabCloseRequest}}
      as |TabList TabPanels|
    >
      <TabList
        aria-label={{args.ariaLabel}}
        @activation={{args.activation}}
        @contained={{args.contained}}
        @fullWidth={{args.fullWidth}}
        @size={{args.size}}
        @scrollDebounceWait={{args.scrollDebounceWait}}
        @scrollIntoView={{args.scrollIntoView}}
        as |Tab|
      >
        {{#each args.tabs as |tab|}}
          <Tab
            @disabled={{tab.disabled}}
            @renderIcon={{tab.icon}}
            @secondaryLabel={{tab.secondaryLabel}}
          >{{tab.label}}</Tab>
        {{/each}}
      </TabList>
      <TabPanels as |TabPanel|>
        {{#each args.tabs as |tab|}}
          <TabPanel>{{tab.panel}}</TabPanel>
        {{/each}}
      </TabPanels>
    </Tabs>
  </template>,
});

export const Default = meta.story();

Default.test(
  'selects a tab on click and shows its panel',
  async ({ canvas, userEvent, args }) => {
    // Tabs register with Tabs after they render, so wait for them.
    await expect(await canvas.findByRole('tabpanel')).toHaveTextContent(
      'Tab Panel 1',
    );
    await userEvent.click(canvas.getByRole('tab', { name: 'Monitoring' }));
    await expect(args.onChange).toHaveBeenCalledWith({ selectedIndex: 1 });
    await expect(
      canvas.getByRole('tab', { name: 'Monitoring' }),
    ).toHaveAttribute('aria-selected', 'true');
    await expect(canvas.getByRole('tabpanel')).toHaveTextContent('Tab Panel 2');
  },
);

Default.test(
  'arrow keys move the selection (automatic activation)',
  async ({ canvas, userEvent }) => {
    await userEvent.click(
      await canvas.findByRole('tab', { name: 'Dashboard' }),
    );
    await userEvent.keyboard('{ArrowRight}');
    await expect(
      canvas.getByRole('tab', { name: 'Monitoring' }),
    ).toHaveAttribute('aria-selected', 'true');
  },
);

const ALL_TABS = withPanels([
  { label: 'Dashboard' },
  { label: 'Monitoring' },
  { label: 'Activity' },
  { label: 'Analyze' },
  { label: 'Settings', disabled: true },
]);

const ICON_TABS = withPanels([
  { label: 'Dashboard', icon: Dashboard },
  { label: 'Monitoring', icon: CloudMonitoring },
  { label: 'Activity', icon: Activity },
  { label: 'Analyze', icon: IbmWatsonDiscovery },
  { label: 'Settings', icon: Settings, disabled: true },
]);

const SECONDARY_LABEL_TABS = withPanels([
  { label: 'Engage', secondaryLabel: '(21/25)' },
  { label: 'Analyze', secondaryLabel: '(12/16)' },
  { label: 'Remediate', secondaryLabel: '(0/7)' },
  { label: 'Assets', secondaryLabel: '(4/12)' },
  { label: 'Monitoring', secondaryLabel: '(0/10)', disabled: true },
]);

// Tabs renders each tab's close button next to it inside role="tablist",
// as @carbon/react does (checked by the DOM-parity tests). The selected
// dismissable tab's close button is exposed to assistive technology there,
// which axe reports as a tablist owning a non-tab (aria-required-children).
// That's Carbon React's own markup, kept for parity: only that rule is off.
const DISMISSABLE_A11Y = {
  a11y: {
    config: { rules: [{ id: 'aria-required-children', enabled: false }] },
  },
};

// Removing a tab is up to the consumer, as in Carbon React's story:
// `@onTabCloseRequest` receives the closed tab's index, and the story filters
// it out of its list and keeps the selection on the same tab.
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

export const Dismissable = meta.story({
  parameters: DISMISSABLE_A11Y,
  args: {
    onTabCloseRequest: fn(),
  },
  render: dismissableRender(DISMISSABLE_TABS),
});

Dismissable.test(
  'closing a tab removes it',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(await canvas.findByTitle('Remove Monitoring tab'));
    await expect(args.onTabCloseRequest).toHaveBeenCalledWith(1);
    await waitFor(() =>
      expect(canvas.queryByRole('tab', { name: 'Monitoring' })).toBeNull(),
    );
    await userEvent.click(canvas.getByRole('button', { name: 'Reset' }));
    await expect(
      await canvas.findByRole('tab', { name: 'Monitoring' }),
    ).toBeInTheDocument();
  },
);

Dismissable.test(
  'Delete closes the focused tab',
  async ({ canvas, userEvent, args }) => {
    const tab = await canvas.findByRole('tab', { name: 'Monitoring' });

    tab.focus();
    await userEvent.keyboard('{Delete}');
    await expect(args.onTabCloseRequest).toHaveBeenCalledWith(1);
    await userEvent.click(canvas.getByRole('button', { name: 'Reset' }));
  },
);

export const DismissableContained = meta.story({
  parameters: DISMISSABLE_A11Y,
  args: {
    contained: true,
    onTabCloseRequest: fn(),
  },
  render: dismissableRender(DISMISSABLE_TABS),
});

export const DismissableWithIcons = meta.story({
  parameters: DISMISSABLE_A11Y,
  args: {
    onTabCloseRequest: fn(),
  },
  render: dismissableRender(
    withPanels([
      { label: 'Dashboard', icon: Dashboard },
      { label: 'Monitoring', icon: CloudMonitoring },
      { label: 'Activity', icon: Activity },
      { label: 'Settings', icon: Settings, disabled: true },
    ]),
  ),
});

export const WithIcons = meta.story({
  args: {
    tabs: ICON_TABS,
    activation: 'manual',
  },
});

// With manual activation the arrow keys only move focus; Enter or Space
// selects the focused tab.
export const Manual = meta.story({
  args: {
    tabs: ALL_TABS,
    activation: 'manual',
  },
});

Manual.test(
  'arrow keys move focus but Enter selects',
  async ({ canvas, userEvent }) => {
    await userEvent.click(
      await canvas.findByRole('tab', { name: 'Dashboard' }),
    );
    await userEvent.keyboard('{ArrowRight}');
    const monitoring = canvas.getByRole('tab', { name: 'Monitoring' });

    await expect(monitoring).toHaveFocus();
    await expect(monitoring).toHaveAttribute('aria-selected', 'false');
    await userEvent.keyboard('{Enter}');
    await expect(monitoring).toHaveAttribute('aria-selected', 'true');
  },
);

export const Contained = meta.story({
  args: {
    tabs: ALL_TABS,
    contained: true,
  },
});

export const ContainedWithIcons = meta.story({
  args: {
    tabs: ICON_TABS,
    contained: true,
  },
});

// `@secondaryLabel` (contained only) adds a subtitle to the tab.
export const ContainedWithSecondaryLabels = meta.story({
  args: {
    tabs: SECONDARY_LABEL_TABS,
    contained: true,
  },
});

export const ContainedWithSecondaryLabelsAndIcons = meta.story({
  args: {
    contained: true,
    tabs: withPanels([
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
  },
});

// `@fullWidth` (contained only) stretches the tabs to fill the available
// width in equal shares.
export const ContainedFullWidth = meta.story({
  args: {
    contained: true,
    fullWidth: true,
    tabs: withPanels([
      { label: 'TLS' },
      { label: 'Origin' },
      { label: 'Rate limiting', disabled: true },
      { label: 'WAF' },
      { label: 'IP Firewall' },
      { label: 'Firewall rules' },
      { label: 'Range' },
      { label: 'Mutual TLS' },
    ]),
  },
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`TabsSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.',
      },
    },
  },
  render: () => <template><TabsSkeleton /></template>,
});

// `@size` accepts `sm` and `md` for line tabs; `lg` only takes effect when
// `@contained` is set.
export const Sizes = meta.story({
  render: () => <template>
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
  </template>,
});

export const WithRenderIcon = meta.story({
  name: 'With icons (renderIcon)',
  args: {
    tabs: withPanels([
      { label: 'Tab Label 1', icon: Star },
      { label: 'Tab Label 2', icon: UserAvatar },
    ]),
  },
});

// Controlled: the selected index lives in local state, passed back as
// `@selectedIndex` and updated from `@onChange`.
export const Controlled = meta.story({
  render: (args: StoryArgs) => {
    const state = trackedObject({ selected: 0 });

    const change = ({ selectedIndex }: { selectedIndex: number }) => {
      state.selected = selectedIndex;
      args.onChange?.({ selectedIndex });
    };

    return <template>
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
    </template>;
  },
});

Controlled.test(
  'reports the selection and follows @selectedIndex',
  async ({ canvas, userEvent, args }) => {
    const tab = await canvas.findByRole('tab', {
      name: 'Tab Label 4 with a very long long label',
    });

    await userEvent.click(tab);
    await expect(args.onChange).toHaveBeenCalledWith({ selectedIndex: 2 });
    await expect(canvas.getByRole('tabpanel')).toHaveTextContent('selected: 2');
  },
);

export const WithLinks = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "Ember-only: `@href` makes each tab a link. In an app, `@route` links a tab to one of the app's routes through the router.",
      },
    },
  },
  render: () => <template>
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
  </template>,
});

// `TabContent` is a standalone panel for when tab selection is managed
// outside of `Tabs`, such as a custom tab list.
export const StandaloneTabContent = meta.story({
  name: 'TabContent',
  render: () => {
    const state = trackedObject({ selected: 'a' });
    const isSelected = (value: string) => state.selected === value;

    const selectA = () => {
      state.selected = 'a';
    };

    const selectB = () => {
      state.selected = 'b';
    };

    return <template>
      <Button @kind="secondary" {{on "click" selectA}}>Show A</Button>
      <Button @kind="secondary" {{on "click" selectB}}>Show B</Button>
      <TabContent @selected={{isSelected "a"}}>Content A</TabContent>
      <TabContent @selected={{isSelected "b"}}>Content B</TabContent>
    </template>;
  },
});

StandaloneTabContent.test(
  'shows only the selected content',
  async ({ canvas, userEvent }) => {
    await expect(canvas.getByText('Content A')).toBeVisible();
    await expect(canvas.queryByText('Content B')).not.toBeVisible();
    await userEvent.click(canvas.getByRole('button', { name: 'Show B' }));
    await expect(canvas.getByText('Content B')).toBeVisible();
    await expect(canvas.queryByText('Content A')).not.toBeVisible();
  },
);
