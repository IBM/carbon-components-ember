# Tile

A tile is a highly flexible component for displaying a wide variety of content. `Tile` is a plain container. `ClickableTile` is a link to its `@href`, or with `@route` to one of the app's routes, and without either Enter and Space click it. `SelectableTile` is a tile that can be selected, as a checkbox, and `ExpandableTile` has its always-visible content in the `above` named block and the expandable part in `below`. Each takes a `decorator` named block, which yields an `AILabel` already set up for it, and `ClickableTile`'s `@decorator={{true}}` shows an AI label icon instead. Use `TileGroup` together with its yielded `RadioTile` to build a group of tiles where only one tile can be selected at a time.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/tile.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/tile/usage) | [Accessibility](https://www.carbondesignsystem.com/components/tile/accessibility)

```js
import { Tile } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@hasRoundedCorners` | `boolean` | `false` | **Experimental:** rounds the tile's corners. Only applies with a `decorator`. |

## Blocks

- default block: The tile's content.
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the tile's corner. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Tile` is a plain container for any content. It has no behaviour of its own.

```gts
import { Link, Tile } from 'carbon-components-ember/components';

<template>
  <Tile id="tile-1">
    Default tile
    <br />
    <br />
    <Link @href="https://www.carbondesignsystem.com">Link</Link>
  </Tile>
</template>
```

### Default With Layer

The tile takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import { Link, Tile } from 'carbon-components-ember/components';
import { WithLayers } from '../decorators.gts';

<template>
  <WithLayers as |layer|>
    <Tile id="tile-{{layer}}">
      Default tile
      <br />
      <br />
      <Link @href="https://www.carbondesignsystem.com">Link</Link>
    </Tile>
  </WithLayers>
</template>

// app/decorators.gts
import { Layer } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

// The same three layers, yielding each one's number, for a story whose ids
// and names must differ per layer, like React's `WithLayer` render prop.
export const WithLayers: TOC<{ Blocks: { default: [layer: number] } }> =
  <template>
    <div class="decorators-story__padded">{{yield 1}}</div>
    <Layer @withBackground={{true}} class="decorators-story__padded">
      {{yield 2}}
      <Layer @withBackground={{true}} class="decorators-story__next-layer">
        {{yield 3}}
      </Layer>
    </Layer>
  </template>;
```

### Clickable

`ClickableTile` links to its `@href`, and `@disabled` turns it off.

```gts
import { ClickableTile } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyDown = (...values: unknown[]) => console.log('onKeyDown', ...values);

<template>
  <ClickableTile
    @clicked={{false}}
    @disabled={{false}}
    @href="https://www.carbondesignsystem.com/"
    id="clickable-tile-1"
    rel=""
    title=""
    {{on "click" onClick}}
    {{on "keydown" onKeyDown}}
  >
    Clickable Tile
  </ClickableTile>
</template>
```

### Clickable With Custom Icon

`@renderIcon` shows an icon at the tile's corner, here `Launch`.

```gts
import { ClickableTile } from 'carbon-components-ember/components';
import Launch from 'carbon-components-ember/components/icons/launch';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyDown = (...values: unknown[]) => console.log('onKeyDown', ...values);

<template>
  <ClickableTile
    @clicked={{false}}
    @disabled={{false}}
    @href="https://www.carbondesignsystem.com/"
    @renderIcon={{Launch}}
    id="clickable-tile-1"
    rel=""
    title=""
    {{on "click" onClick}}
    {{on "keydown" onKeyDown}}
  >
    Clickable Tile
  </ClickableTile>
</template>
```

### Clickable With Layer

The tile takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
// As in an example above: app/decorators.gts.

import { ClickableTile } from 'carbon-components-ember/components';
import { WithLayers } from '../decorators.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyDown = (...values: unknown[]) => console.log('onKeyDown', ...values);

<template>
  <WithLayers as |layer|>
    <ClickableTile
      @clicked={{false}}
      @disabled={{false}}
      @href="https://www.carbondesignsystem.com/"
      id="clickable-tile-{{layer}}"
      rel=""
      title=""
      {{on "click" onClick}}
      {{on "keydown" onKeyDown}}
    >
      Clickable tile
    </ClickableTile>
  </WithLayers>
</template>
```

### Clickable Without Link

```gts
import { ClickableTile } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <ClickableTile {{on "click" onClick}}>
    Clickable Tile
  </ClickableTile>
</template>
```

### Selectable

`SelectableTile` is a tile that can be selected, as a checkbox. `@selected` sets its state and `@onChange` hears each change.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { SelectableTile } from 'carbon-components-ember/components';

type TileEvent = MouseEvent | KeyboardEvent;

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};
const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyDown = (...values: unknown[]) => console.log('onKeyDown', ...values);

const state = trackedObject({ selected: false });

const onChange = (event: TileEvent, selected?: boolean, id?: string) => {
  state.selected = selected;
  args.onChange?.(event, selected, id);
};

<template>
  <SelectableTile
    @disabled={{false}}
    @id="selectable-tile-1"
    @onChange={{onChange}}
    @selected={{state.selected}}
    @tabIndex={{0}}
    @title="Selectable tile"
    {{on "click" onClick}}
    {{on "keydown" onKeyDown}}
  >
    Selectable
  </SelectableTile>
</template>
```

### Multi Select

Several `SelectableTile`s side by side, each selected on its own.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { SelectableTile } from 'carbon-components-ember/components';
import { MULTI_SELECT_TILES } from '../fixtures/tile.ts';

type TileEvent = MouseEvent | KeyboardEvent;

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};
const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyDown = (...values: unknown[]) => console.log('onKeyDown', ...values);

const tiles = MULTI_SELECT_TILES.map((tile) =>
  trackedObject({ ...tile, selected: false }),
);

const onChange = (event: TileEvent, selected?: boolean, id?: string) => {
  const tile = tiles.find((candidate) => candidate.id === id);

  if (tile) {
    tile.selected = selected;
  }

  args.onChange?.(event, selected, id);
};

<template>
  <div
    class="tile-story__multi-select"
    role="group"
    aria-label="selectable tiles"
  >
    {{#each tiles as |tile|}}
      <SelectableTile
        @disabled={{false}}
        @id={{tile.id}}
        @onChange={{onChange}}
        @selected={{tile.selected}}
        @tabIndex={{0}}
        @title="Selectable tile"
        {{on "click" onClick}}
        {{on "keydown" onKeyDown}}
      >
        {{tile.label}}
      </SelectableTile>
    {{/each}}
  </div>
</template>

// app/fixtures/tile.ts
export const MULTI_SELECT_TILES = [
  { id: 'selectable-tile-1', label: 'Option 1' },
  { id: 'selectable-tile-2', label: 'Option 2' },
  { id: 'selectable-tile-3', label: 'Option 3' },
];
```

### Radio

`TileGroup` yields `RadioTile`s, of which one can be selected at a time. `@defaultSelected` is the value selected at first, and `@onChange` reports the selected value.

```gts
import { TileGroup } from 'carbon-components-ember/components';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

const name = 'radio tile group';

<template>
  <TileGroup
    @name={{name}}
    @legend="Radio Tile Group"
    @disabled={{false}}
    @required={{false}}
    @defaultSelected="default-selected"
    @onChange={{onChange}}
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
</template>
```

### Expandable

`ExpandableTile` shows what is in its `above` block and reveals its `below` block when expanded. `@expanded` sets its state and `@tileMaxHeight` and `@tilePadding` size the collapsed tile.

```gts
import {
  ExpandableTile,
  TileAboveTheFoldContent,
  TileBelowTheFoldContent,
} from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyUp = (...values: unknown[]) => console.log('onKeyUp', ...values);

<template>
  <div class="tile-story__container">
    <ExpandableTile
      @expanded={{false}}
      @onClick={{onClick}}
      @onKeyUp={{onKeyUp}}
      @tileCollapsedIconText="Interact to expand tile"
      @tileCollapsedLabel=""
      @tileExpandedIconText="Interact to collapse tile"
      @tileExpandedLabel=""
      @tileMaxHeight={{0}}
      @tilePadding={{0}}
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
</template>
```

### Expandable With Interactive

An `ExpandableTile` whose blocks hold interactive content, a button above and a text input below. Only the chevron expands the tile.

```gts
import {
  Button,
  ExpandableTile,
  TextInput,
  TileAboveTheFoldContent,
  TileBelowTheFoldContent,
} from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyUp = (...values: unknown[]) => console.log('onKeyUp', ...values);

<template>
  <div class="tile-story__container">
    <ExpandableTile
      @expanded={{false}}
      @onClick={{onClick}}
      @onKeyUp={{onKeyUp}}
      @tileCollapsedIconText="Interact to expand tile"
      @tileCollapsedLabel=""
      @tileExpandedIconText="Interact to collapse tile"
      @tileExpandedLabel=""
      @tileMaxHeight={{0}}
      @tilePadding={{0}}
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
</template>
```

### Expandable With Layer

The tile takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
// As in an example above: app/decorators.gts.

import {
  ExpandableTile,
  TileAboveTheFoldContent,
  TileBelowTheFoldContent,
} from 'carbon-components-ember/components';
import { WithLayers } from '../decorators.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyUp = (...values: unknown[]) => console.log('onKeyUp', ...values);

<template>
  <WithLayers as |layer|>
    <div class="tile-story__container">
      <ExpandableTile
        @expanded={{false}}
        @onClick={{onClick}}
        @onKeyUp={{onKeyUp}}
        @tileCollapsedIconText="Interact to expand tile"
        @tileCollapsedLabel=""
        @tileExpandedIconText="Interact to collapse tile"
        @tileExpandedLabel=""
        @tileMaxHeight={{0}}
        @tilePadding={{0}}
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
</template>
```

### All kinds

```gts
import {
  ClickableTile,
  ExpandableTile,
  SelectableTile,
  Tile,
  TileAboveTheFoldContent,
  TileBelowTheFoldContent,
} from 'carbon-components-ember/components';

<template>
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
</template>
```

### Radio With Layer

The tile takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
// As in an example above: app/decorators.gts.

import { TileGroup } from 'carbon-components-ember/components';
import { WithLayers } from '../decorators.gts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <WithLayers as |layer|>
    <TileGroup
      @name="radio tile group {{layer}}"
      @legend="Radio Tile Group"
      @disabled={{false}}
      @required={{false}}
      @defaultSelected="default-selected"
      @onChange={{onChange}}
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
</template>
```

### With AI Label

```gts
import {
  ClickableTile,
  ExpandableTile,
  SelectableTile,
  Tile,
  TileAboveTheFoldContent,
  TileBelowTheFoldContent,
  TileGroup,
} from 'carbon-components-ember/components';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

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

<template>
  <div class="tile-story__ai-tiles">
    <Tile @hasRoundedCorners={{false}} id="tile-1">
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
      @hasRoundedCorners={{false}}
      @href="https://www.carbondesignsystem.com/"
      @renderIcon={{ArrowRight}}
      id="tile-click"
    >
      <AIText />
      <AIData />
    </ClickableTile>
    <ExpandableTile
      @hasRoundedCorners={{false}}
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
            @hasRoundedCorners={{false}}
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
        @hasRoundedCorners={{false}}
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
        @hasRoundedCorners={{false}}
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
        @hasRoundedCorners={{false}}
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
</template>

// app/fixtures/ai-label.gts
import { Button } from 'carbon-components-ember/components';
import FolderOpen from 'carbon-components-ember/components/icons/folder-open';
import Folders from 'carbon-components-ember/components/icons/folders';
import View from 'carbon-components-ember/components/icons/view';

import type { TOC } from '@ember/component/template-only';
import type { AILabelSignature } from 'carbon-components-ember/components/ai-label';

export const AIExplanation: TOC<object> = <template>
  <div class="ai-label-explanation">
    <p class="secondary">AI Explained</p>
    <p class="heading">84%</p>
    <p class="secondary bold">Confidence score</p>
    <p class="secondary">
      Lorem ipsum dolor sit amet, di os consectetur adipiscing elit, sed do
      eiusmod tempor incididunt ut fsil labore et dolore magna aliqua.
    </p>
    <hr />
    <p class="secondary">Model type</p>
    <p class="bold">Foundation model</p>
  </div>
</template>;

export const ExplainedLabel: TOC<{
  Args: { label: AILabelSignature['Blocks']['default'][0] };
  Blocks: { default: [] };
}> = <template>
  <@label.Content>
    <AIExplanation />
    {{yield}}
    <@label.Actions>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="View">
        <View />
      </Button>
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription="Open Folder"
      >
        <FolderOpen />
      </Button>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="Folders">
        <Folders />
      </Button>
      <Button>View details</Button>
    </@label.Actions>
  </@label.Content>
</template>;
```

### With AI Label Rounded

```gts
// As in an example above: app/fixtures/ai-label.gts.

import {
  ClickableTile,
  ExpandableTile,
  SelectableTile,
  Tile,
  TileAboveTheFoldContent,
  TileBelowTheFoldContent,
  TileGroup,
} from 'carbon-components-ember/components';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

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

<template>
  <div class="tile-story__ai-tiles">
    <Tile @hasRoundedCorners={{true}} id="tile-1">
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
      @hasRoundedCorners={{true}}
      @href="https://www.carbondesignsystem.com/"
      @renderIcon={{ArrowRight}}
      id="tile-click"
    >
      <AIText />
      <AIData />
    </ClickableTile>
    <ExpandableTile
      @hasRoundedCorners={{true}}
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
            @hasRoundedCorners={{true}}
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
        @hasRoundedCorners={{true}}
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
        @hasRoundedCorners={{true}}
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
        @hasRoundedCorners={{true}}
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
</template>
```
