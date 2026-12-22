import { trackedObject } from '@ember/reactive/collections';
import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import { WithLayers, withFeatureFlags } from '#storybook/decorators.gts';
import { ExplainedLabel } from '#storybook/fixtures/ai-label.gts';
import {
  CLICKABLE_ARGS,
  EXPANDABLE_ARGS,
  MULTI_SELECT_TILES,
  SELECTABLE_ARGS,
} from '#storybook/fixtures/tile.ts';
import preview from '#storybook/preview.ts';
import Button from '../button.gts';
import Layer from '../layer.gts';
import RadioTile from '../radio-tile.gts';
import TextInput from '../text-input.gts';
import Tile from '../tile.gts';
import ClickableTile from './clickable-tile.gts';
import ExpandableTile from './expandable-tile.gts';
import SelectableTile from './selectable-tile.gts';
import TileAboveTheFoldContent from './tile-above-the-fold-content.gts';
import TileBelowTheFoldContent from './tile-below-the-fold-content.gts';
import TileGroup from './tile-group.gts';

import '#storybook/styles/tile/feature-flag.scss';

import type { TileStoryArgs } from '#storybook/fixtures/tile.ts';
import type { Decorator } from 'ember-storybook';
import type { Value } from '../radio-tile.gts';

type TileEvent = MouseEvent | KeyboardEvent;

// Carbon's tile styles as Carbon React's page compiles them, with tile
// contrast: a border on each tile, and every RadioTile's icon shown.
const withTileContrast: Decorator = (Story, context) => <template>
  <div class="tile-feature-flag-story__preview">
    <RenderStory @story={{Story}} @args={{context.args}} />
  </div>
</template>;

const meta = preview.type<{ args: TileStoryArgs }>().meta({
  title: 'Components/Tile/Feature Flag',
  component: Tile,
  subcomponents: {
    ClickableTile,
    SelectableTile,
    ExpandableTile,
    RadioTile,
    TileGroup,
    TileAboveTheFoldContent,
    TileBelowTheFoldContent,
  },
  decorators: [withTileContrast, withFeatureFlags],
  parameters: {
    docs: {
      description: {
        component:
          "With `enable-v12-tile-default-icons`, a `ClickableTile` without `@renderIcon` shows an arrow, and an error icon while disabled. With `enable-v12-tile-radio-icons`, a `RadioTile` shows a radio button in place of its checkmark. Carbon's stylesheet shows it on tiles that aren't selected only when compiled with that flag, or with tile contrast, in Sass. This page turns every flag on and compiles its tiles' styles with tile contrast, as Carbon React's does.\n\n[Usage guidelines](https://carbondesignsystem.com/components/tile/usage/#feature-flags)",
      },
    },
  },
  args: {
    onClick: fn(),
    onKeyDown: fn(),
    onKeyUp: fn(),
  },
});

export const Clickable = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'With `enable-v12-tile-default-icons`, a `ClickableTile` without `@renderIcon` shows an arrow, and an error icon while `@disabled`.',
      },
    },
  },
  args: CLICKABLE_ARGS,
  render: (args: TileStoryArgs) => <template>
    <ClickableTile
      @clicked={{args.clicked}}
      @disabled={{args.disabled}}
      @href={{args.href}}
      id="clickable-tile-1"
      rel={{args.rel}}
      title={{args.title}}
      {{on "click" args.onClick}}
      {{on "keydown" args.onKeyDown}}
    >
      Clickable Tile
    </ClickableTile>
  </template>,
});

Clickable.test('shows an icon of its own', async ({ canvasElement }) => {
  await expect(
    canvasElement.querySelector('#clickable-tile-1 svg'),
  ).toHaveClass('cds--tile--icon');
});

Clickable.test(
  'shows an error icon while disabled',
  { args: { disabled: true } },
  async ({ canvasElement }) => {
    await expect(
      canvasElement.querySelector('#clickable-tile-1 svg'),
    ).toHaveClass('cds--tile--disabled-icon');
  },
);

export const ClickableWithLayer = Clickable.extend({
  render: (args: TileStoryArgs) => <template>
    <WithLayers as |layer|>
      <ClickableTile
        @clicked={{args.clicked}}
        @disabled={{args.disabled}}
        @href={{args.href}}
        id="clickable-tile-{{layer}}"
        rel={{args.rel}}
        title={{args.title}}
        {{on "click" args.onClick}}
        {{on "keydown" args.onKeyDown}}
      >
        Clickable Tile
      </ClickableTile>
    </WithLayers>
  </template>,
  parameters: {
    docs: {
      description: {
        story:
          'The tile takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const Selectable = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `SelectableTile` toggles `@selected` on a click, Enter or Space, and calls `@onChange`.',
      },
    },
  },
  args: { ...SELECTABLE_ARGS, onChange: fn() },
  render: (args: TileStoryArgs) => {
    const state = trackedObject({ selected: args.selected });

    const onChange = (event: TileEvent, selected?: boolean, id?: string) => {
      state.selected = selected;
      args.onChange?.(event, selected, id);
    };

    return <template>
      <SelectableTile
        @disabled={{args.disabled}}
        @id="selectable-tile-1"
        @onChange={{onChange}}
        @selected={{state.selected}}
        @tabIndex={{args.tabIndex}}
        @title={{args.title}}
        {{on "click" args.onClick}}
        {{on "keydown" args.onKeyDown}}
      >
        Selectable
      </SelectableTile>
    </template>;
  },
});

export const MultiSelect = Selectable.extend({
  parameters: {
    docs: {
      description: {
        story:
          'Several `SelectableTile`s in a group, each with its own `@selected`.',
      },
    },
  },
  render: (args: TileStoryArgs) => {
    const tiles = MULTI_SELECT_TILES.map((tile) =>
      trackedObject({ ...tile, selected: args.selected }),
    );

    const onChange = (event: TileEvent, selected?: boolean, id?: string) => {
      const tile = tiles.find((candidate) => candidate.id === id);

      if (tile) {
        tile.selected = selected;
      }

      args.onChange?.(event, selected, id);
    };

    return <template>
      <div role="group" aria-label="selectable tiles">
        {{#each tiles as |tile|}}
          <SelectableTile
            @disabled={{args.disabled}}
            @id={{tile.id}}
            @onChange={{onChange}}
            @selected={{tile.selected}}
            @tabIndex={{args.tabIndex}}
            @title={{args.title}}
            {{on "click" args.onClick}}
            {{on "keydown" args.onKeyDown}}
          >
            {{tile.label}}
          </SelectableTile>
        {{/each}}
      </div>
    </template>;
  },
});

// `@valueSelected` is the selected tile's value, so the story keeps it and
// changes it on `@onChange`.
export const Radio = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'With `enable-v12-tile-radio-icons`, a `RadioTile` shows a radio button in place of its checkmark, filled on the tile that `@valueSelected` names.',
      },
    },
  },
  args: {
    disabled: false,
    legend: 'Radio Tile Group',
    name: 'radio tile group',
    required: false,
    valueSelected: 'radio-tile-2',
    onChange: fn(),
  },
  argTypes: {
    valueSelected: {
      control: 'select',
      options: ['radio-tile-1', 'radio-tile-2', 'radio-tile-3'],
    },
  },
  render: (args: TileStoryArgs) => {
    const state = trackedObject({ selected: args.valueSelected });
    const name = args.name ?? 'radio tile group';

    const onChange = (
      value: Value | undefined,
      groupName: string | undefined,
      event: Event,
    ) => {
      state.selected = value;
      args.onChange?.(value, groupName, event);
    };

    return <template>
      <TileGroup
        @name={{name}}
        @legend={{args.legend}}
        @disabled={{args.disabled}}
        @required={{args.required}}
        @valueSelected={{state.selected}}
        @onChange={{onChange}}
        as |RadioTile|
      >
        <RadioTile
          @id="radio-tile-1"
          @value="radio-tile-1"
          class="tile-feature-flag-story__radio-tile"
        >
          Option 1
        </RadioTile>
        <RadioTile
          @id="radio-tile-2"
          @value="radio-tile-2"
          class="tile-feature-flag-story__radio-tile"
        >
          Option 2
        </RadioTile>
        <RadioTile @id="radio-tile-3" @value="radio-tile-3" @disabled={{true}}>
          Option 3
        </RadioTile>
      </TileGroup>
    </template>;
  },
});

Radio.test(
  "shows each tile's radio button, filled on the selected one",
  async ({ canvas, canvasElement, userEvent, args }) => {
    const icon = (id: string) =>
      canvasElement.querySelector(`label[for="${id}"] .cds--tile__checkmark`);
    // A checked radio button draws a dot in its ring, a second path.
    const filled = (id: string) =>
      icon(id)?.querySelectorAll('path').length === 2;

    await expect(icon('radio-tile-1')).toHaveStyle({ opacity: '1' });
    await expect(filled('radio-tile-1')).toBe(false);
    await expect(filled('radio-tile-2')).toBe(true);
    await userEvent.click(canvas.getByText('Option 1'));
    await expect(args.onChange).toHaveBeenCalledWith(
      'radio-tile-1',
      'radio tile group',
      expect.anything(),
    );
    await expect(filled('radio-tile-1')).toBe(true);
    await expect(filled('radio-tile-2')).toBe(false);
  },
);

// Each layer's group keeps its own selection, by its name.
export const RadioWithLayer = Radio.extend({
  argTypes: {
    valueSelected: {
      control: 'select',
      options: ['radio-tile-1', 'radio-tile-2'],
    },
  },
  render: (args: TileStoryArgs) => {
    const selected = trackedObject<Record<string, Value | undefined>>({});

    const nameOf = (layer: number) =>
      `${args.name ?? 'radio tile group'} ${layer}`;

    const selectedIn = (name: string) =>
      name in selected ? selected[name] : args.valueSelected;

    const onChange = (
      value: Value | undefined,
      name: string | undefined,
      event: Event,
    ) => {
      if (name !== undefined) {
        selected[name] = value;
      }

      args.onChange?.(value, name, event);
    };

    return <template>
      <WithLayers as |layer|>
        {{#let (nameOf layer) as |name|}}
          <TileGroup
            @name={{name}}
            @legend={{args.legend}}
            @disabled={{args.disabled}}
            @required={{args.required}}
            @valueSelected={{selectedIn name}}
            @onChange={{onChange}}
            as |RadioTile|
          >
            <RadioTile
              @id="radio-tile-{{layer}}-1"
              @value="radio-tile-1"
              class="tile-feature-flag-story__radio-tile"
            >
              Option 1
            </RadioTile>
            <RadioTile @id="radio-tile-{{layer}}-2" @value="radio-tile-2">
              Option 2
            </RadioTile>
          </TileGroup>
        {{/let}}
      </WithLayers>
    </template>;
  },
  parameters: {
    docs: {
      description: {
        story:
          'The tile takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const Expandable = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'An `ExpandableTile` shows its `:above` block, and its `:below` block once expanded. `@expanded` sets whether it starts open.',
      },
    },
  },
  args: EXPANDABLE_ARGS,
  render: (args: TileStoryArgs) => <template>
    <div class="tile-feature-flag-story__container">
      <ExpandableTile
        @expanded={{args.expanded}}
        @onClick={{args.onClick}}
        @onKeyUp={{args.onKeyUp}}
        @tileCollapsedIconText={{args.tileCollapsedIconText}}
        @tileCollapsedLabel={{args.tileCollapsedLabel}}
        @tileExpandedIconText={{args.tileExpandedIconText}}
        @tileExpandedLabel={{args.tileExpandedLabel}}
        @tileMaxHeight={{args.tileMaxHeight}}
        @tilePadding={{args.tilePadding}}
        id="expandable-tile-1"
      >
        <:above>
          <TileAboveTheFoldContent>
            <div class="tile-feature-flag-story__above">
              Above the fold content here
            </div>
          </TileAboveTheFoldContent>
        </:above>
        <:below>
          <TileBelowTheFoldContent>
            <div class="tile-feature-flag-story__below">
              Below the fold content here
            </div>
          </TileBelowTheFoldContent>
        </:below>
      </ExpandableTile>
    </div>
  </template>,
});

export const ExpandableWithInteractive = Expandable.extend({
  render: (args: TileStoryArgs) => <template>
    <div class="tile-feature-flag-story__container">
      <ExpandableTile
        @expanded={{args.expanded}}
        @onClick={{args.onClick}}
        @onKeyUp={{args.onKeyUp}}
        @tileCollapsedIconText={{args.tileCollapsedIconText}}
        @tileCollapsedLabel={{args.tileCollapsedLabel}}
        @tileExpandedIconText={{args.tileExpandedIconText}}
        @tileExpandedLabel={{args.tileExpandedLabel}}
        @tileMaxHeight={{args.tileMaxHeight}}
        @tilePadding={{args.tilePadding}}
        id="expandable-tile-1"
      >
        <:above>
          <TileAboveTheFoldContent>
            <div class="tile-feature-flag-story__box">
              Above the fold content here
              <div class="tile-feature-flag-story__action">
                <Button>Example</Button>
              </div>
            </div>
          </TileAboveTheFoldContent>
        </:above>
        <:below>
          <TileBelowTheFoldContent>
            <div class="tile-feature-flag-story__box">
              Below the fold content here
              <TextInput
                @labelText="Text input label"
                @invalidText="A valid value is required"
              />
            </div>
          </TileBelowTheFoldContent>
        </:below>
      </ExpandableTile>
    </div>
  </template>,
  parameters: {
    docs: {
      description: {
        story:
          'Its content can hold buttons and fields: only the chevron button expands and collapses the tile.',
      },
    },
  },
});

export const ExpandableWithLayer = Expandable.extend({
  render: (args: TileStoryArgs) => <template>
    <WithLayers as |layer|>
      <div class="tile-feature-flag-story__container">
        <ExpandableTile
          @expanded={{args.expanded}}
          @onClick={{args.onClick}}
          @onKeyUp={{args.onKeyUp}}
          @tileCollapsedIconText={{args.tileCollapsedIconText}}
          @tileCollapsedLabel={{args.tileCollapsedLabel}}
          @tileExpandedIconText={{args.tileExpandedIconText}}
          @tileExpandedLabel={{args.tileExpandedLabel}}
          @tileMaxHeight={{args.tileMaxHeight}}
          @tilePadding={{args.tilePadding}}
          id="expandable-tile-{{layer}}"
        >
          <:above>
            <TileAboveTheFoldContent>
              <div class="tile-feature-flag-story__above-short">
                Above the fold content here
              </div>
            </TileAboveTheFoldContent>
          </:above>
          <:below>
            <TileBelowTheFoldContent>
              <div class="tile-feature-flag-story__below-short">
                Below the fold content here
                <Layer>
                  <TextInput
                    @labelText="Text input label"
                    @invalidText="A valid value is required"
                    id="expandable-tile-{{layer}}-input"
                  />
                </Layer>
              </div>
            </TileBelowTheFoldContent>
          </:below>
        </ExpandableTile>
      </div>
    </WithLayers>
  </template>,
  parameters: {
    docs: {
      description: {
        story:
          'The tile takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const WithAILabel = meta.story({
  args: {
    hasRoundedCorners: false,
  },
  render: (args: TileStoryArgs) => <template>
    <div class="tile-feature-flag-story__ai-radio-tiles">
      <TileGroup
        @defaultSelected="default-selected"
        @legend="Radio Tile Group - Feature Flags enabled"
        @name="radio tile group two"
        as |RadioTile|
      >
        <RadioTile
          @hasRoundedCorners={{args.hasRoundedCorners}}
          @id="radio-tile-4"
          @value="standard"
          class="tile-feature-flag-story__ai-radio-tile"
        >
          <:default>Option 1</:default>
          <:decorator as |AILabel|>
            <AILabel as |label|>
              <ExplainedLabel @label={{label}} />
            </AILabel>
          </:decorator>
        </RadioTile>
        <RadioTile
          @hasRoundedCorners={{args.hasRoundedCorners}}
          @id="radio-tile-5"
          @value="default-selected"
          class="tile-feature-flag-story__ai-radio-tile"
        >
          <:default>Option 2</:default>
          <:decorator as |AILabel|>
            <AILabel as |label|>
              <ExplainedLabel @label={{label}} />
            </AILabel>
          </:decorator>
        </RadioTile>
        <RadioTile
          @hasRoundedCorners={{args.hasRoundedCorners}}
          @id="radio-tile-6"
          @value="selected"
          class="tile-feature-flag-story__ai-radio-tile"
        >
          <:default>Option 3</:default>
          <:decorator as |AILabel|>
            <AILabel as |label|>
              <ExplainedLabel @label={{label}} />
            </AILabel>
          </:decorator>
        </RadioTile>
      </TileGroup>
    </div>
  </template>,
});
