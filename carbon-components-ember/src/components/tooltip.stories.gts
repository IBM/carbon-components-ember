import { modifier } from 'ember-modifier';
import { RenderStory } from 'ember-storybook';
import { expect, waitFor } from 'storybook/test';

import { skipLabelInName } from '#storybook/a11y.ts';
import preview from '#storybook/preview.ts';
import Button from './button.gts';
import Tooltip from './tooltip.gts';
import { PopoverAlignments } from './popover.gts';
import OverflowMenuVertical from './icons/overflow-menu-vertical.ts';

import type { TooltipSignature } from './tooltip.gts';
import '#storybook/styles/tooltip.css';

// Parity with Carbon React's Tooltip stories (Default, Alignment,
// ExperimentalAutoAlign, Duration): React's `Default` is the
// `IconTrigger` story here; the existing `Default` keeps a plain text
// button.

const scrollIntoView = modifier((element: HTMLElement) => {
  element.scrollIntoView({ block: 'center', inline: 'center' });
});

const meta = preview.meta({
  title: 'Components/Tooltip',
  component: Tooltip,
  parameters: {
    docs: {
      description: {
        component:
          "Tooltips display additional information upon hover or focus. The information should be contextual, useful, and nonessential. A tooltip is attached to the element yielded in its default block and shows after a short delay on hover, or immediately on keyboard focus. Pressing `Escape` dismisses it.\n\nUse `@label` when the tooltip names the trigger (exposed as `aria-labelledby`), or `@description` when it adds extra information (exposed as `aria-describedby`). Put the block's `trigger` modifier on the trigger, so the name follows it if the element is replaced; without it, the first element in the block gets it. For rich content, use the `:content` block instead. Placement is controlled with `@align`.",
      },
    },
  },
  argTypes: {
    align: { control: 'select', options: PopoverAlignments },
  },
  args: {
    label: 'Occasionally, services are updated in a specified time window.',
    align: 'bottom',
  },
  // Leave room around the trigger so the popover stays inside the canvas.
  decorators: [
    (Story, context) => <template>
      <div class="tooltip-story__padded">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  render: (args) => <template>
    <Tooltip
      @label={{args.label}}
      @align={{args.align}}
      @defaultOpen={{args.defaultOpen}}
      @highContrast={{args.highContrast}}
      @dropShadow={{args.dropShadow}}
      as |trigger|
    >
      <button {{trigger}} class="cds--btn cds--btn--primary" type="button">
        Hover or focus me
      </button>
    </Tooltip>
  </template>,
});

export const Default = meta.story({
  parameters: { a11y: skipLabelInName },
});

export const Open = meta.story({
  parameters: { a11y: skipLabelInName },
  args: {
    defaultOpen: true,
  },
});

export const AlignTop = meta.story({
  parameters: { a11y: skipLabelInName },
  args: {
    align: 'top',
    defaultOpen: true,
  },
});

Default.test(
  'shows on focus and hides on Escape',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const tooltip = canvasElement.querySelector('[role="tooltip"]')!;
    await expect(tooltip).toHaveAttribute('aria-hidden', 'true');
    await userEvent.tab();
    // `@label` names the trigger, as in Carbon React.
    await expect(
      canvas.getByRole('button', { name: args.label }),
    ).toHaveFocus();
    await waitFor(() =>
      expect(tooltip).toHaveAttribute('aria-hidden', 'false'),
    );
    await userEvent.keyboard('{Escape}');
    await waitFor(() => expect(tooltip).toHaveAttribute('aria-hidden', 'true'));
  },
);

// Carbon React's Default story: an icon-only button named by the tooltip.
export const IconTrigger = meta.story({
  args: {
    label: 'Options',
    closeOnActivation: false,
  },
  render: (args: TooltipSignature['Args']) => <template>
    <Tooltip
      @label={{args.label}}
      @align={{args.align}}
      @closeOnActivation={{args.closeOnActivation}}
      as |trigger|
    >
      <button
        {{trigger}}
        class="cds--btn cds--btn--ghost cds--btn--icon-only"
        type="button"
      >
        <OverflowMenuVertical @size="16" @svgClass="cds--btn__icon" />
      </button>
    </Tooltip>
  </template>,
});

export const Alignment = meta.story({
  parameters: { a11y: skipLabelInName },
  args: {
    label: 'Tooltip alignment',
    align: 'bottom-left',
  },
  render: (args: TooltipSignature['Args']) => <template>
    <Tooltip @label={{args.label}} @align={{args.align}} as |trigger|>
      <Button {{trigger}} @kind="secondary">This button has a tooltip</Button>
    </Tooltip>
  </template>,
});

// `@description` adds extra information (`aria-describedby`) instead of
// naming the trigger.
export const Description = meta.story({
  args: {
    label: undefined,
    description:
      'Occasionally, services are updated in a specified time window to ensure no down time for customers.',
  },
  render: (args: TooltipSignature['Args']) => <template>
    <Tooltip
      @description={{args.description}}
      @align={{args.align}}
      as |trigger|
    >
      <Button {{trigger}} @kind="secondary">Large text</Button>
    </Tooltip>
  </template>,
});

// The `:content` block renders rich content.
export const CustomContent = meta.story({
  args: {
    align: 'right',
    dropShadow: true,
    highContrast: false,
  },
  render: (args: TooltipSignature['Args']) => <template>
    <Tooltip
      @align={{args.align}}
      @dropShadow={{args.dropShadow}}
      @highContrast={{args.highContrast}}
    >
      <:default as |trigger|><Button {{trigger}} @kind="secondary">Low contrast</Button></:default>
      <:content><strong>Custom</strong> content</:content>
    </Tooltip>
  </template>,
});

// When `@autoAlign` is set, the tooltip moves to a side that fits in the
// viewport (or `@autoAlignBoundary`), and keeps doing so as the page scrolls.
export const ExperimentalAutoAlign = meta.story({
  args: {
    label:
      'Scroll the container up, down, left or right to observe how the tooltip will automatically change its position in attempt to stay within the viewport. This works on initial render in addition to on scroll.',
    align: 'top',
    autoAlign: true,
  },
  parameters: {
    a11y: skipLabelInName,
    docs: { story: { inline: false, iframeHeight: '400px' } },
  },
  render: (args: TooltipSignature['Args']) => <template>
    <div class="tooltip-story__scroll-area">
      <Tooltip
        @label={{args.label}}
        @align={{args.align}}
        @autoAlign={{args.autoAlign}}
        as |trigger|
      >
        <Button {{trigger}} {{scrollIntoView}}>This button has a tooltip</Button>
      </Tooltip>
    </div>
  </template>,
});

// `@enterDelayMs` and `@leaveDelayMs` control how long the tooltip waits
// before showing and hiding on hover.
export const Duration = meta.story({
  parameters: { a11y: skipLabelInName },
  args: {
    label: 'Label one',
    enterDelayMs: 0,
    leaveDelayMs: 300,
  },
  render: (args: TooltipSignature['Args']) => <template>
    <Tooltip
      @label={{args.label}}
      @align={{args.align}}
      @enterDelayMs={{args.enterDelayMs}}
      @leaveDelayMs={{args.leaveDelayMs}}
      as |trigger|
    >
      <Button {{trigger}}>This button has a tooltip</Button>
    </Tooltip>
  </template>,
});

Duration.test(
  'shows on hover and hides after the leave delay',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const tooltip = canvasElement.querySelector('[role="tooltip"]')!;
    const trigger = canvas.getByRole('button', { name: args.label });
    await userEvent.hover(trigger);
    await waitFor(() =>
      expect(tooltip).toHaveAttribute('aria-hidden', 'false'),
    );
    await userEvent.unhover(trigger);
    await waitFor(() => expect(tooltip).toHaveAttribute('aria-hidden', 'true'));
  },
);
