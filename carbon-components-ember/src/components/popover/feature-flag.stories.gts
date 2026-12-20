import { trackedObject } from '@ember/reactive/collections';
import { expect, fn } from 'storybook/test';

import { withFeatureFlags } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import Popover, { NewPopoverAlignments } from '../popover.gts';
import CheckboxIcon from '../icons/checkbox.ts';

import '#storybook/styles/popover/feature-flag.css';

import type { PopoverSignature } from '../popover.gts';

const meta = preview.meta({
  title: 'Components/Popover/Feature Flag',
  component: Popover,
  decorators: [withFeatureFlags],
  parameters: {
    docs: {
      description: {
        component:
          'With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions a popover, so an ancestor doesn\'t clip it. The flag changes nothing with `@autoAlign` or the `enable-v12-autoalign` flag, which position it that way already and also move it to stay in the viewport. This page turns every flag on, as Carbon React\'s does. To turn on just this one:\n\n```hbs\n<FeatureFlags @enableV12DynamicFloatingStyles={{true}}>\n  <Popover @open={{this.open}} as |PopoverContent trigger|>\n    <button type="button" {{trigger}} {{on "click" this.toggle}}>Toggle</button>\n    <PopoverContent>The content that is revealed by interacting with the Toggle button</PopoverContent>\n  </Popover>\n</FeatureFlags>\n```',
      },
    },
    controls: {
      include: [
        'align',
        'alignmentAxisOffset',
        'backgroundToken',
        'border',
        'dropShadow',
        'highContrast',
        'onRequestClose',
        'open',
      ],
    },
  },
  args: {
    align: 'bottom' as const,
    alignmentAxisOffset: 0,
    backgroundToken: 'layer' as const,
    border: false,
    dropShadow: true,
    highContrast: false,
    open: true,
    onRequestClose: fn(),
  },
  argTypes: {
    align: { control: 'select', options: NewPopoverAlignments },
    alignmentAxisOffset: { control: 'number' },
    backgroundToken: { control: 'select', options: ['layer', 'background'] },
  },
});

export const FloatingStyles = meta.story({
  render: (args: PopoverSignature['Args']) => {
    const state = trackedObject({ open: args.open ?? true });

    const toggle = () => {
      state.open = !state.open;
    };

    const close = () => {
      state.open = false;
      args.onRequestClose?.();
    };

    return <template>
      <div class="popover-feature-flag-story__centered">
        <Popover
          @open={{state.open}}
          @align={{args.align}}
          @alignmentAxisOffset={{args.alignmentAxisOffset}}
          @backgroundToken={{args.backgroundToken}}
          @border={{args.border}}
          @dropShadow={{args.dropShadow}}
          @highContrast={{args.highContrast}}
          @onRequestClose={{close}}
          as |PopoverContent trigger|
        >
          <button
            type="button"
            class="popover-feature-flag-story__trigger"
            aria-label="Checkbox"
            aria-expanded={{if state.open "true" "false"}}
            {{on "click" toggle}}
            {{trigger}}
          >
            <CheckboxIcon />
          </button>
          <PopoverContent class="popover-feature-flag-story__content">
            <p
              class="popover-feature-flag-story__title cds--type-heading-compact-01"
            >
              This popover uses autoAlign
            </p>
            <p class="cds--type-body-compact-01">
              Scroll the container up, down, left or right to observe how the
              popover will automatically change its position in attempt to stay
              within the viewport. This works on initial render in addition to
              on scroll.
            </p>
          </PopoverContent>
        </Popover>
      </div>
    </template>;
  },
});

FloatingStyles.test(
  'gets the flags from FeatureFlags',
  async ({ canvasElement }) => {
    await expect(
      canvasElement.querySelector('.cds--popover-container'),
    ).toHaveClass('cds--popover--auto-align');
  },
);
