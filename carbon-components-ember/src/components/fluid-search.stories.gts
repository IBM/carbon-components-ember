import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import FluidSearch from './fluid-search.gts';
import FluidSearchSkeleton from './fluid-search-skeleton.gts';

import type { FluidSearchSignature } from './fluid-search.gts';
import '#storybook/styles/fluid-search.css';

type Args = FluidSearchSignature['Args'] & {
  /** Story-only: the `<input>`'s `autocomplete` attribute. */
  autoComplete?: string;
  /** Story-only: the `<input>`'s `placeholder` attribute. */
  placeholder?: string;
  /** Story-only: the `<input>`'s `type` attribute. */
  type?: string;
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
          'FluidSearch is a Search in the fluid style, for fluid forms: it fills its container and puts its label inside the field.\n\n`@onChange` is called with the `input` event on every change, so the term is `event.target.value`. Clearing the field with its close button or Escape calls it once more with the empty value, then calls `@onClear`. Pass `@defaultValue` for an uncontrolled field, or `@value` to set it.',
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
    onChange: fn(),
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
      @onChange={{args.onChange}}
      @onClear={{args.onClear}}
      autocomplete={{args.autoComplete}}
      placeholder={{args.placeholder}}
      type={{args.type}}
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

export const Default = meta.story();

Default.test(
  'reports the term and clears it',
  async ({ canvas, userEvent, args }) => {
    const input = canvas.getByRole('searchbox', { name: 'Search' });
    await userEvent.type(input, 'carbon');
    await expect(args.onChange).toHaveBeenCalledTimes(6);

    await userEvent.click(
      canvas.getByRole('button', { name: 'Clear search input' }),
    );
    await expect(input).toHaveValue('');
    await expect(args.onClear).toHaveBeenCalledOnce();
    await expect(input).toHaveFocus();
  },
);
