import { expect, fn } from 'storybook/test';

import { ExplainedLabel } from '#storybook/fixtures/ai-label.gts';
import preview from '#storybook/preview.ts';
import AILabel from './ai-label.gts';
import Link from './link.gts';
import { NewPopoverAlignments } from './popover.gts';

import '#storybook/styles/ai-label.css';

import type { AILabelSignature } from './ai-label.gts';

const meta = preview.type<{ args: AILabelSignature['Args'] }>().meta({
  title: 'Components/AILabel',
  component: AILabel,
  parameters: {
    docs: {
      description: {
        component:
          'An AI label marks content that AI generated or influenced. Its button opens an explanation of how AI was used: put it in the yielded `Content`, with any buttons in `Actions`. Components such as Tag, TextArea, Dropdown and DatePickerInput take an AI label in their `<:decorator>` block, which yields an `AILabel` already sized for them.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/ai-label.gts)',
      },
    },
  },
  args: {
    aiText: 'AI',
    size: 'md',
    kind: 'default',
    align: 'bottom',
    autoAlign: true,
    revertActive: false,
    onRevertClick: fn(),
  },
  argTypes: {
    size: {
      control: 'select',
      options: ['mini', '2xs', 'xs', 'sm', 'md', 'lg', 'xl'],
    },
    kind: { control: 'inline-radio', options: ['default', 'inline'] },
    align: {
      control: 'select',
      options: NewPopoverAlignments,
    },
  },
  render: (args) => <template>
    <AILabel
      @aiText={{args.aiText}}
      @textLabel={{args.textLabel}}
      @kind={{args.kind}}
      @size={{args.size}}
      @align={{args.align}}
      @autoAlign={{args.autoAlign}}
      @revertActive={{args.revertActive}}
      @revertLabel={{args.revertLabel}}
      @onRevertClick={{args.onRevertClick}}
      as |label|
    >
      <ExplainedLabel @label={{label}} />
    </AILabel>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'An `AILabel` is a button that opens an explanation of how AI was used. `@size` sets the button, `@aiText` its text, and `@align` where the callout opens.',
      },
    },
  },
  render: (args) => <template>
    <AILabel
      @aiText={{args.aiText}}
      @textLabel={{args.textLabel}}
      @kind={{args.kind}}
      @size={{args.size}}
      @align={{args.align}}
      @autoAlign={{args.autoAlign}}
      @revertActive={{args.revertActive}}
      @revertLabel={{args.revertLabel}}
      @onRevertClick={{args.onRevertClick}}
      as |label|
    >
      <ExplainedLabel @label={{label}}>
        <div class="ai-label-story__links">
          <a href="#">normal link</a>
          <Link @href="#">cds link</Link>
        </div>
      </ExplainedLabel>
    </AILabel>
  </template>,
});

Default.test(
  'opens the explanation from its button',
  async ({ canvas, userEvent }) => {
    const button = canvas.getByRole('button', { name: 'AI Show information' });

    await expect(button).toHaveClass(
      'cds--ai-label__button--md',
      'cds--ai-label__button--default',
    );
    await userEvent.click(button);
    await expect(button).toHaveAttribute('aria-expanded', 'true');
    await expect(canvas.getByText('Confidence score')).toBeVisible();
  },
);

export const Inline = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@kind="inline"` shows the AI text beside the icon in place of the icon-only button.',
      },
    },
  },
  args: {
    kind: 'inline',
  },
});

export const InlineWithContent = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@kind="inline"` with `@textLabel` shows that text after the AI text.',
      },
    },
  },
  args: {
    kind: 'inline',
    textLabel: 'Text goes here',
  },
});

InlineWithContent.test(
  'shows its text label next to the AI text',
  async ({ canvasElement }) => {
    const button = canvasElement.querySelector('.cds--ai-label__button');

    await expect(button).toHaveClass(
      'cds--ai-label__button--inline-with-content',
    );
    await expect(button).toHaveTextContent('AI Text goes here');
  },
);

export const Revert = meta.story({
  args: {
    revertActive: true,
  },
  parameters: {
    docs: {
      description: {
        story:
          'Once the user changes AI-generated content, `@revertActive` swaps the label for a button that reverts to the AI input, calling `@onRevertClick`.',
      },
    },
  },
});

Revert.test('calls onRevertClick', async ({ canvas, userEvent, args }) => {
  await userEvent.click(
    canvas.getByRole('button', { name: 'Revert to AI input' }),
  );
  await expect(args.onRevertClick).toHaveBeenCalled();
});
