import preview from '#storybook/preview.ts';
import Button from './button.gts';
import FeatureFlags from './feature-flags.gts';
import Popover from './popover.gts';

import '#storybook/styles/feature-flags.css';

import type { FeatureFlagsSignature } from './feature-flags.gts';

// Carbon React parity gaps: its page is documentation only, and has no story.

const meta = preview.type<{ args: FeatureFlagsSignature['Args'] }>().meta({
  title: 'Getting Started/Feature Flags',
  component: FeatureFlags,
  parameters: {
    docs: {
      description: {
        component: `Carbon's feature flags turn on behaviour that's off by default, such as what becomes the default in Carbon v12. The app's flags are the \`carbon.feature-flags\` service's: \`enable('enable-v12-release')\` in the application route turns that flag on everywhere.

\`FeatureFlags\` sets flags for the components in its block only, over the flags around it: the \`FeatureFlags\` it's in, else the app's. It renders no element, and its flags reach what a \`Portal\` or a \`Menu\` renders elsewhere, as in Carbon React. \`enableV12Release\` turns on every v12 flag at once.

\`\`\`hbs
<FeatureFlags @enableV12Autoalign={{true}}>
  <Tooltip @label="Copied">...</Tooltip>
</FeatureFlags>
\`\`\`

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/feature-flags.gts)`,
      },
    },
  },
  args: {
    enableV12Release: true,
  },
  argTypes: {
    enableV12Release: { control: { type: 'boolean' } },
  },
});

export const Default = meta.story({
  parameters: {
    controls: { include: ['enableV12Release'] },
    docs: {
      description: {
        story:
          "The popover on the right is in a `FeatureFlags` with `@enableV12Release`, which drops the popover's caret, as in Carbon v12. The one on the left keeps the app's flags.",
      },
    },
  },
  render: (args) => <template>
    <div class="feature-flags-story__row">
      <Popover @open={{true}} @align="bottom-start" as |PopoverContent trigger|>
        <Button @kind="tertiary" {{trigger}}>App's flags</Button>
        <PopoverContent class="feature-flags-story__content">
          With a caret
        </PopoverContent>
      </Popover>
      <FeatureFlags @enableV12Release={{args.enableV12Release}}>
        <Popover
          @open={{true}}
          @align="bottom-start"
          as |PopoverContent trigger|
        >
          <Button @kind="tertiary" {{trigger}}>In FeatureFlags</Button>
          <PopoverContent class="feature-flags-story__content">
            Without one
          </PopoverContent>
        </Popover>
      </FeatureFlags>
    </div>
  </template>,
});
