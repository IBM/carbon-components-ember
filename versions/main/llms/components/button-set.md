# Button/Set Of Buttons

Buttons side by side, flush against each other, or stacked with `@stacked`. With `@fluid`, the set grows with its container, up to a width set by the number of buttons, and stacks the buttons when the container is too narrow for them. Render the buttons with the `Button` it yields. A fluid set sorts them by kind, ghost buttons first and the primary button last, and puts the primary button on top when it stacks them. Other sets keep the order they're written in: list the primary button last side by side, and first with `@stacked`.

```js
import { ButtonSet } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@fluid` | `boolean` |  | Grows with its container, up to a width set by the number of buttons, and stacks the buttons when the container is too narrow for them. |
| `@stacked` | `boolean` |  | Stacks the buttons vertically. A fluid set stacks by itself. |

## Blocks

- default block: Yields a Button. A fluid set sorts the ones it yields by kind, as Carbon React's does, after anything else in the block.
  - yields `Button` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import style from 'ember-style-modifier';
import { ButtonSet } from 'carbon-components-ember/components';

import type { ButtonSignature } from 'carbon-components-ember/components/button';

type Kind = ButtonSignature['Args']['kind'];

const SETS: Record<string, { label: string; kind: Kind }[]> = {
  'One button': [{ label: 'Primary', kind: 'primary' }],
  'A danger button': [{ label: 'Danger', kind: 'danger' }],
  'A ghost button': [{ label: 'Ghost', kind: 'ghost' }],
  'Two buttons': [
    { label: 'Secondary', kind: 'secondary' },
    { label: 'Primary', kind: 'primary' },
  ],
  'Two buttons with one ghost': [
    { label: 'Ghost', kind: 'ghost' },
    { label: 'Primary', kind: 'primary' },
  ],
  'Three buttons': [
    { label: 'Secondary', kind: 'secondary' },
    { label: 'Secondary 2', kind: 'secondary' },
    { label: 'Primary', kind: 'primary' },
  ],
  'Three buttons with one ghost': [
    { label: 'Ghost', kind: 'ghost' },
    { label: 'Secondary', kind: 'secondary' },
    { label: 'Primary', kind: 'primary' },
  ],
  'Three buttons with one danger': [
    { label: 'Ghost', kind: 'ghost' },
    { label: 'Secondary', kind: 'secondary' },
    { label: 'Danger', kind: 'danger' },
  ],
  'Four buttons': [
    { label: 'Tertiary', kind: 'tertiary' },
    { label: 'Secondary', kind: 'secondary' },
    { label: 'Secondary 2', kind: 'secondary' },
    { label: 'Primary', kind: 'primary' },
  ],
  'Four buttons with one ghost': [
    { label: 'Ghost', kind: 'ghost' },
    { label: 'Secondary', kind: 'secondary' },
    { label: 'Secondary 2', kind: 'secondary' },
    { label: 'Primary', kind: 'primary' },
  ],
  'Four buttons with danger ghost': [
    { label: 'Danger-ghost', kind: 'danger--ghost' },
    { label: 'Secondary', kind: 'secondary' },
    { label: 'Secondary 2', kind: 'secondary' },
    { label: 'Danger', kind: 'danger' },
  ],
};

const buttonsFor = (name: string) => SETS[name] ?? [];

const widthStyle = (width: number) => ({ 'inline-size': `${width}px` });

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="button-set-story__frame" {{style (widthStyle 600)}}>
    <ButtonSet as |Button|>
      {{#each (buttonsFor "Two buttons") as |button|}}
        <Button @kind={{button.kind}} {{on "click" onClick}}>
          {{button.label}}
        </Button>
      {{/each}}
    </ButtonSet>
  </div>
</template>
```

### Fluid

```gts
// As in an example above: SETS.

import style from 'ember-style-modifier';
import { ButtonSet } from 'carbon-components-ember/components';

import type { ButtonSignature } from 'carbon-components-ember/components/button';

type Kind = ButtonSignature['Args']['kind'];

const buttonsFor = (name: string) => SETS[name] ?? [];

const widthStyle = (width: number) => ({ 'inline-size': `${width}px` });

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="button-set-story__frame" {{style (widthStyle 600)}}>
    <ButtonSet @fluid={{true}} as |Button|>
      {{#each (buttonsFor "Three buttons with one danger") as |button|}}
        <Button @kind={{button.kind}} {{on "click" onClick}}>
          {{button.label}}
        </Button>
      {{/each}}
    </ButtonSet>
  </div>
</template>
```
