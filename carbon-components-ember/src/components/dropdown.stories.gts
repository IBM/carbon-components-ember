import { trackedObject } from '@ember/reactive/collections';
import { RenderStory } from 'ember-storybook';
import { expect, fn, waitFor } from 'storybook/test';

import { withLayer } from '#storybook/decorators.gts';
import { ExplainedLabel } from '#storybook/fixtures/ai-label.gts';
import preview from '#storybook/preview.ts';
import Dropdown from './dropdown.gts';
import DropdownSkeleton from './dropdown-skeleton.gts';

import '#storybook/styles/dropdown.css';
import { listBoxSizes } from './-private/list-box/list-box.gts';

import type { DropdownSignature } from './dropdown.gts';

// Carbon React parity gaps (Components/Dropdown):
// - No `downshiftProps`, as it isn't built on downshift; a block renders each
//   item instead of `itemToElement`, and the `selectedItem` block renders the
//   selection instead of `renderSelectedItem`.

interface Item {
  text: string;
  disabled?: boolean;
}

const items: Item[] = [
  { text: 'Lorem, ipsum dolor sit amet consectetur adipisicing elit.' },
  { text: 'Option 1' },
  { text: 'Option 2' },
  { text: 'Option 3', disabled: true },
  { text: 'Option 4' },
  { text: 'Option 5' },
  { text: 'Option 6' },
  { text: 'Option 7' },
  { text: 'Option 8' },
];

const itemToString = (item: Item) => item.text;

const noOverlapItems: Item[] = [items[0]!];

// Dropdown is generic over its item type, which signature inference can't
// follow, so declare the story's args explicitly.
type StoryArgs = DropdownSignature<Item>['Args'];

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/Dropdown',
  component: Dropdown,
  parameters: {
    a11y: {
      // WCAG 1.4.3 exempts inactive components from contrast minimums; axe
      // can't tell a disabled item is inactive.
      context: { exclude: ['.cds--list-box__menu-item[disabled]'] },
    },
    docs: {
      description: {
        component:
          "`Dropdown` is a single-select field that opens a listbox of items on click. Like Carbon React's, it's built on the ListBox parts: the menu is a plain descendant of the field, positioned with Carbon's own CSS or, with `@autoAlign` or the `enable-v12-dynamic-floating-styles` flag, with Floating UI, and focus stays on the field while the arrow keys move the highlight.\n\nItems can be any value: `@itemToString` turns one into its label (by default, a string or number item itself, or an object's string `label`), or a block can render each item, and a `<:selectedItem>` block the selection in the closed field. An item with `disabled: true` can't be chosen.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/dropdown.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/dropdown/usage) | [Accessibility](https://www.carbondesignsystem.com/components/dropdown/accessibility)",
      },
    },
  },
  argTypes: {
    size: { control: 'inline-radio', options: listBoxSizes },
    type: { control: 'inline-radio', options: ['default', 'inline'] },
    direction: { control: 'inline-radio', options: ['top', 'bottom'] },
  },
  args: {
    titleText: 'Label',
    helperText: 'Helper text',
    label: 'Choose an option',
    items,
    itemToString,
    onChange: fn(),
  },
  // Leave room for the open menu.
  decorators: [
    (Story, context) => <template>
      <div class="dropdown-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args: StoryArgs) => <template>
    <Dropdown
      @titleText={{args.titleText}}
      @label={{args.label}}
      @items={{args.items}}
      @itemToString={{args.itemToString}}
      @initialSelectedItem={{args.initialSelectedItem}}
      @helperText={{args.helperText}}
      @hideLabel={{args.hideLabel}}
      @size={{args.size}}
      @type={{args.type}}
      @direction={{args.direction}}
      @autoAlign={{args.autoAlign}}
      @disabled={{args.disabled}}
      @readOnly={{args.readOnly}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @onChange={{args.onChange}}
    />
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `Dropdown` presents `@items` to choose one from. `@titleText` is its label, `@label` the text before a choice, and `@onChange` gets the selected item.',
      },
    },
  },
});

Default.test(
  'selects an item from the menu',
  async ({ canvas, userEvent, args }) => {
    const combobox = canvas.getByRole('combobox', { name: /Label/ });

    await expect(combobox).toHaveAttribute('aria-expanded', 'false');

    await userEvent.click(combobox);
    await expect(combobox).toHaveAttribute('aria-expanded', 'true');

    await userEvent.click(canvas.getByRole('option', { name: 'Option 2' }));
    await expect(args.onChange).toHaveBeenCalledWith({
      selectedItem: items[2],
    });
    await expect(combobox).toHaveAttribute('aria-expanded', 'false');
    await expect(combobox).toHaveTextContent('Option 2');
  },
);

Default.test(
  'can be used with the keyboard',
  async ({ canvas, userEvent, args }) => {
    const combobox = canvas.getByRole('combobox', { name: /Label/ });

    combobox.focus();
    await userEvent.keyboard('{ArrowDown}');
    await expect(combobox).toHaveAttribute('aria-expanded', 'true');
    await userEvent.keyboard('{ArrowDown}{Enter}');
    await expect(args.onChange).toHaveBeenCalled();
    await expect(combobox).toHaveAttribute('aria-expanded', 'false');
  },
);

export const ExperimentalAutoAlign = meta.story({
  args: {
    autoAlign: true,
    direction: 'top',
    label: 'Option 1',
    initialSelectedItem: items[1],
  },
  parameters: {
    docs: {
      description: {
        story:
          '**Experimental:** with `@autoAlign`, Floating UI positions the menu: it opens on the other side of the field when there is no room on its own, is no taller than the room it has, and hides when the field scrolls out of view. Scroll the field towards the top of the viewport and open it.',
      },
    },
  },
  decorators: [
    (Story, context) => <template>
      <div class="dropdown-story__spacer-above"></div>
      <RenderStory @story={{Story}} @args={{context.args}} />
      <div class="dropdown-story__spacer-below"></div>
    </template>,
  ],
});

ExperimentalAutoAlign.test(
  'positions the open menu as wide as the field',
  async ({ canvas, canvasElement, userEvent }) => {
    await userEvent.click(canvas.getByRole('combobox', { name: /Label/ }));
    const menu = canvasElement.querySelector<HTMLElement>(
      '.cds--list-box__menu',
    )!;
    const field = canvasElement.querySelector('.cds--dropdown')!;

    await waitFor(() => expect(menu.style.position).toBe('fixed'));
    await expect(menu.style.width).toBe(`${field.clientWidth}px`);
  },
);

export const Inline = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@type="inline"` places the `Dropdown` inline with other content, its label beside the field.',
      },
    },
  },
  args: {
    type: 'inline',
    label: 'Option 1',
    helperText: '',
    initialSelectedItem: items[1],
  },
});

export const InlineWithLayer = Inline.extend({
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          'The field takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const Controlled = meta.story({
  args: {
    items: [{ text: 'Option 1' }, { text: 'Option 2' }, { text: 'Option 3' }],
  },
  parameters: {
    docs: {
      description: {
        story:
          'Pass `@selectedItem` to control the selection yourself; pair it with `@onChange` to react to the user picking a new item. `@initialSelectedItem` seeds the selection for the uncontrolled case instead.',
      },
    },
  },
  render: (args: StoryArgs) => {
    const state = trackedObject<{ selected: Item | null }>({
      selected: args.items[1] ?? null,
    });

    const onChange = (data: { selectedItem: Item | null }) => {
      state.selected = data.selectedItem;
      args.onChange?.(data);
    };

    return <template>
      <Dropdown
        @titleText={{args.titleText}}
        @label={{args.label}}
        @items={{args.items}}
        @itemToString={{args.itemToString}}
        @selectedItem={{state.selected}}
        @onChange={{onChange}}
      />
      <p class="dropdown-story__selected">Selected: {{state.selected.text}}</p>
    </template>;
  },
});

Controlled.test(
  'reflects the selection from outside',
  async ({ canvas, userEvent }) => {
    await expect(canvas.getByText('Selected: Option 2')).toBeInTheDocument();
    await userEvent.click(canvas.getByRole('combobox', { name: /Label/ }));
    await userEvent.click(canvas.getByRole('option', { name: 'Option 3' }));
    await expect(canvas.getByText('Selected: Option 3')).toBeInTheDocument();
  },
);

export const InitialSelectedItem = meta.story({
  args: {
    initialSelectedItem: items[1],
  },
});

export const Invalid = meta.story({
  args: {
    invalid: true,
    invalidText: 'This field requires a selection',
  },
});

export const Warning = meta.story({
  args: {
    warn: true,
    warnText: 'This selection may need review',
  },
});

export const Disabled = meta.story({
  args: {
    disabled: true,
  },
  parameters: {
    a11y: {
      config: {
        // WCAG 1.4.3 exempts inactive components from contrast minimums;
        // axe can't tell the disabled field's helper text is inactive.
        rules: [{ id: 'color-contrast', enabled: false }],
      },
    },
  },
});

export const WithAILabel = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'An `AILabel` in the `<:decorator>` block marks the field as AI generated.',
      },
    },
  },
  args: { initialSelectedItem: items[1] },
  render: (args: StoryArgs) => <template>
    <Dropdown
      @titleText={{args.titleText}}
      @label={{args.label}}
      @items={{args.items}}
      @itemToString={{args.itemToString}}
      @initialSelectedItem={{args.initialSelectedItem}}
      @onChange={{args.onChange}}
      @size={{args.size}}
      @type={{args.type}}
      @direction={{args.direction}}
      @autoAlign={{args.autoAlign}}
      @invalid={{args.invalid}}
      @warn={{args.warn}}
      @readOnly={{args.readOnly}}
      @hideLabel={{args.hideLabel}}
      @disabled={{args.disabled}}
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </Dropdown>
  </template>,
});

export const WithLayer = Default.extend({
  args: { initialSelectedItem: items[1] },
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          'The field takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`DropdownSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.',
      },
    },
  },
  render: () => <template>
    <div class="dropdown-story__skeleton">
      <DropdownSkeleton />
    </div>
  </template>,
});

// Hidden, for screenshots, as in Carbon React: the invalid text must not
// overlap the field below it (carbon#19960).
export const TestInvalidTextNoOverlap = meta.story({
  tags: ['!dev', '!autodocs'],
  parameters: { controls: { disable: true } },
  render: () => <template>
    <div class="dropdown-story__no-overlap">
      <Dropdown
        @titleText="Label"
        @helperText="Helper text"
        @label="Choose an option"
        @items={{noOverlapItems}}
        @itemToString={{itemToString}}
        @invalid={{true}}
        @invalidText="Error message goes here"
        @id="test-1"
      />
      <Dropdown
        @titleText="Label"
        @label="Choose an option"
        @items={{noOverlapItems}}
        @itemToString={{itemToString}}
        @id="test-2"
      />
    </div>
  </template>,
});
