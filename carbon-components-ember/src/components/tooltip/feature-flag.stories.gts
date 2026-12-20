import { expect } from 'storybook/test';

import { withFeatureFlags } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import Tooltip from '../tooltip.gts';
import { PopoverAlignments } from '../popover.gts';
import OverflowMenuVertical from '../icons/overflow-menu-vertical.ts';

import '#storybook/styles/tooltip/feature-flag.css';

import type { TooltipSignature } from '../tooltip.gts';

const meta = preview.type<{ args: TooltipSignature['Args'] }>().meta({
  title: 'Components/Tooltip/Feature Flag',
  component: Tooltip,
  decorators: [withFeatureFlags],
  parameters: {
    docs: {
      description: {
        component:
          "With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions a tooltip, so an ancestor doesn't clip it. The flag changes nothing with `@autoAlign` or the `enable-v12-autoalign` flag, which position it that way already and also move it to stay in the viewport. This page turns every flag on, as Carbon React's does.",
      },
    },
    controls: { include: ['align', 'label', 'description'] },
  },
  args: {
    align: 'bottom',
    label: 'Options',
  },
  argTypes: {
    align: { control: 'select', options: PopoverAlignments },
    label: { control: 'text' },
    description: { control: 'text' },
  },
});

export const FloatingStyles = meta.story({
  render: (args) => <template>
    <div class="tooltip-feature-flag-story__centered">
      <Tooltip
        @label={{args.label}}
        @description={{args.description}}
        @align={{args.align}}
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
    </div>
  </template>,
});

FloatingStyles.test(
  'gets the flags from FeatureFlags',
  async ({ canvasElement }) => {
    await expect(
      canvasElement.querySelector('.cds--popover-container'),
    ).toHaveClass('cds--popover--auto-align');
  },
);
