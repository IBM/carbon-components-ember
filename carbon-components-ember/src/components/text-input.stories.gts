import { trackedObject } from '@ember/reactive/collections';
import { expect, fn } from 'storybook/test';

import { withLayer } from '#storybook/decorators.gts';
import { ExplainedLabel } from '#storybook/fixtures/ai-label.gts';
import preview from '#storybook/preview.ts';
import TextInput from './text-input.gts';
import TextInputSkeleton from './text-input-skeleton.gts';
import guide from './text-input.guide.md?raw';

import '#storybook/styles/text-input.css';

import type { TextInputSignature } from './text-input.gts';

type Args = TextInputSignature['Args'] & {
  /** Story-only: the `<input>`'s `placeholder` attribute. */
  placeholder?: string;
  /** Story-only: called on each `input`, through `{{on "input"}}`. */
  onInput: (event: Event) => void;
};

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/TextInput',
  component: TextInput,
  parameters: {
    guide,
    docs: {
      description: {
        component:
          'TextInput allows the user to enter a single line of text.\n\nPass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it. Attributes go to the `<input>`, so the handler gets the `input` event and the value is `event.target.value`.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/text-input.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/text-input/usage) | [Accessibility](https://www.carbondesignsystem.com/components/text-input/accessibility)',
      },
    },
  },
  argTypes: {
    // Deprecated, so hidden, as in Carbon React's stories.
    light: { table: { disable: true } },
    size: { control: 'inline-radio', options: ['xs', 'sm', 'md', 'lg'] },
  },
  args: {
    labelText: 'Label',
    placeholder: 'Placeholder text',
    maxCount: 10,
    onInput: fn(),
  },
  render: (args: Args) => <template>
    <TextInput
      @id={{args.id}}
      @className={{args.className}}
      @labelText={{args.labelText}}
      @hideLabel={{args.hideLabel}}
      @helperText={{args.helperText}}
      @value={{args.value}}
      @defaultValue={{args.defaultValue}}
      @size={{args.size}}
      @inline={{args.inline}}
      @disabled={{args.disabled}}
      @readOnly={{args.readOnly}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @enableCounter={{args.enableCounter}}
      @maxCount={{args.maxCount}}
      @translateWithId={{args.translateWithId}}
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
          'A single-line field for free-form text. `@labelText` labels it, and `{{on "input"}}` hears what is typed.',
      },
    },
  },
});

Default.test(
  'reports typed text through the input event',
  async ({ canvas, userEvent, args }) => {
    const input = canvas.getByRole('textbox', { name: 'Label' });

    await userEvent.type(input, 'Hello');
    await expect(input).toHaveValue('Hello');
    await expect(args.onInput).toHaveBeenLastCalledWith(
      expect.objectContaining({ target: input }),
    );
  },
);

export const Inline = meta.story({
  args: {
    inline: true,
    helperText: 'Helper text',
  },
});

export const ReadOnly = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@readOnly` shows the value, which can be focused and selected but not changed.',
      },
    },
  },
  args: {
    defaultValue: "This is read only, you can't type more.",
    readOnly: true,
  },
});

ReadOnly.test('cannot be typed into', async ({ canvas, userEvent }) => {
  const input = canvas.getByRole('textbox', { name: 'Label' });

  await userEvent.type(input, 'more');
  await expect(input).toHaveValue("This is read only, you can't type more.");
});

export const WithLayer = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'The field takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
  args: {
    helperText: 'Optional helper text',
  },
  decorators: [withLayer],
});

export const Controlled = meta.story({
  args: {
    labelText: 'Controlled',
    value: '',
  },
  parameters: {
    docs: {
      description: {
        story:
          'With `@value`, the field shows exactly that value; the story keeps it in tracked state and updates it from `{{on "input"}}`.',
      },
    },
  },
  render: (args: Args) => {
    const state = trackedObject({ value: args.value });

    const onInput = (event: Event) => {
      state.value = (event.target as HTMLInputElement).value;
      args.onInput(event);
    };

    return <template>
      <TextInput
        @labelText={{args.labelText}}
        placeholder={{args.placeholder}}
        @value={{state.value}}
        {{on "input" onInput}}
      />
      <p>value: {{state.value}}</p>
    </template>;
  },
});

Controlled.test('reflects the typed value', async ({ canvas, userEvent }) => {
  await userEvent.type(
    canvas.getByRole('textbox', { name: 'Controlled' }),
    'Hi there',
  );
  await expect(canvas.getByText('value: Hi there')).toBeInTheDocument();
});

export const Small = meta.story({
  args: {
    labelText: 'Small',
    size: 'sm',
  },
});

export const Large = meta.story({
  args: {
    labelText: 'Large',
    size: 'lg',
  },
});

export const WithHelperText = meta.story({
  args: {
    helperText: 'Optional helper text',
  },
});

export const Counter = meta.story({
  args: {
    defaultValue: 'Hi',
    enableCounter: true,
    maxCount: 20,
  },
});

export const Invalid = meta.story({
  args: {
    invalid: true,
    invalidText: 'Error message goes here',
  },
});

export const Warning = meta.story({
  args: {
    warn: true,
    warnText: 'Warning message goes here',
  },
});

export const Disabled = meta.story({
  args: {
    disabled: true,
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
  render: (args: Args) => <template>
    <TextInput
      @labelText={{args.labelText}}
      @hideLabel={{args.hideLabel}}
      @defaultValue={{args.defaultValue}}
      placeholder={{args.placeholder}}
      @helperText={{args.helperText}}
      @size={{args.size}}
      @disabled={{args.disabled}}
      @readOnly={{args.readOnly}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @inline={{args.inline}}
      @enableCounter={{args.enableCounter}}
      @maxCount={{args.maxCount}}
      {{on "input" args.onInput}}
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </TextInput>
  </template>,
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`TextInputSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.',
      },
    },
  },
  render: () => <template><TextInputSkeleton /></template>,
});

// Hidden, for screenshots, as in Carbon React: the invalid text must not
// overlap the field below it (carbon#19960).
export const TestInvalidTextNoOverlap = meta.story({
  tags: ['!dev', '!autodocs'],
  parameters: { controls: { disable: true } },
  render: () => <template>
    <div class="text-input-story__no-overlap">
      <TextInput
        @id="text-input-1"
        @labelText="test invalid text, the invalid text should not overlap"
        @invalid={{true}}
        @invalidText="invalid text, this should not overlap with the component below"
        type="text"
      />
      <TextInput @id="text-input-2" @labelText="test label" type="text" />
    </div>
  </template>,
});
