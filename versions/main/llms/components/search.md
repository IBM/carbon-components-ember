# Search

Search allows users to enter a term to be used to find specific content, filtering out results that don't match.

Attributes go to the `<input>`, so `{{on "input"}}` hears every change with the `input` event, and the term is `event.target.value`; debounce it yourself for an expensive search. Clearing the field with its close button or Escape fires one more `input` event with the empty value, then calls `@onClear`. Pass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/search.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/search/usage) | [Accessibility](https://www.carbondesignsystem.com/components/search/accessibility)

```js
import { Search } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<input>`. |
| `@onClear` | `() => void` |  | Called once the field is cleared, with its close button or Escape. |
| `@labelText` | `string` |  | The field's label, which is visually hidden and names the input. |
| `@value` | `string` |  | The field's value. It goes back to this unless you update it as the user types. |
| `@defaultValue` | `string` |  | The field's initial value, when it isn't controlled by `@value`. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` | `'md'` | The field's height. |
| `@expandable` | `boolean` |  | Gives the search a table toolbar search's styles: expandable when true, persistent when false. Leave it out for a plain search. |
| `@isExpanded` | `boolean` |  | Whether the search is expanded. Collapsed, it hides its clear button, as in Carbon React. An expandable search shows it as expanded; when set, that is yours to keep, and without it, pressing the search expands it, and pressing outside it collapses it again while it is empty. |
| `@renderIcon` | `IconComponent` |  | The magnifier's icon. Defaults to the search icon. |
| `@light` | `boolean` |  | `true` to use the light version. |
| `@disabled` | `boolean` |  | `true` to disable the field. |
| `@id` | `string` |  | The `id` of the `<input>`. Defaults to a generated one. |
| `@closeButtonLabelText` | `string` | `'Clear search input'` | The clear button's label. |

## Element

`...attributes` are applied to `HTMLInputElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Search` is a text field with a magnifier and a button that clears it. `@labelText` names the field and `@size` sets its height.

```gts
import { Search } from 'carbon-components-ember/components';

const onClear = (...values: unknown[]) => console.log('onClear', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="search-story__container">

    <Search
      @labelText="Site search"
      @size="md"
      @closeButtonLabelText="Clear search input"
      @onClear={{onClear}}
      placeholder="Placeholder text"
      type="search"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Expandable

`@expandable` shows only the magnifier until it is pressed, then expands the field. Pressing outside it collapses it again while it is empty.

```gts
import { Search } from 'carbon-components-ember/components';

const onClear = (...values: unknown[]) => console.log('onClear', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="search-story__container">

    <Search
      @labelText="Site search"
      @size="md"
      @expandable={{true}}
      @closeButtonLabelText="Clear search input"
      @onClear={{onClear}}
      placeholder="Placeholder text"
      type="search"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### With Layer

```gts
import { Layer, Search } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { SearchSignature } from 'carbon-components-ember/components/search';

type Args = SearchSignature['Args'] & {
  /** Story-only: the `<input>`'s `placeholder` attribute. */
  placeholder?: string;
  /** Story-only: the `<input>`'s `type` attribute. */
  type?: string;
  /** Story-only: called on each `input`, through `{{on "input"}}`. */
  onInput: (event: Event) => void;
};

const SearchOnLayer = <template>
  <Search
    @labelText="{{@args.labelText}} ({{@layer}})"
    placeholder={{@args.placeholder}}
    @closeButtonLabelText={{@args.closeButtonLabelText}}
    @size={{@args.size}}
    type={{@args.type}}
    @expandable={{@args.expandable}}
    @disabled={{@args.disabled}}
    @onClear={{@args.onClear}}
    {{on "input" @args.onInput}}
  />
</template> satisfies TOC<{
  Args: { args: Args; layer: string };
}>;

const args: Args = {
  closeButtonLabelText: 'Clear search input',
  labelText: 'Site search',
  placeholder: 'Placeholder text',
  size: 'md',
  type: 'search',
  onInput: (...values: unknown[]) => console.log('onInput', ...values),
  onClear: (...values: unknown[]) => console.log('onClear', ...values),
};

<template>
  <div class="search-story__container">

    <div class="search-story__padded">
      <SearchOnLayer @args={{args}} @layer="background" />
    </div>
    <Layer @withBackground={{true}} class="search-story__padded">
      <SearchOnLayer @args={{args}} @layer="layer 1" />
      <Layer @withBackground={{true}} class="search-story__next-layer">
        <SearchOnLayer @args={{args}} @layer="layer 2" />
      </Layer>
    </Layer>

  </div>
</template>
```

### Expandable With Layer

The field takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
// As in an example above: Args, SearchOnLayer.

import { Layer, Search } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { SearchSignature } from 'carbon-components-ember/components/search';

const args: Args = {
  closeButtonLabelText: 'Clear search input',
  labelText: 'Site search',
  placeholder: 'Placeholder text',
  size: 'md',
  type: 'search',
  onInput: (...values: unknown[]) => console.log('onInput', ...values),
  onClear: (...values: unknown[]) => console.log('onClear', ...values),
  expandable: true,
};

<template>
  <div class="search-story__container">

    <div class="search-story__padded">
      <SearchOnLayer @args={{args}} @layer="background" />
    </div>
    <Layer @withBackground={{true}} class="search-story__padded">
      <SearchOnLayer @args={{args}} @layer="layer 1" />
      <Layer @withBackground={{true}} class="search-story__next-layer">
        <SearchOnLayer @args={{args}} @layer="layer 2" />
      </Layer>
    </Layer>

  </div>
</template>
```

### With Value

```gts
import { Search } from 'carbon-components-ember/components';

const onClear = (...values: unknown[]) => console.log('onClear', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="search-story__container">

    <Search
      @labelText="Search"
      @defaultValue="my search"
      @size="md"
      @closeButtonLabelText="Clear search input"
      @onClear={{onClear}}
      placeholder="Placeholder text"
      type="search"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Small

```gts
import { Search } from 'carbon-components-ember/components';

const onClear = (...values: unknown[]) => console.log('onClear', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="search-story__container">

    <Search
      @labelText="Small search"
      @size="sm"
      @closeButtonLabelText="Clear search input"
      @onClear={{onClear}}
      placeholder="Placeholder text"
      type="search"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Disabled

```gts
import { Search } from 'carbon-components-ember/components';

const onClear = (...values: unknown[]) => console.log('onClear', ...values);
const onInput = (...values: unknown[]) => console.log('onInput', ...values);

<template>
  <div class="search-story__container">

    <Search
      @labelText="Disabled search"
      @size="md"
      @disabled={{true}}
      @closeButtonLabelText="Clear search input"
      @onClear={{onClear}}
      placeholder="Placeholder text"
      type="search"
      {{on "input" onInput}}
    />

  </div>
</template>
```

### Skeleton

`SearchSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { SearchSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="search-story__container">
    <SearchSkeleton />
  </div>
</template>
```
