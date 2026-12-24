import { expect, fn as spy } from 'storybook/test';

import { skipLabelInName } from '#storybook/a11y.ts';
import preview from '#storybook/preview.ts';
import IconButton, { IconButtonKinds } from './icon-button.gts';
import Edit from './icons/edit.ts';
import Notification from './icons/notification.ts';
import guide from './icon-button.guide.md?raw';

import '#storybook/styles/icon-button.css';

import type { IconButtonSignature } from './icon-button.gts';

type StoryArgs = IconButtonSignature['Args'] & {
  /** Story-only: called on click, through `{{on "click"}}`. */
  onClick: () => void;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/IconButton',
  component: IconButton,
  parameters: {
    guide,
    layout: 'centered',
    docs: {
      description: {
        component:
          'An icon button shows only its icon, in a tooltip that names it with `@label`. Put the icon in its block, and handle clicks with `{{on "click"}}`. `@align` places the tooltip. Button renders one with `@hasIconOnly`.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/icon-button.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/button/usage)',
      },
    },
  },
  argTypes: {
    align: {
      control: 'select',
      options: [
        'top',
        'top-start',
        'top-end',
        'bottom',
        'bottom-start',
        'bottom-end',
        'left',
        'left-start',
        'left-end',
        'right',
        'right-start',
        'right-end',
      ],
    },
    kind: { control: 'select', options: IconButtonKinds },
    size: { control: 'select', options: ['xs', 'sm', 'md', 'lg'] },
    enterDelayMs: { control: { type: 'number', min: 0 } },
    leaveDelayMs: { control: { type: 'number', min: 0 } },
  },
  args: {
    align: 'bottom',
    closeOnActivation: true,
    disabled: false,
    dropShadow: false,
    enterDelayMs: 100,
    highContrast: true,
    isSelected: false,
    leaveDelayMs: 100,
    size: 'lg',
    onClick: spy(),
  },
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`IconButton` is a button with only an icon, which goes in its block. `@label` is the text of its tooltip and its accessible name, and `@align` sets where the tooltip sits.',
      },
    },
  },
  args: {
    defaultOpen: true,
    label: 'Custom label',
    kind: 'primary',
  },
  render: (args) => <template>
    <div class="icon-button-story__frame">
      <IconButton
        @align={{args.align}}
        @autoAlign={{args.autoAlign}}
        @closeOnActivation={{args.closeOnActivation}}
        @defaultOpen={{args.defaultOpen}}
        @disabled={{args.disabled}}
        @dropShadow={{args.dropShadow}}
        @enterDelayMs={{args.enterDelayMs}}
        @highContrast={{args.highContrast}}
        @isSelected={{args.isSelected}}
        @kind={{args.kind}}
        @label={{args.label}}
        @leaveDelayMs={{args.leaveDelayMs}}
        @size={{args.size}}
        {{on "click" args.onClick}}
      ><Edit /></IconButton>
    </div>
  </template>,
});

Default.test('is named by its label', async ({ canvas, userEvent, args }) => {
  await userEvent.click(canvas.getByRole('button', { name: 'Custom label' }));
  await expect(args.onClick).toHaveBeenCalledOnce();
});

export const withBadgeIndicator = meta.story({
  args: {
    autoAlign: true,
    badgeCount: 4,
    label: 'Notifications',
  },
  argTypes: {
    kind: { control: false },
    size: { control: false },
  },
  parameters: {
    // As Carbon React's: the badge's count shows in the button its label names.
    a11y: skipLabelInName,
    docs: {
      description: {
        story:
          '**Experimental:** `@badgeCount` shows a badge on a ghost button of size `lg`: a dot for `0`, the count above it, which describes the button.',
      },
    },
  },
  render: (args) => <template>
    <div class="icon-button-story__frame">
      <IconButton
        @align={{args.align}}
        @autoAlign={{args.autoAlign}}
        @badgeCount={{args.badgeCount}}
        @closeOnActivation={{args.closeOnActivation}}
        @disabled={{args.disabled}}
        @dropShadow={{args.dropShadow}}
        @enterDelayMs={{args.enterDelayMs}}
        @highContrast={{args.highContrast}}
        @isSelected={{args.isSelected}}
        @kind="ghost"
        @label={{args.label}}
        @leaveDelayMs={{args.leaveDelayMs}}
        @size="lg"
        {{on "click" args.onClick}}
      ><Notification /></IconButton>
    </div>
  </template>,
});

withBadgeIndicator.test(
  'is described by its badge count',
  async ({ canvas }) => {
    await expect(
      canvas.getByRole('button', { name: 'Notifications' }),
    ).toHaveAccessibleDescription('4');
  },
);
