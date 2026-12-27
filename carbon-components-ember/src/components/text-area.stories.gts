import { trackedObject } from '@ember/reactive/collections';
import { expect, fn } from 'storybook/test';

import { withLayer } from '#storybook/decorators.gts';
import { ExplainedLabel } from '#storybook/fixtures/ai-label.gts';
import preview from '#storybook/preview.ts';
import TextArea from './text-area.gts';
import TextAreaSkeleton from './text-area-skeleton.gts';
import guide from './text-area.guide.md?raw';

import type { TextAreaSignature } from './text-area.gts';

type Args = TextAreaSignature['Args'] & {
  /** Story-only: the `<textarea>`'s `placeholder` attribute. */
  placeholder?: string;
  /** Story-only: the `<textarea>`'s `rows` attribute. */
  rows?: number;
  /** Story-only: called on each `input`, through `{{on "input"}}`. */
  onInput: (event: Event) => void;
};

const disabledContrast = {
  a11y: {
    config: {
      // WCAG 1.4.3 exempts inactive components from contrast minimums;
      // axe can't tell the disabled field's texts are inactive.
      rules: [{ id: 'color-contrast', enabled: false }],
    },
  },
};

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/TextArea',
  component: TextArea,
  subcomponents: { TextAreaSkeleton },
  parameters: {
    guide,
    docs: {
      description: {
        component:
          'TextArea allows the user to enter multiple lines of text.\n\nPass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it. Attributes go to the `<textarea>`, so the handler gets the `input` event and the value is `event.target.value`.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/text-area.gts) | [Usage guidelines](https://carbondesignsystem.com/components/text-input/usage/#text-area) | [Accessibility](https://www.carbondesignsystem.com/components/text-input/accessibility)',
      },
    },
  },
  argTypes: {
    // Deprecated, so hidden, as in Carbon React's stories.
    light: { table: { disable: true } },
    counterMode: { control: 'inline-radio', options: ['character', 'word'] },
  },
  args: {
    labelText: 'Text Area label',
    helperText: 'TextArea helper text',
    placeholder: 'Placeholder text',
    rows: 4,
    maxCount: 500,
    onInput: fn(),
  },
  render: (args: Args) => <template>
    <TextArea
      @id={{args.id}}
      @className={{args.className}}
      @labelText={{args.labelText}}
      @hideLabel={{args.hideLabel}}
      @helperText={{args.helperText}}
      @value={{args.value}}
      @defaultValue={{args.defaultValue}}
      @cols={{args.cols}}
      @disabled={{args.disabled}}
      @readOnly={{args.readOnly}}
      @invalid={{args.invalid}}
      @invalidText={{args.invalidText}}
      @warn={{args.warn}}
      @warnText={{args.warnText}}
      @enableCounter={{args.enableCounter}}
      @maxCount={{args.maxCount}}
      @counterMode={{args.counterMode}}
      @translateWithId={{args.translateWithId}}
      placeholder={{args.placeholder}}
      rows={{args.rows}}
      {{on "input" args.onInput}}
    />
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A multi-line field for free-form text. `@labelText` labels it, `{{on "input"}}` hears what is typed, and `@enableCounter` shows how many characters of `@maxCount` are used.',
      },
    },
  },
  args: {
    enableCounter: true,
  },
});

Default.test(
  'reports typed text and counts characters',
  async ({ canvas, userEvent, args }) => {
    const textarea = canvas.getByRole('textbox', { name: 'Text Area label' });

    await userEvent.type(textarea, 'Hello{Enter}world');
    await expect(textarea).toHaveValue('Hello\nworld');
    await expect(args.onInput).toHaveBeenLastCalledWith(
      expect.objectContaining({ target: textarea }),
    );
    await expect(canvas.getByText('11/500')).toBeInTheDocument();
  },
);

export const WithLayer = meta.story({
  args: {
    helperText: 'Optional helper text',
  },
  decorators: [withLayer],
});

export const WithAILabel = meta.story({
  args: {
    labelText: 'With an AI label',
    helperText: 'Optional helper text',
  },
  parameters: {
    docs: {
      description: {
        story:
          '**Experimental**: the `<:decorator>` block yields an `AILabel` already sized for the field.',
      },
    },
  },
  render: (args: Args) => <template>
    <TextArea
      @labelText={{args.labelText}}
      @helperText={{args.helperText}}
      @invalid={{args.invalid}}
      @warn={{args.warn}}
      @readOnly={{args.readOnly}}
      @hideLabel={{args.hideLabel}}
      @disabled={{args.disabled}}
      @enableCounter={{args.enableCounter}}
      @maxCount={{args.maxCount}}
      @counterMode={{args.counterMode}}
    >
      <:decorator as |AILabel|>
        <AILabel @align="bottom-end" as |label|>
          <ExplainedLabel @label={{label}} />
        </AILabel>
      </:decorator>
    </TextArea>
  </template>,
});

export const Skeleton = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`TextAreaSkeleton` stands in for the field while its content loads.',
      },
    },
  },
  render: (args) => <template>
    <TextAreaSkeleton @hideLabel={{args.hideLabel}} />
  </template>,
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
      state.value = (event.target as HTMLTextAreaElement).value;
      args.onInput(event);
    };

    return <template>
      <TextArea
        @labelText={{args.labelText}}
        @helperText={{args.helperText}}
        rows={{args.rows}}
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

export const WordCounter = meta.story({
  args: {
    labelText: 'With a word counter',
    enableCounter: true,
    maxCount: 20,
    counterMode: 'word',
    helperText: 'Up to 20 words',
  },
});

WordCounter.test('counts words', async ({ canvas, userEvent }) => {
  await userEvent.type(
    canvas.getByRole('textbox', { name: 'With a word counter' }),
    'one two three',
  );
  await expect(canvas.getByText('3/20')).toBeInTheDocument();
});

export const Invalid = meta.story({
  args: {
    labelText: 'Invalid',
    invalid: true,
    invalidText: 'A valid value is required',
  },
});

export const Warning = meta.story({
  args: {
    labelText: 'Warning',
    warn: true,
    warnText: 'This value may cause issues',
  },
});

export const Disabled = meta.story({
  args: {
    labelText: 'Disabled',
    disabled: true,
    value: "Can't touch this",
  },
  parameters: disabledContrast,
});

export const ReadOnly = meta.story({
  args: {
    labelText: 'Read-only',
    readOnly: true,
    value: 'Read-only value',
  },
});

export const FixedSize = meta.story({
  args: {
    labelText: 'Fixed size',
    cols: 50,
    rows: 6,
    helperText: 'Not resizable',
  },
});
