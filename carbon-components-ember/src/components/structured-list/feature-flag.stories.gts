import { concat } from '@ember/helper';
import { withFeatureFlags } from '#storybook/decorators.gts';
import {
  SelectionList,
  WithLayer,
} from '#storybook/fixtures/structured-list.gts';
import preview from '#storybook/preview.ts';
import StructuredListWrapper from './structured-list-wrapper.gts';

type StoryArgs = {
  'aria-label': string;
  isCondensed: boolean;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/StructuredList/Feature Flag',
  component: StructuredListWrapper,
  decorators: [withFeatureFlags],
  parameters: {
    docs: {
      description: {
        component:
          "A selectable list with its radio icons column, which Carbon's `enable-v12-structured-list-visible-icons` Sass flag keeps visible. Storybook's Carbon styles are compiled without it, as Carbon React's are. This page turns every flag on, as Carbon React's does.",
      },
    },
    controls: { include: ['aria-label', 'isCondensed'] },
  },
  args: {
    'aria-label': 'Deployment environments',
    isCondensed: false,
  },
  argTypes: {
    'aria-label': { control: 'text' },
    isCondensed: { control: 'boolean' },
  },
});

export const Selection = meta.story({
  render: (args: StoryArgs) => <template>
    <SelectionList
      @prefix=""
      @ariaLabel={{args.aria-label}}
      @isCondensed={{args.isCondensed}}
      @radioIcons={{true}}
    />
  </template>,
});

export const WithBackgroundLayer = meta.story({
  render: (args: StoryArgs) => <template>
    <WithLayer as |layer|>
      <SelectionList
        @prefix={{concat "layer-" layer "-"}}
        @ariaLabel={{args.aria-label}}
        @isCondensed={{args.isCondensed}}
        @radioIcons={{true}}
      />
    </WithLayer>
  </template>,
});
