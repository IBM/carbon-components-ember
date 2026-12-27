import { modifier } from 'ember-modifier';
import { RenderStory } from 'ember-storybook';
import { expect, waitFor } from 'storybook/test';

import { skipLabelInName } from '#storybook/a11y.ts';
import preview from '#storybook/preview.ts';
import Button from './button.gts';
import Tooltip from './tooltip.gts';
import { PopoverAlignments } from './popover.gts';
import OverflowMenuVertical from './icons/overflow-menu-vertical.ts';
import guide from './tooltip.guide.md?raw';

import '#storybook/styles/tooltip.css';

import type { TooltipSignature } from './tooltip.gts';

// Parity with Carbon React's Tooltip stories (Default, Alignment,
// ExperimentalAutoAlign, Duration).

const scrollIntoView = modifier((element: HTMLElement) => {
  element.scrollIntoView({ block: 'center', inline: 'center' });
});

const meta = preview.meta({
  title: 'Components/Tooltip',
  component: Tooltip,
  parameters: {
    guide,
    docs: {
      description: {
        component:
          "Tooltips display additional information upon hover or focus. The information should be contextual, useful, and nonessential. A tooltip is attached to the element yielded in its default block and shows after a short delay on hover, or immediately on keyboard focus. Pressing `Escape` dismisses it.\n\nUse `@label` when the tooltip names the trigger (exposed as `aria-labelledby`), or `@description` when it adds extra information (exposed as `aria-describedby`). Put the block's `trigger` modifier on the trigger, so the name follows it if the element is replaced; without it, the first element in the block gets it. For rich content, use the `:content` block instead. Placement is controlled with `@align`.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/tooltip.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/tooltip/usage) | [Accessibility](https://www.carbondesignsystem.com/components/tooltip/accessibility)",
      },
    },
  },
  argTypes: {
    align: { control: 'select', options: PopoverAlignments },
  },
  args: {
    label: 'Options',
    align: 'top',
  },
  // Leave room around the trigger so the popover stays inside the canvas.
  decorators: [
    (Story, context) => <template>
      <div class="tooltip-story__padded">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  // As Carbon React's Default: an icon-only button the tooltip names.
  render: (args) => <template>
    <Tooltip
      @label={{args.label}}
      @align={{args.align}}
      @defaultOpen={{args.defaultOpen}}
      @highContrast={{args.highContrast}}
      @dropShadow={{args.dropShadow}}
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

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`Tooltip` shows brief, non-interactive information for the interactive element it yields `trigger` to. `@label` names the trigger, and `@description` adds secondary information to it. For interactive content, use `Toggletip`.',
      },
    },
  },
  args: {
    closeOnActivation: false,
  },
});

export const Open = meta.story({
  args: {
    align: 'bottom',
    defaultOpen: true,
  },
});

export const AlignTop = meta.story({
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

export const Alignment = meta.story({
  // As Carbon React's story: `@label` names a button with its own text.
  // `@description` suits that trigger (see Description).
  parameters: {
    a11y: skipLabelInName,
    docs: {
      description: {
        story:
          '`@align` places the tooltip relative to its trigger, such as `top` or `bottom`, and `-left` or `-right` moves the caret towards that edge.',
      },
    },
  },
  args: {
    label: 'Tooltip alignment',
    align: 'bottom-left',
  },
  render: (args: TooltipSignature['Args']) => <template>
    <Tooltip
      @label={{args.label}}
      @align={{args.align}}
      @dropShadow={{args.dropShadow}}
      as |trigger|
    >
      <Button {{trigger}}>This button has a tooltip</Button>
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
      <Button {{trigger}}>Large text</Button>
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
      <:default as |trigger|><Button {{trigger}}>Low contrast</Button></:default>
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
    // As Carbon React's story: `@label` names a button with its own text.
    // `@description` suits that trigger (see Description).
    a11y: skipLabelInName,
    docs: { story: { inline: false, iframeHeight: '400px' } },
  },
  render: (args: TooltipSignature['Args']) => <template>
    <div class="tooltip-story__scroll-area">
      <Tooltip
        @label={{args.label}}
        @align={{args.align}}
        @autoAlign={{args.autoAlign}}
        @dropShadow={{args.dropShadow}}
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
  // As Carbon React's story: `@label` names a button with its own text.
  // `@description` suits that trigger (see Description).
  parameters: {
    a11y: skipLabelInName,
    docs: {
      description: {
        story:
          '`@enterDelayMs` is how long the tooltip waits before it shows, `@leaveDelayMs` before it hides. They default to 100ms and 300ms.',
      },
    },
  },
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
      @dropShadow={{args.dropShadow}}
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
