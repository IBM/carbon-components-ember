import { fn } from 'storybook/test';

import { tracked } from '@glimmer/tracking';
import { withFeatureFlags } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import Toggle from '../toggle.gts';

import '#storybook/styles/toggle/feature-flag.scss';

import type { ToggleSignature } from '../toggle.gts';

const meta = preview.type<{ args: ToggleSignature['Args'] }>().meta({
  title: 'Components/Toggle/Feature Flag',
  component: Toggle,
  decorators: [withFeatureFlags],
  parameters: {
    docs: {
      description: {
        component:
          "With Carbon's `enable-v12-toggle-reduced-label-spacing` Sass flag, the toggle sits closer to its label. It's a Sass flag, so this page compiles Carbon's toggle styles with it on for the story, as Carbon React's does. This page turns every flag on, as Carbon React's does.",
      },
    },
  },
  argTypes: {
    size: { control: 'radio', options: ['sm', 'md'] },
  },
  args: {
    defaultToggled: true,
    disabled: false,
    hideLabel: false,
    id: 'toggle-3',
    labelA: 'Off',
    labelB: 'On',
    labelText: 'Label',
    readOnly: false,
    size: 'md',
    toggled: true,
    onToggle: fn(),
  },
});

// As Carbon React's, controlled: `toggled` sets its state, and a click
// changes it.
export const _Toggle = meta.story({
  render: (args) => {
    const toggled = tracked(args.toggled);

    const onToggle = (checked: boolean) => {
      toggled.value = checked;
      args.onToggle?.(checked);
    };

    return <template>
      <div class="toggle-feature-flag-story__v12">
        <Toggle
          @id={{args.id}}
          @labelText={{args.labelText}}
          @labelA={{args.labelA}}
          @labelB={{args.labelB}}
          @defaultToggled={{args.defaultToggled}}
          @toggled={{toggled.value}}
          @hideLabel={{args.hideLabel}}
          @size={{args.size}}
          @disabled={{args.disabled}}
          @readOnly={{args.readOnly}}
          @onToggle={{onToggle}}
        />
      </div>
    </template>;
  },
});
