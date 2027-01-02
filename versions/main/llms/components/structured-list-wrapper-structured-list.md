# StructuredList

Structured lists group related content, such as terms and their definitions, in rows and columns. Build one from Carbon React's parts, imported from `carbon-components-ember/components`: `StructuredListWrapper` yields the `StructuredListRow`, which goes in a `StructuredListHead` (with `@head`) or `StructuredListBody` and holds `StructuredListCell`s.

For a list the user picks one row from, give the wrapper `@selection`, each body row an `@id`, and each row the `StructuredListInput` it yields: a visually hidden radio for the keyboard, whose `{{on "change"}}` tells you the chosen row's `@id` (its `value`). A click on the row selects it too. `@selectedInitialRow` selects a row at first. Give a row `@selection` to show a radio icon in it.

```gts
<StructuredListWrapper @selection={{true}} aria-label="Environments" as |StructuredListRow|>
  <StructuredListBody>
    <StructuredListRow @id="production" as |StructuredListInput|>
      <StructuredListCell>Production</StructuredListCell>
      <StructuredListInput aria-label="Production" {{on "change" this.choose}} />
    </StructuredListRow>
  </StructuredListBody>
</StructuredListWrapper>
```

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/structured-list/structured-list-wrapper.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/structured-list/usage) | [Accessibility](https://www.carbondesignsystem.com/components/structured-list/accessibility)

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

### Default

`StructuredListWrapper` holds a `StructuredListHead` and a `StructuredListBody` of `StructuredListRow`s, each with its `StructuredListCell`s.

```gts
import {
  StructuredListBody,
  StructuredListCell,
  StructuredListHead,
  StructuredListWrapper,
} from 'carbon-components-ember/components';

<template>
  <StructuredListWrapper
    @isCondensed={{false}}
    @isFlush={{false}}
    aria-label="Service status"
    as |StructuredListRow|
  >
    <StructuredListHead>
      <StructuredListRow @head={{true}}>
        <StructuredListCell @head={{true}}>Service</StructuredListCell>
        <StructuredListCell @head={{true}}>Status</StructuredListCell>
        <StructuredListCell @head={{true}}>Description</StructuredListCell>
      </StructuredListRow>
    </StructuredListHead>
    <StructuredListBody>
      <StructuredListRow>
        <StructuredListCell @noWrap={{true}}>API gateway</StructuredListCell>
        <StructuredListCell>Online</StructuredListCell>
        <StructuredListCell>
          Routes and secures application traffic across environments.
        </StructuredListCell>
      </StructuredListRow>
      <StructuredListRow>
        <StructuredListCell @noWrap={{true}}>Data warehouse</StructuredListCell>
        <StructuredListCell>Maintenance</StructuredListCell>
        <StructuredListCell>
          Scheduled maintenance begins Friday at 22:00 UTC.
        </StructuredListCell>
      </StructuredListRow>
    </StructuredListBody>
  </StructuredListWrapper>
</template>
```

### Selection

```gts
import { concat } from '@ember/helper';
import {
  StructuredListBody,
  StructuredListCell,
  StructuredListHead,
  StructuredListWrapper,
} from 'carbon-components-ember/components';
import CheckmarkFilled from 'carbon-components-ember/components/icons/checkmark-filled';
import { SELECTION_ROWS } from '../fixtures/structured-list.gts';

<template>
  <StructuredListWrapper
    @selection={{true}}
    @isCondensed={{false}}
    aria-label="Deployment environments"
    as |StructuredListRow|
  >
    <StructuredListHead>
      <StructuredListRow @head={{true}}>
        <StructuredListCell @head={{true}}>Environment</StructuredListCell>
        <StructuredListCell @head={{true}}>Region</StructuredListCell>
        <StructuredListCell @head={{true}}>Purpose</StructuredListCell>
      </StructuredListRow>
    </StructuredListHead>
    <StructuredListBody>
      {{#each SELECTION_ROWS as |row index|}}
        <StructuredListRow @id={{concat "row-" index}} as |StructuredListInput|>
          <StructuredListCell>{{row.environment}}</StructuredListCell>
          <StructuredListCell>{{row.region}}</StructuredListCell>
          <StructuredListCell>{{row.purpose}}</StructuredListCell>
          <StructuredListInput
            title={{row.environment}}
            name="row-0"
            aria-label={{row.environment}}
          />
          <StructuredListCell>
            <CheckmarkFilled
              @svgClass="cds--structured-list-svg"
              @ariaLabel="select an option"
            />
          </StructuredListCell>
        </StructuredListRow>
      {{/each}}
    </StructuredListBody>
  </StructuredListWrapper>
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

### Initial Selection

`@selectedInitialRow` on `StructuredListWrapper` selects the row whose `@id` it names, with `@selection`, when the list renders.

```gts
// As in an example above: app/fixtures/structured-list.gts.

import { concat } from '@ember/helper';
import {
  StructuredListBody,
  StructuredListCell,
  StructuredListHead,
  StructuredListWrapper,
} from 'carbon-components-ember/components';
import CheckmarkFilled from 'carbon-components-ember/components/icons/checkmark-filled';
import { SELECTION_ROWS } from '../fixtures/structured-list.gts';

<template>
  <StructuredListWrapper
    @selection={{true}}
    @isCondensed={{false}}
    @selectedInitialRow="row-2"
    aria-label="Deployment environments"
    as |StructuredListRow|
  >
    <StructuredListHead>
      <StructuredListRow @head={{true}}>
        <StructuredListCell @head={{true}}>Environment</StructuredListCell>
        <StructuredListCell @head={{true}}>Region</StructuredListCell>
        <StructuredListCell @head={{true}}>Purpose</StructuredListCell>
      </StructuredListRow>
    </StructuredListHead>
    <StructuredListBody>
      {{#each SELECTION_ROWS as |row index|}}
        <StructuredListRow @id={{concat "row-" index}} as |StructuredListInput|>
          <StructuredListCell>{{row.environment}}</StructuredListCell>
          <StructuredListCell>{{row.region}}</StructuredListCell>
          <StructuredListCell>{{row.purpose}}</StructuredListCell>
          <StructuredListInput
            title={{row.environment}}
            name="row-0"
            aria-label={{row.environment}}
          />
          <StructuredListCell>
            <CheckmarkFilled
              @svgClass="cds--structured-list-svg"
              @ariaLabel="select an option"
            />
          </StructuredListCell>
        </StructuredListRow>
      {{/each}}
    </StructuredListBody>
  </StructuredListWrapper>
</template>
```

### With Background Layer

```gts
// As in an example above: SELECTION_ROWS.

import { concat } from '@ember/helper';
import {
  StructuredListBody,
  StructuredListCell,
  StructuredListHead,
  StructuredListWrapper,
} from 'carbon-components-ember/components';
import CheckmarkFilled from 'carbon-components-ember/components/icons/checkmark-filled';
import { SELECTION_ROWS, WithLayer } from '../fixtures/structured-list.gts';

<template>
  <WithLayer as |layer|>
    <StructuredListWrapper
      @selection={{true}}
      @isCondensed={{false}}
      aria-label="Deployment environments"
      as |StructuredListRow|
    >
      <StructuredListHead>
        <StructuredListRow @head={{true}}>
          <StructuredListCell @head={{true}}>Environment</StructuredListCell>
          <StructuredListCell @head={{true}}>Region</StructuredListCell>
          <StructuredListCell @head={{true}}>Purpose</StructuredListCell>
        </StructuredListRow>
      </StructuredListHead>
      <StructuredListBody>
        {{#each SELECTION_ROWS as |row index|}}
          <StructuredListRow
            @id={{concat "layer-" layer "-row-" index}}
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
            <StructuredListCell>
              <CheckmarkFilled
                @svgClass="cds--structured-list-svg"
                @ariaLabel="select an option"
              />
            </StructuredListCell>
          </StructuredListRow>
        {{/each}}
      </StructuredListBody>
    </StructuredListWrapper>
  </WithLayer>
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

### Condensed

`@isCondensed` gives the rows less padding.

```gts
import {
  StructuredListBody,
  StructuredListCell,
  StructuredListHead,
  StructuredListWrapper,
} from 'carbon-components-ember/components';

<template>
  <StructuredListWrapper
    @isCondensed={{true}}
    @isFlush={{false}}
    aria-label="Service status"
    as |StructuredListRow|
  >
    <StructuredListHead>
      <StructuredListRow @head={{true}}>
        <StructuredListCell @head={{true}}>Service</StructuredListCell>
        <StructuredListCell @head={{true}}>Status</StructuredListCell>
        <StructuredListCell @head={{true}}>Description</StructuredListCell>
      </StructuredListRow>
    </StructuredListHead>
    <StructuredListBody>
      <StructuredListRow>
        <StructuredListCell @noWrap={{true}}>API gateway</StructuredListCell>
        <StructuredListCell>Online</StructuredListCell>
        <StructuredListCell>
          Routes and secures application traffic across environments.
        </StructuredListCell>
      </StructuredListRow>
      <StructuredListRow>
        <StructuredListCell @noWrap={{true}}>Data warehouse</StructuredListCell>
        <StructuredListCell>Maintenance</StructuredListCell>
        <StructuredListCell>
          Scheduled maintenance begins Friday at 22:00 UTC.
        </StructuredListCell>
      </StructuredListRow>
    </StructuredListBody>
  </StructuredListWrapper>
</template>
```

### Flush

`@isFlush` removes the outer columns' side padding. It has no effect with `@selection`.

```gts
import {
  StructuredListBody,
  StructuredListCell,
  StructuredListHead,
  StructuredListWrapper,
} from 'carbon-components-ember/components';

<template>
  <StructuredListWrapper
    @isCondensed={{false}}
    @isFlush={{true}}
    aria-label="Service status"
    as |StructuredListRow|
  >
    <StructuredListHead>
      <StructuredListRow @head={{true}}>
        <StructuredListCell @head={{true}}>Service</StructuredListCell>
        <StructuredListCell @head={{true}}>Status</StructuredListCell>
        <StructuredListCell @head={{true}}>Description</StructuredListCell>
      </StructuredListRow>
    </StructuredListHead>
    <StructuredListBody>
      <StructuredListRow>
        <StructuredListCell @noWrap={{true}}>API gateway</StructuredListCell>
        <StructuredListCell>Online</StructuredListCell>
        <StructuredListCell>
          Routes and secures application traffic across environments.
        </StructuredListCell>
      </StructuredListRow>
      <StructuredListRow>
        <StructuredListCell @noWrap={{true}}>Data warehouse</StructuredListCell>
        <StructuredListCell>Maintenance</StructuredListCell>
        <StructuredListCell>
          Scheduled maintenance begins Friday at 22:00 UTC.
        </StructuredListCell>
      </StructuredListRow>
    </StructuredListBody>
  </StructuredListWrapper>
</template>
```

### With Search And Pagination

A list the user filters with `Search` and pages through with `Pagination`. The story keeps the term, page and page size, and renders the rows that match on the current page.

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Pagination,
  Search,
  StructuredListBody,
  StructuredListCell,
  StructuredListHead,
  StructuredListWrapper,
} from 'carbon-components-ember/components';

import type { PaginationChange } from 'carbon-components-ember/components/pagination';

const SERVICES = [
  { service: 'API gateway', status: 'Online', region: 'Frankfurt' },
  { service: 'Data warehouse', status: 'Maintenance', region: 'Dallas' },
  { service: 'Identity', status: 'Online', region: 'London' },
  { service: 'Message queue', status: 'Online', region: 'Sydney' },
  { service: 'Object storage', status: 'Degraded', region: 'Tokyo' },
  { service: 'Search index', status: 'Online', region: 'Frankfurt' },
  { service: 'Billing', status: 'Online', region: 'Dallas' },
  { service: 'Notifications', status: 'Offline', region: 'London' },
];

const PAGE_SIZES = [5, 10];

interface ServiceQuery {
  query: string;
  page: number;
  pageSize: number;
}

const matching = (query: string) =>
  SERVICES.filter(({ service, region }) =>
    `${service} ${region}`.toLowerCase().includes(query.trim().toLowerCase()),
  );

const onPage = (services: typeof SERVICES, { page, pageSize }: ServiceQuery) =>
  services.slice((page - 1) * pageSize, page * pageSize);

const state = trackedObject<ServiceQuery>({
  query: '',
  page: 1,
  pageSize: 5,
});

const search = (event: Event) => {
  state.query = (event.target as HTMLInputElement).value;
  state.page = 1;
};

const turnPage = ({ page, pageSize }: PaginationChange) => {
  state.page = page;
  state.pageSize = pageSize;
};

<template>
  <Search
    @labelText="Filter services"
    placeholder="Filter by service or region"
    {{on "input" search}}
  />
  {{#let (matching state.query) as |services|}}
    <StructuredListWrapper aria-label="Services" as |StructuredListRow|>
      <StructuredListHead>
        <StructuredListRow @head={{true}}>
          <StructuredListCell @head={{true}}>Service</StructuredListCell>
          <StructuredListCell @head={{true}}>Status</StructuredListCell>
          <StructuredListCell @head={{true}}>Region</StructuredListCell>
        </StructuredListRow>
      </StructuredListHead>
      <StructuredListBody>
        {{#each (onPage services state) as |row|}}
          <StructuredListRow>
            <StructuredListCell
              @noWrap={{true}}
            >{{row.service}}</StructuredListCell>
            <StructuredListCell>{{row.status}}</StructuredListCell>
            <StructuredListCell>{{row.region}}</StructuredListCell>
          </StructuredListRow>
        {{/each}}
      </StructuredListBody>
    </StructuredListWrapper>
    <Pagination
      @page={{state.page}}
      @pageSize={{state.pageSize}}
      @pageSizes={{PAGE_SIZES}}
      @totalItems={{services.length}}
      @onChange={{turnPage}}
    />
  {{/let}}
</template>
```

### Skeleton

`StructuredListSkeleton` stands in for the list while its content loads.

```gts
import { StructuredListSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="structured-list-story__skeleton">
    <StructuredListSkeleton @rowCount={{5}} />
  </div>
</template>
```
