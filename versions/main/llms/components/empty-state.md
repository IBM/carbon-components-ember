# Patterns/Prebuilt patterns/Empty states/EmptyState

Tells people why a page or panel has nothing to show and what they can do about it, as Carbon for IBM Products' `EmptyState`. Import it from `carbon-components-ember/ibm-products`. Give it a `@title`, a `@subtitle` (or a `<:subtitle>` block for links or a tooltip), an optional image with `@illustration`, and an `@action` button and `@link`, which can go to a route with `route`, `models` and `query`, and take `attributes` for their elements. For a ready-made illustration, use a variant such as `NoDataEmptyState`.

```js
import { EmptyState } from 'carbon-components-ember/ibm-products';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@action` | `EmptyStateAction` |  | A button, shown when it has `text` and `onClick`, `href`, `route` or `externalRoute`. |
| `@illustration` | `string` |  | The `src` of an image to show. |
| `@illustrationDescription` | `string` |  | The image's alt text. |
| `@illustrationPosition` | `"top" \| "bottom" \| "left" \| "right"` | `'top'` | Where the image sits next to the text. |
| `@link` | `EmptyStateLink` |  | A link, shown when it has `text` and `href`, `route` or `externalRoute`. |
| `@headingAs` | `"h1" \| "h2" \| "h3" \| "h4" \| "h5" \| "h6"` | `'h2'` | The heading's element. Use `h1` on a page of its own. |
| `@size` | `"sm" \| "lg"` | `'lg'` | The size of the illustration and the text. |
| `@subtitle` | `string` |  | The text under the title. Use the `<:subtitle>` block for a link or a tooltip. |
| `@title` (required) | `string` |  | The heading. |

## Blocks

- `<:subtitle>`: Rich content in place of `@subtitle`, such as a link or a tooltip.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { EmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <EmptyState
    @title="Start by adding data assets"
    @subtitle="Click Upload assets to upload your data"
    @action={{actionFor "none" onClick}}
    @link={{linkFor false undefined}}
  />
</template>

// app/fixtures/empty-state.gts
import Add from 'carbon-components-ember/components/icons/add';

import type {
  EmptyStateAction,
  EmptyStateLink,
} from 'carbon-components-ember/components/ibm-products/empty-state';

// The args and helpers Carbon for IBM Products' empty state pages share.
export interface EmptyStateStoryArgs {
  title: string;
  subtitle?: string;
  size?: 'lg' | 'sm';
  illustrationPosition?: 'top' | 'right' | 'bottom' | 'left';
  illustrationTheme?: 'light' | 'dark';
  /** Story control: no button, a text one, or one with an icon. */
  action?: 'none' | 'text' | 'icon';
  /** Story control: shows the documentation link. */
  link?: boolean;
  /** Story control: the link's `target`. */
  linkTarget?: string;
  onClick: (event: MouseEvent) => void;
}

export const actionFor = (
  kind: EmptyStateStoryArgs['action'],
  onClick: EmptyStateStoryArgs['onClick'],
): EmptyStateAction | undefined => {
  if (kind === 'text') {
    return { text: 'Create new', onClick };
  }

  if (kind === 'icon') {
    return {
      text: 'Create new',
      onClick,
      renderIcon: Add,
      iconDescription: 'Add icon',
    };
  }

  return undefined;
};

export const linkFor = (
  show?: boolean,
  target?: string,
): EmptyStateLink | undefined =>
  show
    ? {
        text: 'View documentation',
        href: 'https://www.carbondesignsystem.com',
        target,
      }
    : undefined;
```

### With Tooltip In Subtitle

```gts
import { Tooltip } from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';
import { EmptyState } from 'carbon-components-ember/ibm-products';

<template>
  <EmptyState @title="Start by adding data assets">
    <:subtitle>
      Click
      <span>here</span>
      to upload your data
      <Tooltip
        @label="Facts and statistics collected together for reference or analysis"
        as |trigger|
      >
        <button
          {{trigger}}
          type="button"
          class="ibm-products-empty-state-story__tooltip-trigger"
          aria-label="Data"
        >
          <Information />
        </button>
      </Tooltip>
    </:subtitle>
  </EmptyState>
</template>
```

### With Custom Illustration

```gts
// As in an example above: app/fixtures/empty-state.gts.

import { EmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <EmptyState
    @title="Start by adding data assets"
    @subtitle="Click Upload assets to upload your data"
    @illustration="ibm-products/empty-state-bright-magnifying-glass.svg"
    @illustrationDescription="Test alt text"
    @action={{actionFor "none" onClick}}
    @link={{linkFor false undefined}}
  />
</template>
```

### With Action

```gts
// As in an example above: app/fixtures/empty-state.gts.

import { EmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <EmptyState
    @title="Start by adding data assets"
    @subtitle="Click Upload assets to upload your data"
    @action={{actionFor "text" onClick}}
    @link={{linkFor false undefined}}
  />
</template>
```

### With Action Icon Button

```gts
// As in an example above: app/fixtures/empty-state.gts.

import { EmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <EmptyState
    @title="Start by adding data assets"
    @subtitle="Click Upload assets to upload your data"
    @action={{actionFor "icon" onClick}}
    @link={{linkFor false undefined}}
  />
</template>
```

### With Link

```gts
// As in an example above: app/fixtures/empty-state.gts.

import { EmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <EmptyState
    @title="Start by adding data assets"
    @subtitle="Click Upload assets to upload your data"
    @action={{actionFor "none" onClick}}
    @link={{linkFor true "_blank"}}
  />
</template>
```

### With Action And Link

```gts
// As in an example above: app/fixtures/empty-state.gts.

import { EmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <EmptyState
    @title="Start by adding data assets"
    @subtitle="Click Upload assets to upload your data"
    @action={{actionFor "icon" onClick}}
    @link={{linkFor true undefined}}
  />
</template>
```
