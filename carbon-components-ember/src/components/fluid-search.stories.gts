import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import FluidSearch from './fluid-search.gts';
import FluidSearchSkeleton from './fluid-search-skeleton.gts';

import '#storybook/styles/fluid-search.css';

import type { FluidSearchSignature } from './fluid-search.gts';

type Args = FluidSearchSignature['Args'] & {
  /** Story-only: the `<input>`'s `autocomplete` attribute. */
  autoComplete?: string;
  /** Story-only: the `<input>`'s `placeholder` attribute. */
  placeholder?: string;
  /** Story-only: the `<input>`'s `type` attribute. */
  type?: string;
  /** Story-only: called on each `input`, through `{{on "input"}}`. */
  onInput: (event: Event) => void;
};

// Carbon React parity gaps (Components/Fluid Components/FluidSearch):
// - No `role` control: it's an attribute on the `<input>` here, and Carbon
//   React's Search deprecates it.
// Its `defaultWidth` control is the container's width here, fixed at 400px.

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/Fluid Components/FluidSearch',
  component: FluidSearch,
  subcomponents: { FluidSearchSkeleton },
  parameters: {
    docs: {
      description: {
        component:
          'FluidSearch is a Search in the fluid style, for fluid forms: it fills its container and puts its label inside the field.\n\nAttributes go to the `<input>`, so `{{on "input"}}` hears every change, and the term is `event.target.value`. Clearing the field with its close button or Escape fires one more `input` event with the empty value, then calls `@onClear`. Pass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-search.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/Search/usage) | [Accessibility](https://www.carbondesignsystem.com/components/Search/accessibility)',
      },
    },
  },
  args: {
    autoComplete: 'off',
    closeButtonLabelText: 'Clear search input',
    disabled: false,
    labelText: 'Search',
    placeholder: 'Prompt text',
    type: 'search',
    onInput: fn(),
    onClear: fn(),
  },
  decorators: [
    (Story, context) => <template>
      <div class="fluid-search-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args: Args) => <template>
    <FluidSearch
      @id={{args.id}}
      @className={{args.className}}
      @labelText={{args.labelText}}
      @value={{args.value}}
      @defaultValue={{args.defaultValue}}
      @disabled={{args.disabled}}
      @closeButtonLabelText={{args.closeButtonLabelText}}
      @onClear={{args.onClear}}
      autocomplete={{args.autoComplete}}
      placeholder={{args.placeholder}}
      type={{args.type}}
      {{on "input" args.onInput}}
    />
  </template>,
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`FluidSearchSkeleton` stands in for the component while its content loads.',
      },
    },
  },
  render: () => <template><FluidSearchSkeleton /></template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`FluidSearch` puts its label inside the field. `{{on "input"}}` hears every change, and `@onClear` runs when the field is cleared with its close button or Escape.',
      },
    },
  },
});

Default.test(
  'reports the term and clears it',
  async ({ canvas, userEvent, args }) => {
    const input = canvas.getByRole('searchbox', { name: 'Search' });

    await userEvent.type(input, 'carbon');
    await expect(args.onInput).toHaveBeenCalledTimes(6);

    await userEvent.click(
      canvas.getByRole('button', { name: 'Clear search input' }),
    );
    await expect(input).toHaveValue('');
    await expect(args.onClear).toHaveBeenCalledOnce();
    await expect(input).toHaveFocus();
  },
);
