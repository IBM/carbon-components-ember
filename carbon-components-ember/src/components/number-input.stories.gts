import { trackedObject } from '@ember/reactive/collections';
import { expect, fn } from 'storybook/test';

import { AIExplanation } from '#storybook/fixtures/ai-label.gts';
import { INPUT_MODES } from '#storybook/fixtures/number-input.ts';
import preview from '#storybook/preview.ts';
import NumberInput, { validateNumberSeparators } from './number-input.gts';
import NumberInputSkeleton from './number-input-skeleton.gts';
import guide from './number-input.guide.md?raw';

import '#storybook/styles/number-input.css';

import type {
  NumberInputChange,
  NumberInputSignature,
} from './number-input.gts';

// `inputMode` is an attribute, for the control Carbon React's stories have.
type Args = NumberInputSignature['Args'] & { inputMode?: string };

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/NumberInput',
  component: NumberInput,
  parameters: {
    guide,
    docs: {
      description: {
        component:
          'NumberInput allows the user to enter a number, and to increment/decrement the value using stepper buttons.\n\nPass `@defaultValue` for an uncontrolled input, or `@value` with `@onChange` to control it; `@onChange` receives the event and `{ value, direction }`, as in Carbon React.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/number-input.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/number-input/usage) | [Accessibility](https://www.carbondesignsystem.com/components/number-input/accessibility)',
      },
    },
  },
  argTypes: {
    // Deprecated, so hidden, as in Carbon React's stories.
    light: { table: { disable: true } },
    inputMode: {
      control: 'select',
      options: INPUT_MODES,
      description: 'The `inputmode` attribute of the `<input>`.',
    },
    size: { control: 'inline-radio', options: ['xs', 'sm', 'md', 'lg'] },
    type: { control: 'inline-radio', options: ['number', 'text'] },
  },
  args: {
    label: 'NumberInput label',
    helperText: 'Optional helper text.',
    min: -100000000,
    max: 100000000,
    step: 1,
    disableWheel: false,
    onChange: fn(),
  },
});

export const Default = meta.story({
  args: {
    inputMode: 'decimal',
    value: 50,
  },
  parameters: {
    docs: {
      description: {
        story:
          'A controlled input: the story keeps `@value` in tracked state and updates it from `@onChange`.',
      },
    },
  },
  render: (args: Args) => {
    const state = trackedObject<{ value?: number | string }>({
      value: args.value,
    });

    const onChange = (event: Event, change: NumberInputChange) => {
      state.value = change.value;
      args.onChange?.(event, change);
    };

    return <template>
      <NumberInput
        @label={{args.label}}
        @helperText={{args.helperText}}
        @min={{args.min}}
        @max={{args.max}}
        @step={{args.step}}
        @size={{args.size}}
        @hideLabel={{args.hideLabel}}
        @hideSteppers={{args.hideSteppers}}
        @disableWheel={{args.disableWheel}}
        @allowEmpty={{args.allowEmpty}}
        @disabled={{args.disabled}}
        @readOnly={{args.readOnly}}
        @invalid={{args.invalid}}
        @invalidText={{args.invalidText}}
        @warn={{args.warn}}
        @warnText={{args.warnText}}
        @type={{args.type}}
        @value={{state.value}}
        @onChange={{onChange}}
        inputmode={{args.inputMode}}
      />
      <p class="number-input-story__value">value: {{state.value}}</p>
    </template>;
  },
});

Default.test(
  'steps the value up and down',
  async ({ canvas, userEvent, args }) => {
    const input = canvas.getByRole('spinbutton', { name: 'NumberInput label' });

    await expect(input).toHaveValue(50);

    await userEvent.click(
      canvas.getByRole('button', { name: 'Increment number' }),
    );
    await expect(input).toHaveValue(51);
    await expect(args.onChange).toHaveBeenLastCalledWith(expect.anything(), {
      value: 51,
      direction: 'up',
    });

    await userEvent.click(
      canvas.getByRole('button', { name: 'Decrement number' }),
    );
    await userEvent.click(
      canvas.getByRole('button', { name: 'Decrement number' }),
    );
    await expect(input).toHaveValue(49);
    await expect(canvas.getByText('value: 49')).toBeInTheDocument();
  },
);

Default.test('accepts typed numbers', async ({ canvas, userEvent, args }) => {
  const input = canvas.getByRole('spinbutton', { name: 'NumberInput label' });

  await userEvent.clear(input);
  await userEvent.type(input, '42');
  await expect(input).toHaveValue(42);
  await expect(args.onChange).toHaveBeenLastCalledWith(
    expect.anything(),
    expect.objectContaining({ value: 42 }),
  );
});

export const Uncontrolled = meta.story({
  args: {
    label: 'Quantity',
    helperText: 'Optional',
  },
});

export const Small = meta.story({
  args: {
    label: 'Small',
    size: 'sm',
  },
});

export const Large = meta.story({
  args: {
    label: 'Large',
    size: 'lg',
  },
});

export const MinMax = meta.story({
  args: {
    label: 'Min/max',
    min: 0,
    max: 10,
    defaultValue: 5,
    helperText: 'Between 0 and 10',
  },
});

MinMax.test('stops at the max', async ({ canvas, userEvent }) => {
  const input = canvas.getByRole('spinbutton', { name: 'Min/max' });
  const increment = canvas.getByRole('button', { name: 'Increment number' });

  for (let i = 0; i < 7; i++) {
    await userEvent.click(increment);
  }

  await expect(input).toHaveValue(10);
});

export const Step = meta.story({
  args: {
    label: 'Step by 5',
    step: 5,
    defaultValue: 10,
  },
});

export const WithoutSteppers = meta.story({
  args: {
    label: 'Without steppers',
    hideSteppers: true,
  },
});

export const Invalid = meta.story({
  args: {
    label: 'Invalid',
    defaultValue: 20,
    max: 10,
    invalidText: 'Value must be 10 or less',
  },
  parameters: {
    docs: {
      description: {
        story:
          'A value outside `@min`..`@max` shows `@invalidText`, as does `@invalid={{true}}`.',
      },
    },
  },
});

Invalid.test('shows the invalid text', async ({ canvas }) => {
  await expect(canvas.getByText('Value must be 10 or less')).toBeVisible();
});

export const Warning = meta.story({
  args: {
    label: 'Warning',
    warn: true,
    warnText: 'This value may cause issues',
  },
});

export const Disabled = meta.story({
  args: {
    label: 'Disabled',
    disabled: true,
    defaultValue: 42,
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

export const ReadOnly = meta.story({
  args: {
    label: 'Read-only',
    readOnly: true,
    defaultValue: 42,
  },
});

export const WithAILabel = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'The `decorator` block yields an `AILabel` already set up for the field, which gets the AI styling.',
      },
    },
  },
  args: {
    inputMode: 'decimal',
    defaultValue: 50,
    invalidText: 'Number is not valid',
  },
  render: (args: Args) => <template>
    <NumberInput
      @label={{args.label}}
      @hideLabel={{args.hideLabel}}
      @defaultValue={{args.defaultValue}}
      @helperText={{args.helperText}}
      @min={{args.min}}
      @max={{args.max}}
      @step={{args.step}}
      @size={{args.size}}
      @hideSteppers={{args.hideSteppers}}
      @disableWheel={{args.disableWheel}}
      @disabled={{args.disabled}}
      @readOnly={{args.readOnly}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @onChange={{args.onChange}}
      inputmode={{args.inputMode}}
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <label.Content><AIExplanation /></label.Content>
        </AILabel>
      </:decorator>
    </NumberInput>
  </template>,
});

const textArgs = {
  formatOptions: {},
  inputMode: 'decimal',
  locale: 'en-US',
  max: 100000000,
  min: -100000000,
  stepStartValue: 0,
  type: 'text' as const,
  invalidText: 'Number is not valid. Must be between -100000000 and 100000000',
};

export const WithTypeOfText = meta.story({
  args: { ...textArgs, defaultValue: 50 },
  parameters: {
    docs: {
      description: {
        story:
          '`@type="text"` parses what is typed and formats it with `@locale` and `@formatOptions` on blur, and when stepping with the arrow keys or the steppers. `@onChange` is called then, not on each keystroke.',
      },
    },
  },
  render: (args: Args) => <template>
    <NumberInput
      @label={{args.label}}
      @helperText={{args.helperText}}
      @defaultValue={{args.defaultValue}}
      @type={{args.type}}
      @locale={{args.locale}}
      @formatOptions={{args.formatOptions}}
      @min={{args.min}}
      @max={{args.max}}
      @step={{args.step}}
      @stepStartValue={{args.stepStartValue}}
      @size={{args.size}}
      @hideLabel={{args.hideLabel}}
      @hideSteppers={{args.hideSteppers}}
      @disableWheel={{args.disableWheel}}
      @allowEmpty={{args.allowEmpty}}
      @disabled={{args.disabled}}
      @readOnly={{args.readOnly}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @onChange={{args.onChange}}
      inputmode={{args.inputMode}}
      @onBlur={{args.onBlur}}
    />
  </template>,
});

WithTypeOfText.test(
  'formats on blur and steps',
  async ({ canvas, userEvent, args }) => {
    const input = canvas.getByRole('textbox', { name: 'NumberInput label' });

    await userEvent.clear(input);
    await userEvent.type(input, '1234.5');
    await expect(args.onChange).not.toHaveBeenCalled();
    await userEvent.tab();
    await expect(input).toHaveValue('1,234.5');
    await expect(args.onChange).toHaveBeenCalledOnce();

    await userEvent.click(
      canvas.getByRole('button', { name: 'Increment number' }),
    );
    await expect(input).toHaveValue('1,235.5');
  },
);

export const WithTypeOfTextControlled = meta.story({
  args: { ...textArgs, onBlur: fn() },
  parameters: {
    docs: {
      description: {
        story:
          'A controlled `@type="text"` input: the story keeps `@value` as `NaN` to start, updates it from `@onChange`, and a button sets it to 50.',
      },
    },
  },
  render: (args: Args) => {
    const state = trackedObject<{ value: number | string }>({ value: NaN });

    const onChange = (event: Event, change: NumberInputChange) => {
      state.value = change.value;
      args.onChange?.(event, change);
    };

    const setTo50 = () => {
      state.value = 50;
    };

    return <template>
      <NumberInput
        @label={{args.label}}
        @helperText={{args.helperText}}
        @type={{args.type}}
        @locale={{args.locale}}
        @formatOptions={{args.formatOptions}}
        @min={{args.min}}
        @max={{args.max}}
        @step={{args.step}}
        @stepStartValue={{args.stepStartValue}}
        @size={{args.size}}
        @hideLabel={{args.hideLabel}}
        @hideSteppers={{args.hideSteppers}}
        @disableWheel={{args.disableWheel}}
        @allowEmpty={{args.allowEmpty}}
        @disabled={{args.disabled}}
        @readOnly={{args.readOnly}}
        @invalid={{args.invalid}}
        @invalidText={{args.invalidText}}
        @warn={{args.warn}}
        @warnText={{args.warnText}}
        @value={{state.value}}
        @onChange={{onChange}}
        inputmode={{args.inputMode}}
        @onBlur={{args.onBlur}}
      />
      <button type="button" {{on "click" setTo50}}>set to 50</button>
    </template>;
  },
});

WithTypeOfTextControlled.test(
  'sets the value from outside',
  async ({ canvas, userEvent }) => {
    const input = canvas.getByRole('textbox', { name: 'NumberInput label' });

    await userEvent.click(canvas.getByRole('button', { name: 'set to 50' }));
    await expect(input).toHaveValue('50');
  },
);

export const WithTypeOfCustomValidation = meta.story({
  args: { ...textArgs, allowEmpty: true },
  parameters: {
    docs: {
      description: {
        story:
          "`@validate` checks the text before `@min` and `@max`. `validateNumberSeparators`, from `carbon-components-ember/components/number-input`, rejects separators the `@locale` doesn't use.",
      },
    },
  },
  render: (args: Args) => {
    const state = trackedObject<{ value: number | string }>({ value: NaN });

    const onChange = (event: Event, change: NumberInputChange) => {
      state.value = change.value;
      args.onChange?.(event, change);
    };

    const setTo1000 = () => {
      state.value = 1000;
    };

    return <template>
      <NumberInput
        @label={{args.label}}
        @helperText={{args.helperText}}
        @type={{args.type}}
        @locale={{args.locale}}
        @formatOptions={{args.formatOptions}}
        @validate={{validateNumberSeparators}}
        @min={{args.min}}
        @max={{args.max}}
        @step={{args.step}}
        @stepStartValue={{args.stepStartValue}}
        @size={{args.size}}
        @hideLabel={{args.hideLabel}}
        @hideSteppers={{args.hideSteppers}}
        @disableWheel={{args.disableWheel}}
        @allowEmpty={{args.allowEmpty}}
        @disabled={{args.disabled}}
        @readOnly={{args.readOnly}}
        @invalid={{args.invalid}}
        @invalidText={{args.invalidText}}
        @warn={{args.warn}}
        @warnText={{args.warnText}}
        @value={{state.value}}
        @onChange={{onChange}}
        inputmode={{args.inputMode}}
      />
      <button type="button" {{on "click" setTo1000}}>set to 1000</button>
    </template>;
  },
});

WithTypeOfCustomValidation.test(
  'flags text the locale does not use',
  async ({ canvas, userEvent }) => {
    const input = canvas.getByRole('textbox', { name: 'NumberInput label' });

    await userEvent.type(input, '1.2.3');
    await userEvent.tab();
    await expect(input).toBeInvalid();
    await expect(canvas.getByText(/Number is not valid/)).toBeVisible();
  },
);

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`NumberInputSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.',
      },
    },
  },
  render: () => <template><NumberInputSkeleton /></template>,
});
