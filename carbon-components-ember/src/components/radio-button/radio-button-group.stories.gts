import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import { pressesRealKeys } from '#storybook/real-keys.ts';
import RadioButtonGroup from './radio-button-group.gts';

// Carbon React has no stories of its own for RadioButtonGroup: it's a
// subcomponent of Components/RadioButton.

const meta = preview.meta({
  title: 'Components/RadioButton/RadioButtonGroup',
  component: RadioButtonGroup,
  parameters: {
    docs: {
      description: {
        component:
          'A `<fieldset>` that groups mutually exclusive `RadioButton`s, with `@helperText`, `@invalidText` or `@warnText` below it. It yields a `RadioButton` already wired to the group: the group owns the shared `name`, the selection (`@defaultSelected`, or `@valueSelected` to control it) and reports changes through `@onChange`; a `@readOnly` group keeps its selection. The legend is `@legendText`, or the `legendText` block for richer content. `@className` goes on the form item around the fieldset, and `class` and other attributes on the fieldset. See `RadioButton` for the buttons themselves.',
      },
    },
  },
  argTypes: {
    orientation: {
      control: 'inline-radio',
      options: ['horizontal', 'vertical'],
    },
    labelPosition: { control: 'inline-radio', options: ['left', 'right'] },
  },
  args: {
    legendText: 'Radio Button group',
    name: 'radio-button-group-default',
    defaultSelected: 'radio-2',
    orientation: 'horizontal',
    labelPosition: 'right',
    disabled: false,
    readOnly: false,
    required: false,
    helperText: 'Helper text',
    invalid: false,
    invalidText: 'Invalid selection',
    warn: false,
    warnText: 'Please notice the warning',
    onChange: fn(),
  },
  render: (args) => <template>
    <RadioButtonGroup
      @legendText={{args.legendText}}
      @name={{args.name}}
      @orientation={{args.orientation}}
      @labelPosition={{args.labelPosition}}
      @defaultSelected={{args.defaultSelected}}
      @valueSelected={{args.valueSelected}}
      @disabled={{args.disabled}}
      @readOnly={{args.readOnly}}
      @required={{args.required}}
      @helperText={{args.helperText}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @onChange={{args.onChange}}
      as |Radio|
    >
      <Radio @labelText="Radio button label" @value="radio-1" />
      <Radio @labelText="Radio button label" @value="radio-2" />
      <Radio @labelText="Radio button label" @value="radio-3" />
    </RadioButtonGroup>
  </template>,
});

export const Default = meta.story();

Default.test(
  'reports the selected value and the group name',
  async ({ canvas, userEvent, args }) => {
    await expect(
      canvas.getByRole('group', { name: 'Radio Button group' }),
    ).toBeVisible();
    const [first, second] = canvas.getAllByRole('radio');

    await expect(second).toBeChecked();

    await userEvent.click(first!);
    await expect(first).toBeChecked();
    await expect(second).not.toBeChecked();
    await expect(args.onChange).toHaveBeenLastCalledWith(
      'radio-1',
      'radio-button-group-default',
      expect.anything(),
    );
  },
);

Default.test(
  'Tab goes to the checked one, and the arrow keys check the others',
  async ({ canvas, userEvent, args }) => {
    if (!pressesRealKeys()) {
      return;
    }

    const [first, second, third] = canvas.getAllByRole('radio');

    await userEvent.tab();
    await expect(second).toHaveFocus();

    await userEvent.keyboard('{ArrowDown}');
    await expect(third).toHaveFocus();
    await expect(third).toBeChecked();

    // Not on past the last one: Safari stays there.
    await userEvent.keyboard('{ArrowUp}{ArrowUp}');
    await expect(first).toBeChecked();
    await expect(args.onChange).toHaveBeenLastCalledWith(
      'radio-1',
      'radio-button-group-default',
      expect.anything(),
    );
  },
);

export const Invalid = meta.story({
  args: { invalid: true },
});

Invalid.test(
  'shows the invalid text, not the helper text',
  async ({ canvas }) => {
    await expect(canvas.getByText('Invalid selection')).toBeVisible();
    await expect(canvas.queryByText('Helper text')).toBeNull();
  },
);

export const Warning = meta.story({
  args: { warn: true },
});

Warning.test('shows the warning text', async ({ canvas }) => {
  await expect(canvas.getByText('Please notice the warning')).toBeVisible();
});
