import { concat } from '@ember/helper';
import { withFeatureFlags } from '#storybook/decorators.gts';
import {
  SELECTION_ROWS,
  WithLayer,
} from '#storybook/fixtures/structured-list.gts';
import preview from '#storybook/preview.ts';
import StructuredListBody from './structured-list-body.gts';
import StructuredListCell from './structured-list-cell.gts';
import StructuredListHead from './structured-list-head.gts';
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
    <StructuredListWrapper
      @selection={{true}}
      @isCondensed={{args.isCondensed}}
      aria-label={{args.aria-label}}
      as |StructuredListRow|
    >
      <StructuredListHead>
        <StructuredListRow @head={{true}} @selection={{true}}>
          <StructuredListCell @head={{true}}>Environment</StructuredListCell>
          <StructuredListCell @head={{true}}>Region</StructuredListCell>
          <StructuredListCell @head={{true}}>Purpose</StructuredListCell>
        </StructuredListRow>
      </StructuredListHead>
      <StructuredListBody>
        {{#each SELECTION_ROWS as |row index|}}
          <StructuredListRow
            @id={{concat "row-" index}}
            @selection={{true}}
            as |StructuredListInput|
          >
            <StructuredListCell>{{row.environment}}</StructuredListCell>
            <StructuredListCell>{{row.region}}</StructuredListCell>
            <StructuredListCell>{{row.purpose}}</StructuredListCell>
            <StructuredListInput
              title={{row.environment}}
              name="row-0"
              aria-label={{row.environment}}
            />
          </StructuredListRow>
        {{/each}}
      </StructuredListBody>
    </StructuredListWrapper>
  </template>,
});

export const WithBackgroundLayer = meta.story({
  render: (args: StoryArgs) => <template>
    <WithLayer as |layer|>
      <StructuredListWrapper
        @selection={{true}}
        @isCondensed={{args.isCondensed}}
        aria-label={{args.aria-label}}
        as |StructuredListRow|
      >
        <StructuredListHead>
          <StructuredListRow @head={{true}} @selection={{true}}>
            <StructuredListCell @head={{true}}>Environment</StructuredListCell>
            <StructuredListCell @head={{true}}>Region</StructuredListCell>
            <StructuredListCell @head={{true}}>Purpose</StructuredListCell>
          </StructuredListRow>
        </StructuredListHead>
        <StructuredListBody>
          {{#each SELECTION_ROWS as |row index|}}
            <StructuredListRow
              @id={{concat "layer-" layer "-row-" index}}
              @selection={{true}}
              as |StructuredListInput|
            >
              <StructuredListCell>{{row.environment}}</StructuredListCell>
              <StructuredListCell>{{row.region}}</StructuredListCell>
              <StructuredListCell>{{row.purpose}}</StructuredListCell>
              <StructuredListInput
                title={{row.environment}}
                name={{concat "layer-" layer "-row-0"}}
                aria-label={{row.environment}}
              />
            </StructuredListRow>
          {{/each}}
        </StructuredListBody>
      </StructuredListWrapper>
    </WithLayer>
  </template>,
});
