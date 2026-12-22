import { expect, fn as spy, within } from 'storybook/test';

import preview from '#storybook/preview.ts';
import ComboButton from './combo-button.gts';
import MenuItemDivider from './menu/menu-item-divider.gts';
import CopyFile from './icons/copy-file.ts';
import Export from './icons/export.ts';

import '#storybook/styles/combo-button.css';

import type { ComboButtonSignature } from './combo-button.gts';
import type { MenuItemSignature } from './menu/menu-item.gts';

// Mirrors Carbon React's ComboButton stories. Parity gaps: none.

type StoryArgs = ComboButtonSignature['Args'] & {
  onItemClick: NonNullable<MenuItemSignature['Args']['onClick']>;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/ComboButton',
  component: ComboButton,
  parameters: {
    layout: 'centered',
    docs: {
      description: {
        component:
          'A primary action with a menu of additional actions. `@label` is the primary action, and `@onClick` gets its clicks. The block lists the other actions with the `MenuItem`, `MenuItemSelectable` and `MenuItemRadioGroup` it yields, as Menu does (`<ComboButton @label="Save" as |MenuItem|>`); separate them with `MenuItemDivider`, which you import. `@menuAlignment` places the menu against the ComboButton (`bottom` by default, as wide as it when it opens straight above or below), and `@tooltipAlignment` places the menu trigger\'s tooltip.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/combo-button.gts)',
      },
    },
  },
  args: {
    disabled: false,
    label: 'Primary action',
    menuAlignment: 'bottom',
    size: 'lg',
    tooltipAlignment: 'top',
    onClick: spy(),
    onItemClick: spy(),
  },
  argTypes: {
    menuAlignment: {
      control: 'select',
      options: [
        'top',
        'top-start',
        'top-end',
        'bottom',
        'bottom-start',
        'bottom-end',
      ],
    },
    size: { control: 'radio', options: ['xs', 'sm', 'md', 'lg'] },
    tooltipAlignment: {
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
    translateWithId: { control: false },
    onItemClick: { table: { category: 'story controls' } },
  },
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`ComboButton` pairs a primary action with a menu of secondary ones. `@label` and `@onClick` are the primary action, and the `MenuItem`s it yields are the others.',
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <ComboButton
      @label={{args.label}}
      @disabled={{args.disabled}}
      @menuAlignment={{args.menuAlignment}}
      @size={{args.size}}
      @tooltipAlignment={{args.tooltipAlignment}}
      @onClick={{args.onClick}}
      as |MenuItem|
    >
      <MenuItem
        @label="Second action with a long label description"
        @onClick={{args.onItemClick}}
      />
      <MenuItem @label="Third action" @onClick={{args.onItemClick}} />
      <MenuItem
        @label="Fourth action"
        @disabled={{true}}
        @onClick={{args.onItemClick}}
      />
      <MenuItemDivider />
      <MenuItem
        @label="Danger action"
        @kind="danger"
        @onClick={{args.onItemClick}}
      />
    </ComboButton>
  </template>,
});

Default.test(
  'runs the primary action, and the others from its menu',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(
      canvas.getByRole('button', { name: 'Primary action' }),
    );
    await expect(args.onClick).toHaveBeenCalledOnce();

    await userEvent.click(
      canvas.getByRole('button', { name: 'Additional actions' }),
    );
    // The menu renders outside the story, in the page's layer root.
    const menu = await within(document.body).findByRole('menu', {
      name: 'Additional actions',
    });

    await userEvent.click(
      menu.querySelector<HTMLElement>('[role="menuitem"]')!,
    );
    await expect(args.onItemClick).toHaveBeenCalledOnce();
  },
);

export const ExperimentalAutoAlign = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'The menu is positioned with Floating UI and flips above the button when there is no room below. The button sits near the bottom of a large scrolling area, so open it to see the flip.',
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <div class="combo-button-story__auto-align">
      <div class="combo-button-story__auto-align-anchor">
        <ComboButton
          @label={{args.label}}
          @disabled={{args.disabled}}
          @menuAlignment={{args.menuAlignment}}
          @size={{args.size}}
          @tooltipAlignment={{args.tooltipAlignment}}
          @onClick={{args.onClick}}
          as |MenuItem|
        >
          <MenuItem @label="Second action with a long label description" />
          <MenuItem @label="Third action" />
          <MenuItem @label="Fourth action" @disabled={{true}} />
        </ComboButton>
      </div>
    </div>
  </template>,
});

export const WithDanger = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `MenuItem` with `@kind="danger"` marks a destructive action, set apart by a `MenuItemDivider`.',
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <ComboButton
      @label={{args.label}}
      @disabled={{args.disabled}}
      @menuAlignment={{args.menuAlignment}}
      @size={{args.size}}
      @tooltipAlignment={{args.tooltipAlignment}}
      @onClick={{args.onClick}}
      as |MenuItem|
    >
      <MenuItem @label="Second action with a long label description" />
      <MenuItem @label="Third action" />
      <MenuItem @label="Fourth action" />
      <MenuItemDivider />
      <MenuItem @label="Danger action" @kind="danger" />
    </ComboButton>
  </template>,
});

export const WithIcons = meta.story({
  parameters: {
    docs: {
      description: {
        story: '`@renderIcon` on a `MenuItem` shows an icon beside its label.',
      },
    },
  },
  args: { label: 'Save record' },
  render: (args: StoryArgs) => <template>
    <ComboButton
      @label={{args.label}}
      @disabled={{args.disabled}}
      @menuAlignment={{args.menuAlignment}}
      @size={{args.size}}
      @tooltipAlignment={{args.tooltipAlignment}}
      @onClick={{args.onClick}}
      as |MenuItem|
    >
      <MenuItem @label="Save as a copy" @renderIcon={{CopyFile}} />
      <MenuItem @label="Export" @renderIcon={{Export}} />
    </ComboButton>
  </template>,
});
