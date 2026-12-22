import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import FluidPasswordInput from './fluid-password-input.gts';

import '#storybook/styles/fluid-password-input.css';

import type { FluidPasswordInputSignature } from './fluid-password-input.gts';

type Args = FluidPasswordInputSignature['Args'] & {
  /** Story-only: the `<input>`'s `placeholder` attribute. */
  placeholder?: string;
  /** Story-only: called on each `input`, through `{{on "input"}}`. */
  onInput: (event: Event) => void;
};

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/Fluid Components/FluidPasswordInput',
  component: FluidPasswordInput,
  parameters: {
    docs: {
      description: {
        component:
          'FluidPasswordInput is a PasswordInput in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and masks the value behind a show/hide toggle. `FluidTextInput` renders it with `@isPassword`.\n\nPass `@defaultValue` for an uncontrolled field, or `@value` to set it. `{{on "input"}}` hears each change with the `input` event.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-password-input.gts)',
      },
    },
  },
  args: {
    className: 'test-class',
    defaultValue: '',
    disabled: false,
    hidePasswordLabel: 'Hide password',
    id: 'input-1',
    invalid: false,
    invalidText:
      'Error message that is really long can wrap to more lines but should not be excessively long.',
    labelText: 'Label',
    placeholder: 'Placeholder text',
    readOnly: false,
    showPasswordLabel: 'Show password',
    warn: false,
    warnText:
      'Warning message that is really long can wrap to more lines but should not be excessively long.',
    onInput: fn(),
    onTogglePasswordVisibility: fn(),
  },
  decorators: [
    (Story, context) => <template>
      <div class="fluid-password-input-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args: Args) => <template>
    <FluidPasswordInput
      @id={{args.id}}
      @className={{args.className}}
      @labelText={{args.labelText}}
      @value={{args.value}}
      @defaultValue={{args.defaultValue}}
      @disabled={{args.disabled}}
      @readOnly={{args.readOnly}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @hidePasswordLabel={{args.hidePasswordLabel}}
      @showPasswordLabel={{args.showPasswordLabel}}
      @onTogglePasswordVisibility={{args.onTogglePasswordVisibility}}
      placeholder={{args.placeholder}}
      {{on "input" args.onInput}}
    />
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `FluidPasswordInput` fills its container, with its label inside the field and a button that shows or hides the password.',
      },
    },
  },
});

Default.test(
  'shows and hides the password',
  async ({ canvas, userEvent, args }) => {
    const input = canvas.getByLabelText('Label');

    await userEvent.type(input, 'secret');
    await expect(input).toHaveAttribute('type', 'password');
    await userEvent.click(
      canvas.getByRole('button', { name: 'Show password' }),
    );
    await expect(input).toHaveAttribute('type', 'text');
    await expect(args.onTogglePasswordVisibility).toHaveBeenCalledOnce();
  },
);
