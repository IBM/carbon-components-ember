import { expect, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import ShapeIndicator, { ShapeIndicatorKinds } from './shape-indicator.gts';

import '#storybook/styles/shape-indicator.css';

import type { ShapeIndicatorKind } from './shape-indicator.gts';

// "cautious" -> "Cautious", matching Carbon React's story labels.
const KINDS = ShapeIndicatorKinds.map((kind) => ({
  kind,
  label: kind.charAt(0).toUpperCase() + kind.slice(1),
}));

// The parity stories render every kind from the list above; the `kind` and
// `label` args only drive the single-indicator `Compact` story. (Typed as the
// union, not widened to `string`, so stories don't have to repeat the
// required arg.)
const meta = preview.meta({
  title: 'Preview/StatusIndicators/preview__ShapeIndicator',
  component: ShapeIndicator,
  parameters: {
    docs: {
      description: {
        component:
          'Shape indicators can take the form of failed, critical, high, medium, low, cautious, undefined, stable, informative, incomplete, and draft. They are useful for conveying status where color alone would not be accessible.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/shape-indicator.gts)',
      },
    },
  },
  argTypes: {
    align: {
      control: { type: 'select' },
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
    autoAlign: { control: { type: 'boolean' } },
    compact: { control: { type: 'boolean' } },
    label: { control: { type: 'text' } },
    kind: { control: false },
    shapeDescription: { control: { type: 'text' } },
    textSize: { control: { type: 'select' }, options: [12, 14] },
  },
  args: {
    kind: 'failed' as ShapeIndicatorKind,
    label: 'Failed',
  },
  render: (args) => <template>
    <div class="shape-indicator-story__column">
      {{#each KINDS as |k|}}
        <ShapeIndicator
          @kind={{k.kind}}
          @label={{k.label}}
          @align={{args.align}}
          @autoAlign={{args.autoAlign}}
          @compact={{args.compact}}
          @shapeDescription={{args.shapeDescription}}
          @textSize={{args.textSize}}
        />
      {{/each}}
    </div>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`ShapeIndicator` shows every kind with its label. `@textSize` takes 12, the default, or 14.',
      },
    },
  },
  args: {
    align: 'right',
    compact: false,
    shapeDescription: 'Shape',
    textSize: 12,
  },
});

export const DefaultWithTextSize14 = meta.story({
  args: {
    align: 'right',
    compact: false,
    shapeDescription: 'Shape',
    textSize: 14,
  },
  parameters: {
    docs: {
      description: {
        story:
          'Shape indicators have two text size options, 12 (default) and 14.',
      },
    },
  },
});

export const Compact = meta.story({
  args: {
    compact: true,
  },
  parameters: {
    docs: {
      description: {
        story:
          'When `@compact` is `true`, the shape indicator displays only the shape, with the label shown in a tooltip on hover/focus. `@shapeDescription` overrides the accessible name (defaults to `@label`).',
      },
    },
  },
  render: (args) => <template>
    <ShapeIndicator
      @kind={{args.kind}}
      @label={{args.label}}
      @align={{args.align}}
      @autoAlign={{args.autoAlign}}
      @compact={{args.compact}}
      @shapeDescription={{args.shapeDescription}}
      @textSize={{args.textSize}}
    />
  </template>,
});

Compact.test(
  'shows the label in a definition tooltip on focus',
  async ({ canvasElement, userEvent }) => {
    const trigger = canvasElement.querySelector<HTMLElement>(
      '.cds--shape-indicator__button',
    )!;
    const definition = canvasElement.ownerDocument.getElementById(
      trigger.getAttribute('aria-describedby')!,
    );

    await expect(definition).toHaveTextContent('Failed');
    await expect(trigger).toHaveAttribute('aria-expanded', 'false');

    await userEvent.tab();
    await expect(trigger).toHaveFocus();
    await expect(trigger).toHaveAttribute('aria-expanded', 'true');

    // If the trigger lost focus here, the next Tab would land on it again
    // and reopen the tooltip (#1241): say so instead.
    await expect(
      trigger.ownerDocument.activeElement,
      'the trigger kept focus until the second Tab',
    ).toBe(trigger);
    await userEvent.tab();
    // Focus leaves the page here, which Firefox can tell it of late.
    await waitFor(() =>
      expect(trigger).toHaveAttribute('aria-expanded', 'false'),
    );
  },
);
