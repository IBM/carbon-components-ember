import { expect, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import IconIndicator, { IconIndicatorKinds } from './icon-indicator.gts';

import { NewPopoverAlignments } from './popover.gts';

import '#storybook/styles/icon-indicator.css';

import type { IconIndicatorKind } from './icon-indicator.gts';

// Carbon React parity gaps: none. (React's `className` is covered by
// Ember's `...attributes`.)

// "caution-major" -> "Caution major", matching Carbon React's story labels.
const KINDS = IconIndicatorKinds.map((kind) => {
  const words = kind.replace('-', ' ');

  return { kind, label: words.charAt(0).toUpperCase() + words.slice(1) };
});

// The parity stories render every kind from the list above; the `kind` and
// `label` args only drive the single-indicator `Compact` story. (Typed as the
// union, not widened to `string`, so stories don't have to repeat the
// required arg.)
const meta = preview.meta({
  title: 'Preview/StatusIndicators/preview__IconIndicator',
  component: IconIndicator,
  parameters: {
    docs: {
      description: {
        component:
          'Icon indicators pair a status icon with a label to communicate the state of an item. They support the kinds `failed`, `caution-major`, `caution-minor`, `undefined`, `succeeded`, `normal`, `in-progress`, `incomplete`, `not-started`, `pending`, `unknown`, and `informative`.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/icon-indicator.gts)',
      },
    },
  },
  argTypes: {
    align: { control: { type: 'select' }, options: NewPopoverAlignments },
    autoAlign: { control: { type: 'boolean' } },
    compact: { control: { type: 'boolean' } },
    iconDescription: { control: { type: 'text' } },
    label: { control: { type: 'text' } },
    kind: { control: false },
    size: { control: { type: 'select' }, options: [16, 20] },
  },
  args: {
    kind: 'failed' as IconIndicatorKind,
    label: 'Failed',
  },
  render: (args) => <template>
    <div class="icon-indicator-story__column">
      {{#each KINDS as |k|}}
        <IconIndicator
          @kind={{k.kind}}
          @label={{k.label}}
          @align={{args.align}}
          @autoAlign={{args.autoAlign}}
          @compact={{args.compact}}
          @iconDescription={{args.iconDescription}}
          @size={{args.size}}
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
          'One `IconIndicator` for each `@kind`, with its `@label` beside the icon. `@size` is `16` or `20`, and `@compact` shows only the icon, with the label in a tooltip.',
      },
    },
  },
  args: {
    align: 'right',
    autoAlign: false,
    iconDescription: 'Icon',
    compact: false,
    size: 16,
  },
});

export const DefaultWithSize20 = meta.story({
  args: {
    align: 'top',
    autoAlign: true,
    compact: false,
    size: 20,
  },
  parameters: {
    docs: {
      description: {
        story:
          'Icon indicators have two size options, 16 (default) and 20. `@autoAlign` keeps the compact-mode tooltip within the viewport, moving it to another side when it would otherwise overflow.',
      },
    },
  },
});

export const Compact = meta.story({
  args: {
    iconDescription: 'Build failed',
    compact: true,
  },
  parameters: {
    docs: {
      description: {
        story:
          'When `@compact` is `true`, the icon indicator displays only the icon, with the label shown in a tooltip on hover/focus. Use `@iconDescription` to provide a different accessible name than `@label`.',
      },
    },
  },
  render: (args) => <template>
    <IconIndicator
      @kind={{args.kind}}
      @label={{args.label}}
      @align={{args.align}}
      @autoAlign={{args.autoAlign}}
      @compact={{args.compact}}
      @iconDescription={{args.iconDescription}}
      @size={{args.size}}
    />
  </template>,
});

Compact.test(
  'shows the label in a definition tooltip on hover',
  async ({ canvas, canvasElement, userEvent }) => {
    const trigger = canvas.getByRole('button', { name: 'Build failed' });
    const definition = canvasElement.ownerDocument.getElementById(
      trigger.getAttribute('aria-describedby')!,
    );

    await expect(definition).toHaveTextContent('Failed');
    await expect(trigger).toHaveAttribute('aria-expanded', 'false');

    // Ember re-renders after the event, so wait for the attribute to update.
    await userEvent.hover(trigger);
    await waitFor(() =>
      expect(trigger).toHaveAttribute('aria-expanded', 'true'),
    );

    // A rerender would leave the test holding a stale trigger (#1241).
    await expect(trigger.isConnected, 'the trigger is still rendered').toBe(
      true,
    );
    await userEvent.unhover(trigger);
    await waitFor(() =>
      expect(trigger).toHaveAttribute('aria-expanded', 'false'),
    );
  },
);
