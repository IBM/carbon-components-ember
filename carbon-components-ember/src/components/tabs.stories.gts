import { trackedObject } from '@ember/reactive/collections';
import { expect, fn, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Button from './button.gts';
import Checkbox from './checkbox.gts';
import FormGroup from './form-group.gts';
import Layer from './layer.gts';
import RadioButtonGroup from './radio-button/radio-button-group.gts';
import Stack from './stack.gts';
import TabContent from './tab-content.gts';
import Tabs from './tabs.gts';
import TabsSkeleton from './tabs-skeleton.gts';
import TabsVertical from './tabs-vertical.gts';
import TextInput from './text-input.gts';
import Activity from './icons/activity.ts';
import Chat from './icons/chat.ts';
import CloudMonitoring from './icons/cloud-monitoring.ts';
import Dashboard from './icons/dashboard.ts';
import IbmWatsonDiscovery from './icons/ibm-watson-discovery.ts';
import Notification from './icons/notification.ts';
import Settings from './icons/settings.ts';
import Star from './icons/star.ts';
import UserAvatar from './icons/user-avatar.ts';
import guide from './tabs.guide.md?raw';

import '#storybook/styles/tabs.css';

import type { TabsSignature } from './tabs.gts';
import type { TabsVerticalSignature } from './tabs-vertical.gts';
import type { IconTabSignature } from './tabs/icon-tab.gts';
import type { TabListSignature } from './tabs/tab-list.gts';
import type { TabListVerticalSignature } from './tabs/tab-list-vertical.gts';
import type { IconComponent } from './icon.gts';

// Parity gap with Carbon React's Tabs stories: in right-to-left, ArrowLeft
// moves to the next tab (React keeps ArrowRight), as the ARIA tabs pattern
// recommends.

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

// The second panel of most of React's stories holds a form.
const withForm = (tabs: TabDef[]) =>
  tabs.map((tab, index) => ({ ...tab, form: index === 1 }));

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

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/Tabs',
  component: Tabs,
  parameters: {
    guide,
    docs: {
      description: {
        component:
          "`Tabs` holds the selection and yields `TabList` and `TabPanels`, as Carbon React's composed API. `TabList` yields a `Tab` for each tab, and an `IconTab` for a tab shown as an icon; `TabPanels` yields a `TabPanel` for each panel, and the nth tab controls the nth panel. The selection is uncontrolled (`@defaultSelectedIndex`) or controlled with `@selectedIndex` and `@onChange`. A `Tab` with `@href`, or `@route` (plus `@models` and `@query`), is a link, as Carbon React's `as` given a router `Link`: clicking it selects the tab and follows the link. `TabsVertical` takes the same selection args and yields `TabListVertical` and `TabPanels`, with the tabs in a column beside the panels from the md breakpoint up.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/tabs.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/tabs/usage) | [Accessibility](https://www.carbondesignsystem.com/components/tabs/accessibility)",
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
    // IconTab requires a label; only the icon stories show this control.
    iconTabLabel: 'New Notifications',
  },
  argTypes: {
    activation: { control: 'select', options: ['automatic', 'manual'] },
    size: { control: 'select', options: ['sm', 'md', 'lg'] },
    iconTabLabel: { table: { disable: true } },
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
          <TabPanel>
            {{~#if tab.form}}<ValidationForm />{{else}}{{tab.panel}}{{/if~}}
          </TabPanel>
        {{/each}}
      </TabPanels>
    </Tabs>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`Tabs` yields `TabList` and `TabPanels`. Each `Tab` in the list controls the panel at the same position, and the arrow keys move between tabs and select them.',
      },
    },
  },
});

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

// Carbon React renders a dismissable tab's close button, and an IconTab's
// tooltip, next to the tab inside role="tablist" (checked by the DOM-parity
// tests). Axe reports the ones exposed to assistive technology, the selected
// tab's close button and an open tooltip, as a tablist owning a non-tab
// (aria-required-children). Kept for parity: only that rule is off.
const TABLIST_A11Y = {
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
  parameters: {
    ...TABLIST_A11Y,
    docs: {
      description: {
        story:
          "`@dismissable` adds a close button to each tab. `@onTabCloseRequest` receives the closed tab's index, and the story removes it from its list and keeps the selection on the same tab. A disabled tab can't be closed.",
      },
    },
  },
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
  parameters: TABLIST_A11Y,
  args: {
    contained: true,
    onTabCloseRequest: fn(),
  },
  render: dismissableRender(DISMISSABLE_TABS),
});

export const DismissableWithIcons = meta.story({
  parameters: {
    ...TABLIST_A11Y,
    docs: {
      description: {
        story: 'Dismissable tabs with `@renderIcon` on each `Tab`.',
      },
    },
  },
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
  parameters: {
    docs: {
      description: {
        story:
          '`@renderIcon` on a `Tab` shows an icon beside its label. This story uses `@activation="manual"`.',
      },
    },
  },
  args: {
    tabs: withForm(ICON_TABS),
    activation: 'manual',
  },
});

// With manual activation the arrow keys only move focus; Enter or Space
// selects the focused tab.
export const Manual = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@activation="manual"` on `TabList`: the arrow keys only move focus, and Enter or Space selects the focused tab.',
      },
    },
  },
  args: {
    tabs: withForm(ALL_TABS),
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

// IconTab's controls, which React's icon stories share.
const ICON_STORY_ARGS = {
  badgeIndicator: false,
  defaultOpen: false,
  iconTabClassName: '',
  iconTabDisabled: false,
};

const ICON_STORY_ARG_TYPES = {
  badgeIndicator: { control: 'boolean' },
  defaultOpen: { control: 'boolean' },
  enterDelayMs: { control: 'number' },
  iconTabClassName: { name: 'className', control: 'text' },
  iconTabDisabled: { name: 'disabled', control: 'boolean' },
  iconTabLabel: { name: 'label', control: 'text', table: { disable: false } },
  leaveDelayMs: { control: 'number' },
} as const;

const ICON_STORY_CONTROLS = [
  'badgeIndicator',
  'defaultOpen',
  'enterDelayMs',
  'className',
  'disabled',
  'label',
  'leaveDelayMs',
];

export const Icon20Only = meta.story({
  parameters: {
    ...TABLIST_A11Y,
    controls: { include: ICON_STORY_CONTROLS },
    docs: {
      description: {
        story:
          'With `@iconSize="lg"`, `TabList` sizes its `IconTab`s for 20px icons. Give each icon `@size={{20}}`.',
      },
    },
  },
  args: ICON_STORY_ARGS,
  argTypes: ICON_STORY_ARG_TYPES,
  render: (args: StoryArgs) => <template>
    <Tabs as |TabList TabPanels|>
      <TabList aria-label="List of tabs" @iconSize="lg" as |Tab IconTab|>
        <IconTab @label="Analyze" @disabled={{true}}>
          <IbmWatsonDiscovery @size={{20}} @ariaLabel="Analyze" />
        </IconTab>
        <IconTab @label="Activity">
          <Activity @size={{20}} @ariaLabel="Activity" />
        </IconTab>
        <IconTab
          class={{args.iconTabClassName}}
          @badgeIndicator={{args.badgeIndicator}}
          @defaultOpen={{args.defaultOpen}}
          @disabled={{args.iconTabDisabled}}
          @enterDelayMs={{args.enterDelayMs}}
          @label={{args.iconTabLabel}}
          @leaveDelayMs={{args.leaveDelayMs}}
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
  </template>,
});

export const IconOnly = meta.story({
  parameters: {
    ...TABLIST_A11Y,
    controls: { include: [...ICON_STORY_CONTROLS, 'size'] },
    docs: {
      description: {
        story:
          "`IconTab` is a tab shown as an icon, its block. Its `@label` names the tab and shows in a tooltip, as in `IconButton`. `TabList`'s `@iconSize` sizes the tabs for the icons: `default` for 16px ones, `lg` for 20px ones. `@badgeIndicator` shows a dot on the tab.",
      },
    },
  },
  args: { ...ICON_STORY_ARGS, size: 'md' },
  argTypes: {
    ...ICON_STORY_ARG_TYPES,
    size: { control: 'select', options: ['sm', 'md'] },
  },
  render: (args: StoryArgs) => <template>
    <Tabs as |TabList TabPanels|>
      <TabList
        aria-label="List of tabs"
        @iconSize="default"
        @size={{args.size}}
        as |Tab IconTab|
      >
        <IconTab @label="Analyze" @disabled={{true}}>
          <IbmWatsonDiscovery @ariaLabel="Analyze" />
        </IconTab>
        <IconTab @label="Activity">
          <Activity @ariaLabel="Activity" />
        </IconTab>
        <IconTab
          class={{args.iconTabClassName}}
          @badgeIndicator={{args.badgeIndicator}}
          @defaultOpen={{args.defaultOpen}}
          @disabled={{args.iconTabDisabled}}
          @enterDelayMs={{args.enterDelayMs}}
          @label={{args.iconTabLabel}}
          @leaveDelayMs={{args.leaveDelayMs}}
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
  </template>,
});

IconOnly.test(
  'names each tab by its label and shows it on focus',
  async ({ canvas, userEvent }) => {
    const activity = await canvas.findByRole('tab', { name: 'Activity' });

    await expect(activity).toHaveAttribute('aria-selected', 'true');
    await userEvent.keyboard('{Tab}');
    await expect(activity).toHaveFocus();
    await expect(
      await canvas.findByRole('tooltip', { name: 'Activity' }),
    ).toBeVisible();
    await userEvent.keyboard('{ArrowRight}');
    await expect(
      canvas.getByRole('tab', { name: 'New Notifications' }),
    ).toHaveAttribute('aria-selected', 'true');
  },
);

export const Contained = meta.story({
  parameters: {
    docs: {
      description: {
        story: '`@contained` on `TabList` renders contained tabs.',
      },
    },
  },
  args: {
    tabs: withForm(ALL_TABS),
    contained: true,
  },
});

export const ContainedWithIcons = meta.story({
  parameters: {
    docs: {
      description: {
        story: 'Contained tabs with `@renderIcon` on each `Tab`.',
      },
    },
  },
  args: {
    tabs: withForm(ICON_TABS),
    contained: true,
  },
});

// `@secondaryLabel` (contained only) adds a subtitle to the tab.
export const ContainedWithSecondaryLabels = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@secondaryLabel` on a `Tab` adds a subtitle below its label. Contained tabs only.',
      },
    },
  },
  args: {
    tabs: withForm(SECONDARY_LABEL_TABS),
    contained: true,
  },
});

export const ContainedWithSecondaryLabelsAndIcons = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Contained tabs that combine `@secondaryLabel` and `@renderIcon`.',
      },
    },
  },
  args: {
    contained: true,
    tabs: withForm(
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
    ),
  },
});

// `@fullWidth` (contained only) stretches the tabs to fill the available
// width in equal shares.
export const ContainedFullWidth = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@fullWidth` on a contained `TabList` stretches the tabs to fill the available width in equal shares.',
      },
    },
  },
  args: {
    contained: true,
    fullWidth: true,
    tabs: withForm(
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
    ),
  },
});

export const Vertical = meta.story({
  parameters: {
    controls: {
      include: [
        'activation',
        'ariaLabel',
        'className',
        'defaultSelectedIndex',
        'height',
        'onChange',
        'scrollIntoView',
        'selectedIndex',
        'size',
      ],
    },
    docs: {
      description: {
        story:
          "`TabsVertical` lists the tabs in a column beside the panels, which `TabListVertical` makes as tall as the tallest panel unless `@height` sets the height. The up and down arrow keys move between the tabs, and a label too long for two lines is cut off, with a tooltip showing all of it. Below the md breakpoint the tabs are contained ones above the panels, as `TabList`'s.",
      },
    },
  },
  args: {
    defaultSelectedIndex: 0,
    height: '',
    verticalSize: 'xl',
  },
  argTypes: {
    size: { table: { disable: true } },
    verticalSize: {
      name: 'size',
      control: 'select',
      options: ['sm', 'md', 'lg', 'xl'],
    },
  },
  render: (args: StoryArgs) => <template>
    <TabsVertical
      @defaultSelectedIndex={{args.defaultSelectedIndex}}
      @height={{args.height}}
      @onChange={{args.onChange}}
      @selectedIndex={{args.selectedIndex}}
      as |TabListVertical TabPanels|
    >
      <TabListVertical
        aria-label={{args.ariaLabel}}
        @activation={{args.activation}}
        @className={{args.className}}
        @scrollIntoView={{args.scrollIntoView}}
        @size={{args.verticalSize}}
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
  </template>,
});

Vertical.test(
  'the arrow keys move up and down the tabs',
  async ({ canvas, userEvent, args }) => {
    const dashboard = await canvas.findByRole('tab', { name: 'Dashboard' });

    await userEvent.click(dashboard);
    await userEvent.keyboard('{ArrowDown}');
    const long = canvas.getByRole('tab', {
      name: /^Extra long label/,
    });

    await expect(long).toHaveFocus();
    await expect(long).toHaveAttribute('aria-selected', 'true');
    await expect(args.onChange).toHaveBeenCalledWith({ selectedIndex: 1 });
    await userEvent.keyboard('{ArrowUp}{ArrowUp}');
    await expect(canvas.getByRole('tab', { name: 'Learn' })).toHaveFocus();
  },
);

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
