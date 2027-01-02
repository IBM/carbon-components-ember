# Tile/Feature Flag

With `enable-v12-tile-default-icons`, a `ClickableTile` without `@renderIcon` shows an arrow, and an error icon while disabled. With `enable-v12-tile-radio-icons`, a `RadioTile` shows a radio button in place of its checkmark. Carbon's stylesheet shows it on tiles that aren't selected only when compiled with that flag, or with tile contrast, in Sass. This page turns every flag on and compiles its tiles' styles with tile contrast, as Carbon React's does.

[Usage guidelines](https://carbondesignsystem.com/components/tile/usage/#feature-flags)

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

### Clickable

With `enable-v12-tile-default-icons`, a `ClickableTile` without `@renderIcon` shows an arrow, and an error icon while `@disabled`.

```gts
import {
  ClickableTile,
  FeatureFlags,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyDown = (...values: unknown[]) => console.log('onKeyDown', ...values);

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="tile-feature-flag-story__preview">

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

        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```

### Clickable With Layer

The tile takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import {
  ClickableTile,
  FeatureFlags,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';
import { WithLayers } from '../decorators.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyDown = (...values: unknown[]) => console.log('onKeyDown', ...values);

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="tile-feature-flag-story__preview">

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
              Clickable Tile
            </ClickableTile>
          </WithLayers>

        </div>

      </FeatureFlags>
    </div>
  </div>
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

### Selectable

A `SelectableTile` toggles `@selected` on a click, Enter or Space, and calls `@onChange`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  FeatureFlags,
  SelectableTile,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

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
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="tile-feature-flag-story__preview">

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

        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```

### Multi Select

Several `SelectableTile`s in a group, each with its own `@selected`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  FeatureFlags,
  SelectableTile,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';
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
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="tile-feature-flag-story__preview">

          <div role="group" aria-label="selectable tiles">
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

        </div>

      </FeatureFlags>
    </div>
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

With `enable-v12-tile-radio-icons`, a `RadioTile` shows a radio button in place of its checkmark, filled on the tile that `@valueSelected` names.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { FeatureFlags, TileGroup } from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

import type { Value } from 'carbon-components-ember/components/radio-tile';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ selected: 'radio-tile-2' });
const name = 'radio tile group';

const onChange = (
  value: Value | undefined,
  groupName: string | undefined,
  event: Event,
) => {
  state.selected = value;
  args.onChange?.(value, groupName, event);
};

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="tile-feature-flag-story__preview">

          <TileGroup
            @name={{name}}
            @legend="Radio Tile Group"
            @disabled={{false}}
            @required={{false}}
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
            <RadioTile
              @id="radio-tile-3"
              @value="radio-tile-3"
              @disabled={{true}}
            >
              Option 3
            </RadioTile>
          </TileGroup>

        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```

### Radio With Layer

The tile takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
// As in an example above: app/decorators.gts.

import { trackedObject } from '@ember/reactive/collections';
import { FeatureFlags, TileGroup } from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';
import { WithLayers } from '../decorators.gts';

import type { Value } from 'carbon-components-ember/components/radio-tile';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const selected = trackedObject<Record<string, Value | undefined>>({});

const nameOf = (layer: number) => `${'radio tile group'} ${layer}`;

const selectedIn = (name: string) =>
  name in selected ? selected[name] : 'radio-tile-2';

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

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="tile-feature-flag-story__preview">

          <WithLayers as |layer|>
            {{#let (nameOf layer) as |name|}}
              <TileGroup
                @name={{name}}
                @legend="Radio Tile Group"
                @disabled={{false}}
                @required={{false}}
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

        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```

### Expandable

An `ExpandableTile` shows its `:above` block, and its `:below` block once expanded. `@expanded` sets whether it starts open.

```gts
import {
  ExpandableTile,
  FeatureFlags,
  TileAboveTheFoldContent,
  TileBelowTheFoldContent,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyUp = (...values: unknown[]) => console.log('onKeyUp', ...values);

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="tile-feature-flag-story__preview">

          <div class="tile-feature-flag-story__container">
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

        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```

### Expandable With Interactive

Its content can hold buttons and fields: only the chevron button expands and collapses the tile.

```gts
import {
  Button,
  ExpandableTile,
  FeatureFlags,
  TextInput,
  TileAboveTheFoldContent,
  TileBelowTheFoldContent,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyUp = (...values: unknown[]) => console.log('onKeyUp', ...values);

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="tile-feature-flag-story__preview">

          <div class="tile-feature-flag-story__container">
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

        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```

### Expandable With Layer

The tile takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
// As in an example above: app/decorators.gts.

import {
  ExpandableTile,
  FeatureFlags,
  Layer,
  TextInput,
  TileAboveTheFoldContent,
  TileBelowTheFoldContent,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';
import { WithLayers } from '../decorators.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onKeyUp = (...values: unknown[]) => console.log('onKeyUp', ...values);

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="tile-feature-flag-story__preview">

          <WithLayers as |layer|>
            <div class="tile-feature-flag-story__container">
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

        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```

### With AI Label

```gts
import { FeatureFlags, TileGroup } from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="tile-feature-flag-story__preview">

          <div class="tile-feature-flag-story__ai-radio-tiles">
            <TileGroup
              @defaultSelected="default-selected"
              @legend="Radio Tile Group - Feature Flags enabled"
              @name="radio tile group two"
              as |RadioTile|
            >
              <RadioTile
                @hasRoundedCorners={{false}}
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
                @hasRoundedCorners={{false}}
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
                @hasRoundedCorners={{false}}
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

        </div>

      </FeatureFlags>
    </div>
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
