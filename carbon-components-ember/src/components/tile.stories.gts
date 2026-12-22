import { trackedObject } from '@ember/reactive/collections';
import { expect, fn } from 'storybook/test';

import { WithLayers } from '#storybook/decorators.gts';
import { ExplainedLabel } from '#storybook/fixtures/ai-label.gts';
import {
  CLICKABLE_ARGS,
  EXPANDABLE_ARGS,
  MULTI_SELECT_TILES,
  SELECTABLE_ARGS,
} from '#storybook/fixtures/tile.ts';
import preview from '#storybook/preview.ts';
import Button from './button.gts';
import ArrowRight from './icons/arrow-right.ts';
import Launch from './icons/launch.ts';
import Link from './link.gts';
import TextInput from './text-input.gts';
import Tile from './tile.gts';
import ClickableTile from './tile/clickable-tile.gts';
import ExpandableTile from './tile/expandable-tile.gts';
import SelectableTile from './tile/selectable-tile.gts';
import TileAboveTheFoldContent from './tile/tile-above-the-fold-content.gts';
import TileBelowTheFoldContent from './tile/tile-below-the-fold-content.gts';
import TileGroup from './tile/tile-group.gts';
import RadioTile from './radio-tile.gts';

import '#storybook/styles/tile.css';

import type { TileStoryArgs } from '#storybook/fixtures/tile.ts';

// Parity gaps with Carbon React's Tile stories:
// - No `light` arg on any tile: it is deprecated in React.
//
// Its Feature Flag page is in tile/feature-flag.stories.gts.

type TileEvent = MouseEvent | KeyboardEvent;

const meta = preview.type<{ args: TileStoryArgs }>().meta({
  title: 'Components/Tile',
  component: Tile,
  subcomponents: {
    ClickableTile,
    SelectableTile,
    ExpandableTile,
    TileAboveTheFoldContent,
    TileBelowTheFoldContent,
    RadioTile,
    TileGroup,
  },
  parameters: {
    docs: {
      description: {
        component:
          "A tile is a highly flexible component for displaying a wide variety of content. `Tile` is a plain container. `ClickableTile` is a link to its `@href`, or with `@route` to one of the app's routes, and without either Enter and Space click it. `SelectableTile` is a tile that can be selected, as a checkbox, and `ExpandableTile` has its always-visible content in the `above` named block and the expandable part in `below`. Each takes a `decorator` named block, which yields an `AILabel` already set up for it, and `ClickableTile`'s `@decorator={{true}}` shows an AI label icon instead. Use `TileGroup` together with its yielded `RadioTile` to build a group of tiles where only one tile can be selected at a time.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/tile.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/tile/usage) | [Accessibility](https://www.carbondesignsystem.com/components/tile/accessibility)",
      },
    },
  },
  args: {
    onClick: fn(),
    onKeyDown: fn(),
    onKeyUp: fn(),
  },
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`Tile` is a plain container for any content. It has no behaviour of its own.',
      },
    },
  },
  render: () => <template>
    <Tile id="tile-1">
      Default tile
      <br />
      <br />
      <Link @href="https://www.carbondesignsystem.com">Link</Link>
    </Tile>
  </template>,
});

export const DefaultWithLayer = Default.extend({
  render: () => <template>
    <WithLayers as |layer|>
      <Tile id="tile-{{layer}}">
        Default tile
        <br />
        <br />
        <Link @href="https://www.carbondesignsystem.com">Link</Link>
      </Tile>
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

export const Clickable = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`ClickableTile` links to its `@href`, and `@disabled` turns it off.',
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

export const ClickableWithCustomIcon = Clickable.extend({
  parameters: {
    docs: {
      description: {
        story:
          "`@renderIcon` shows an icon at the tile's corner, here `Launch`.",
      },
    },
  },
  render: (args: TileStoryArgs) => <template>
    <ClickableTile
      @clicked={{args.clicked}}
      @disabled={{args.disabled}}
      @href={{args.href}}
      @renderIcon={{Launch}}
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
        Clickable tile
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

// Without @href or @route it's an <a> without the link role, as in Carbon
// React, which Enter and Space click.
export const ClickableWithoutLink = meta.story({
  render: (args: TileStoryArgs) => <template>
    <ClickableTile {{on "click" args.onClick}}>
      Clickable Tile
    </ClickableTile>
  </template>,
});

ClickableWithoutLink.test(
  'calls onClick',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(canvas.getByText('Clickable Tile'));
    await expect(args.onClick).toHaveBeenCalledOnce();
    canvas.getByText('Clickable Tile').focus();
    await userEvent.keyboard('{Enter}');
    await expect(args.onClick).toHaveBeenCalledTimes(2);
  },
);

export const Selectable = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`SelectableTile` is a tile that can be selected, as a checkbox. `@selected` sets its state and `@onChange` hears each change.',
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

Selectable.test(
  'toggles with click and keyboard',
  async ({ canvas, userEvent, args }) => {
    const tile = canvas.getByRole('checkbox', { name: 'Selectable' });

    await expect(tile).toHaveAttribute('aria-checked', 'false');
    await userEvent.click(tile);
    await expect(tile).toHaveAttribute('aria-checked', 'true');
    await expect(args.onChange).toHaveBeenCalledOnce();
    await expect(args.onChange).toHaveBeenLastCalledWith(
      expect.anything(),
      true,
      'selectable-tile-1',
    );
    tile.focus();
    await userEvent.keyboard(' ');
    await expect(tile).toHaveAttribute('aria-checked', 'false');
    await expect(args.onChange).toHaveBeenCalledTimes(2);
  },
);

export const MultiSelect = Selectable.extend({
  parameters: {
    docs: {
      description: {
        story:
          'Several `SelectableTile`s side by side, each selected on its own.',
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
      <div
        class="tile-story__multi-select"
        role="group"
        aria-label="selectable tiles"
      >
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

MultiSelect.test('selects a tile', async ({ canvas, userEvent, args }) => {
  const first = canvas.getByRole('checkbox', { name: 'Option 1' });
  const second = canvas.getByRole('checkbox', { name: 'Option 2' });

  await userEvent.click(second);
  await expect(second).toHaveAttribute('aria-checked', 'true');
  await expect(first).toHaveAttribute('aria-checked', 'false');
  await expect(args.onChange).toHaveBeenLastCalledWith(
    expect.anything(),
    true,
    'selectable-tile-2',
  );
});

// Built with `TileGroup` and the `RadioTile` it yields: only one tile can be
// selected at a time, and `@onChange` reports the selected value.
export const Radio = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`TileGroup` yields `RadioTile`s, of which one can be selected at a time. `@defaultSelected` is the value selected at first, and `@onChange` reports the selected value.',
      },
    },
  },
  args: {
    disabled: false,
    legend: 'Radio Tile Group',
    name: 'radio tile group',
    required: false,
    defaultSelected: 'default-selected',
    onChange: fn(),
  },
  render: (args: TileStoryArgs) => {
    const name = args.name ?? 'radio tile group';

    return <template>
      <TileGroup
        @name={{name}}
        @legend={{args.legend}}
        @disabled={{args.disabled}}
        @required={{args.required}}
        @defaultSelected={{args.defaultSelected}}
        @onChange={{args.onChange}}
        as |RadioTile|
      >
        <RadioTile
          @id="radio-tile-1"
          @value="standard"
          class="tile-story__radio-tile"
        >
          Option 1
        </RadioTile>
        <RadioTile
          @id="radio-tile-2"
          @value="default-selected"
          class="tile-story__radio-tile"
        >
          Option 2
        </RadioTile>
        <RadioTile @id="radio-tile-3" @value="selected">Option 3</RadioTile>
      </TileGroup>
    </template>;
  },
});

Radio.test(
  'selects one tile at a time',
  async ({ canvas, userEvent, args }) => {
    await expect(canvas.getByRole('radio', { name: 'Option 2' })).toBeChecked();
    await userEvent.click(canvas.getByText('Option 3'));
    await expect(args.onChange).toHaveBeenCalledWith(
      'selected',
      'radio tile group',
      expect.anything(),
    );
    await expect(canvas.getByRole('radio', { name: 'Option 3' })).toBeChecked();
    await expect(
      canvas.getByRole('radio', { name: 'Option 2' }),
    ).not.toBeChecked();
  },
);

export const Expandable = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`ExpandableTile` shows what is in its `above` block and reveals its `below` block when expanded. `@expanded` sets its state and `@tileMaxHeight` and `@tilePadding` size the collapsed tile.',
      },
    },
  },
  args: EXPANDABLE_ARGS,
  render: (args: TileStoryArgs) => <template>
    <div class="tile-story__container">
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
            <div class="tile-story__above">Above the fold content here</div>
          </TileAboveTheFoldContent>
        </:above>
        <:below>
          <TileBelowTheFoldContent>
            <div class="tile-story__below">Below the fold content here</div>
          </TileBelowTheFoldContent>
        </:below>
      </ExpandableTile>
    </div>
  </template>,
});

Expandable.test(
  'expands and collapses from the chevron',
  async ({ canvas, userEvent }) => {
    const toggle = canvas.getByRole('button', {
      name: 'Interact to expand tile',
    });

    await expect(toggle).toHaveAttribute('aria-expanded', 'false');
    await userEvent.click(toggle);
    await expect(toggle).toHaveAttribute('aria-expanded', 'true');
    await expect(toggle).toHaveAccessibleName('Interact to collapse tile');
    await userEvent.click(toggle);
    await expect(toggle).toHaveAttribute('aria-expanded', 'false');
  },
);

export const ExpandableWithInteractive = Expandable.extend({
  parameters: {
    docs: {
      description: {
        story:
          'An `ExpandableTile` whose blocks hold interactive content, a button above and a text input below. Only the chevron expands the tile.',
      },
    },
  },
  render: (args: TileStoryArgs) => <template>
    <div class="tile-story__container">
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
            <div class="tile-story__box">
              Above the fold content here
              <div class="tile-story__action">
                <Button>Example</Button>
              </div>
            </div>
          </TileAboveTheFoldContent>
        </:above>
        <:below>
          <TileBelowTheFoldContent>
            <div class="tile-story__box">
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
});

export const ExpandableWithLayer = Expandable.extend({
  render: (args: TileStoryArgs) => <template>
    <WithLayers as |layer|>
      <div class="tile-story__container">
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
              <div class="tile-story__above-short">
                Above the fold content here
              </div>
            </TileAboveTheFoldContent>
          </:above>
          <:below>
            <TileBelowTheFoldContent>
              <div class="tile-story__below-short">
                Below the fold content here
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

// The docs-app demo: one tile of each kind.
export const AllKinds = meta.story({
  name: 'All kinds',
  render: () => <template>
    <Tile>
      Some Content
    </Tile>
    <br />
    <ExpandableTile>
      <:above>
        <TileAboveTheFoldContent>
          Title
          <p>Some Content</p>
        </TileAboveTheFoldContent>
      </:above>
      <:below>
        <TileBelowTheFoldContent>
          test
          <div class="tile-story__footer">test height</div>
          footer
        </TileBelowTheFoldContent>
      </:below>
    </ExpandableTile>
    <br />
    <SelectableTile>
      Selectable content
    </SelectableTile>
    <br />
    <ClickableTile>Some clickable Content</ClickableTile>
  </template>,
});

export const RadioWithLayer = Radio.extend({
  render: (args: TileStoryArgs) => <template>
    <WithLayers as |layer|>
      <TileGroup
        @name="{{args.name}} {{layer}}"
        @legend={{args.legend}}
        @disabled={{args.disabled}}
        @required={{args.required}}
        @defaultSelected={{args.defaultSelected}}
        @onChange={{args.onChange}}
        as |RadioTile|
      >
        <RadioTile
          @id="radio-tile-{{layer}}-1"
          @value="standard"
          class="tile-story__radio-tile"
        >
          Option 1
        </RadioTile>
        <RadioTile @id="radio-tile-{{layer}}-2" @value="default-selected">
          Option 2
        </RadioTile>
      </TileGroup>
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

const AIData = <template>
  <div class="tile-story__ai-data">
    <div class="tile-story__ai-data-container">
      <p>Data Quality</p>
      <h3>85%</h3>
    </div>
    <div class="tile-story__ai-data-container">
      <p>Label text</p>
      <h3>16%</h3>
    </div>
  </div>
</template>;

const AIText = <template>
  <h4>Title</h4>
  <p class="tile-story__ai-text">
    Lorem ipsum dolor sit amet consectetur. Posuere duis fermentum sit at
    consectetur turpis mauris gravida penatibus.
  </p>
</template>;

export const WithAILabel = meta.story({
  args: {
    hasRoundedCorners: false,
  },
  render: (args: TileStoryArgs) => <template>
    <div class="tile-story__ai-tiles">
      <Tile @hasRoundedCorners={{args.hasRoundedCorners}} id="tile-1">
        <:default>
          <AIText />
          <AIData />
        </:default>
        <:decorator as |AILabel|>
          <AILabel @aiText="AI" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </Tile>
      <ClickableTile
        @decorator={{true}}
        @hasRoundedCorners={{args.hasRoundedCorners}}
        @href="https://www.carbondesignsystem.com/"
        @renderIcon={{ArrowRight}}
        id="tile-click"
      >
        <AIText />
        <AIData />
      </ClickableTile>
      <ExpandableTile
        @hasRoundedCorners={{args.hasRoundedCorners}}
        @tileCollapsedIconText="Interact to Expand tile"
        @tileExpandedIconText="Interact to Collapse tile"
        id="expandable-tile-1"
      >
        <:above>
          <TileAboveTheFoldContent>
            <AIText />
            <AIData />
          </TileAboveTheFoldContent>
        </:above>
        <:below>
          <TileBelowTheFoldContent>
            <h6>Expanded Section</h6>
            <p>
              Lorem ipsum dolor sit amet consectetur. Posuere duis fermentum sit
              at consectetur turpis mauris.
            </p>
          </TileBelowTheFoldContent>
        </:below>
        <:decorator as |AILabel|>
          <AILabel @aiText="AI" as |label|>
            <ExplainedLabel @label={{label}} />
          </AILabel>
        </:decorator>
      </ExpandableTile>
    </div>

    {{! A TileGroup only for its legend and layout, as in Carbon React. }}
    <div class="tile-story__ai-selectable">
      <TileGroup @name="selectable tile group" @legend="Selectable Tile Group">
        {{#each (array 1 2 3) as |n|}}
          <div>
            <SelectableTile
              @hasRoundedCorners={{args.hasRoundedCorners}}
              @id="selectable-tile-{{n}}"
              class="tile-story__ai-selectable-tile"
            >
              <:default>Option {{n}}</:default>
              <:decorator as |AILabel|>
                <AILabel @aiText="AI" as |label|>
                  <ExplainedLabel @label={{label}} />
                </AILabel>
              </:decorator>
            </SelectableTile>
          </div>
        {{/each}}
      </TileGroup>
    </div>
    <br />
    <br />
    <div class="tile-story__ai-selectable">
      <TileGroup
        @name="radio tile group"
        @legend="Radio Tile Group"
        @defaultSelected="default-selected"
        as |RadioTile|
      >
        <RadioTile
          @hasRoundedCorners={{args.hasRoundedCorners}}
          @id="radio-tile-1"
          @value="standard"
          class="tile-story__ai-radio-tile"
        >
          <:default>Option 1</:default>
          <:decorator as |AILabel|>
            <AILabel @aiText="AI" as |label|>
              <ExplainedLabel @label={{label}} />
            </AILabel>
          </:decorator>
        </RadioTile>
        <RadioTile
          @hasRoundedCorners={{args.hasRoundedCorners}}
          @id="radio-tile-2"
          @value="default-selected"
          class="tile-story__ai-radio-tile"
        >
          <:default>Option 2</:default>
          <:decorator as |AILabel|>
            <AILabel @aiText="AI" as |label|>
              <ExplainedLabel @label={{label}} />
            </AILabel>
          </:decorator>
        </RadioTile>
        <RadioTile
          @hasRoundedCorners={{args.hasRoundedCorners}}
          @id="radio-tile-3"
          @value="selected"
          class="tile-story__ai-radio-tile"
        >
          <:default>Option 3</:default>
          <:decorator as |AILabel|>
            <AILabel @aiText="AI" as |label|>
              <ExplainedLabel @label={{label}} />
            </AILabel>
          </:decorator>
        </RadioTile>
      </TileGroup>
    </div>
  </template>,
});

export const WithAILabelRounded = WithAILabel.extend({
  args: { hasRoundedCorners: true },
});
