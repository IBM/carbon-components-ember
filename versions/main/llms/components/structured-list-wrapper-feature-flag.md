# StructuredList/Feature Flag

A selectable list with its radio icons column, which Carbon's `enable-v12-structured-list-visible-icons` Sass flag keeps visible. Storybook's Carbon styles are compiled without it, as Carbon React's are. This page turns every flag on, as Carbon React's does.

```js
import { StructuredListWrapper } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@isCondensed` | `boolean` |  | Condenses the rows. |
| `@isFlush` | `boolean` |  | Removes the outer columns' side padding. No effect with `@selection`. |
| `@selection` | `boolean` |  | Styles it for selecting one row. Give each row `@selection` too, for its radio icon, and a `StructuredListInput`. |
| `@selectedInitialRow` | `string` |  | The `@id` of the row selected at first. |

## Blocks

- default block
  - yields `StructuredListRow` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Selection

```gts
import { concat } from '@ember/helper';
import {
  FeatureFlags,
  StructuredListBody,
  StructuredListCell,
  StructuredListHead,
  StructuredListWrapper,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';
import { SELECTION_ROWS } from '../fixtures/structured-list.gts';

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

        <StructuredListWrapper
          @selection={{true}}
          @isCondensed={{false}}
          aria-label="Deployment environments"
          as |StructuredListRow|
        >
          <StructuredListHead>
            <StructuredListRow @head={{true}} @selection={{true}}>
              <StructuredListCell
                @head={{true}}
              >Environment</StructuredListCell>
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

      </FeatureFlags>
    </div>
  </div>
</template>

// app/fixtures/structured-list.gts
export const SELECTION_ROWS = [
  {
    environment: 'Production',
    region: 'Frankfurt',
    purpose: 'Runs customer-facing services',
  },
  {
    environment: 'Staging',
    region: 'Dallas',
    purpose: 'Validates releases before deployment',
  },
  {
    environment: 'Development',
    region: 'London',
    purpose: 'Supports feature development and integration',
  },
  {
    environment: 'Disaster recovery',
    region: 'Sydney',
    purpose: 'Provides a standby recovery environment',
  },
];
```

### With Background Layer

```gts
// As in an example above: SELECTION_ROWS.

import { concat } from '@ember/helper';
import {
  FeatureFlags,
  StructuredListBody,
  StructuredListCell,
  StructuredListHead,
  StructuredListWrapper,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';
import { SELECTION_ROWS, WithLayer } from '../fixtures/structured-list.gts';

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

        <WithLayer as |layer|>
          <StructuredListWrapper
            @selection={{true}}
            @isCondensed={{false}}
            aria-label="Deployment environments"
            as |StructuredListRow|
          >
            <StructuredListHead>
              <StructuredListRow @head={{true}} @selection={{true}}>
                <StructuredListCell
                  @head={{true}}
                >Environment</StructuredListCell>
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

      </FeatureFlags>
    </div>
  </div>
</template>

// app/fixtures/structured-list.gts
import { Layer } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

export const WithLayer: TOC<{ Blocks: { default: [number] } }> = <template>
  <div class="fixtures-structured-list-story__annotation">
    {{yield 0}}
  </div>
  <Layer @withBackground={{true}}>
    <div class="fixtures-structured-list-story__annotation">
      {{yield 1}}
    </div>
    <Layer @withBackground={{true}}>
      <div class="fixtures-structured-list-story__annotation">
        {{yield 2}}
      </div>
    </Layer>
  </Layer>
</template>;
```
