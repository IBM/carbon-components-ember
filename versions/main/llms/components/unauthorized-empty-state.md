# Patterns/Prebuilt patterns/Empty states/UnauthorizedEmptyState

An `EmptyState` with Carbon for IBM Products' illustration for when someone isn't allowed to see the content. Import it from `carbon-components-ember/ibm-products`. `@illustrationTheme` picks the light or dark illustration; the rest is `EmptyState`'s: `@title`, `@subtitle` (or a `<:subtitle>` block), `@size`, `@illustrationPosition`, and an `@action` and `@link`, which can go to a route.

```js
import { UnauthorizedEmptyState } from 'carbon-components-ember/ibm-products';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@title` (required) | `string` |  | The heading. |
| `@size` | `"sm" \| "lg"` | `'lg'` | The size of the illustration and the text. |
| `@link` | `EmptyStateLink` |  | A link, shown when it has `text` and `href`, `route` or `externalRoute`. |
| `@action` | `EmptyStateAction` |  | A button, shown when it has `text` and `onClick`, `href`, `route` or `externalRoute`. |
| `@illustrationDescription` | `string` |  | The image's alt text. |
| `@illustrationPosition` | `"top" \| "bottom" \| "left" \| "right"` | `'top'` | Where the image sits next to the text. |
| `@headingAs` | `"h1" \| "h2" \| "h3" \| "h4" \| "h5" \| "h6"` | `'h2'` | The heading's element. Use `h1` on a page of its own. |
| `@subtitle` | `string` |  | The text under the title. Use the `<:subtitle>` block for a link or a tooltip. |
| `@illustrationTheme` | `"light" \| "dark"` | `'light'` | The page's theme, for the illustration's colors: `light` or `dark`. |

## Blocks

- `<:subtitle>`: Rich content in place of `@subtitle`, such as a link or a tooltip.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { UnauthorizedEmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <UnauthorizedEmptyState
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

### With Dark Mode Illustration

```gts
// As in an example above: app/fixtures/empty-state.gts.

import { UnauthorizedEmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <UnauthorizedEmptyState
    @title="Start by adding data assets"
    @subtitle="Click Upload assets to upload your data"
    @illustrationTheme="dark"
    @action={{actionFor "none" onClick}}
    @link={{linkFor false undefined}}
  />
</template>
```

### With Action

```gts
// As in an example above: app/fixtures/empty-state.gts.

import { UnauthorizedEmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <UnauthorizedEmptyState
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

import { UnauthorizedEmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <UnauthorizedEmptyState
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

import { UnauthorizedEmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <UnauthorizedEmptyState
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

import { UnauthorizedEmptyState } from 'carbon-components-ember/ibm-products';
import { actionFor, linkFor } from '../fixtures/empty-state.gts';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <UnauthorizedEmptyState
    @title="Start by adding data assets"
    @subtitle="Click Upload assets to upload your data"
    @action={{actionFor "icon" onClick}}
    @link={{linkFor true undefined}}
  />
</template>
```
