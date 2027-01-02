# InlineCheckbox

`InlineCheckbox` is the checkbox in a table's selection cells, as Carbon React's. Its label is visually hidden, so `@ariaLabel` names it. It is controlled: pass `@checked` and update it from `@onChange`, which receives the new state, the `id` and the `change` event. `@onClick` receives the `click` event after an indeterminate checkbox is unchecked. `...attributes` go on the wrapping `<div>`.

```gts
<InlineCheckbox @id="select-row" @name="select-row" @ariaLabel="Select row" @checked={{this.checked}} @onChange={{this.update}} />
```

```js
import { InlineCheckbox } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@ariaLabel` (required) | `string` |  | Names the control, in a visually hidden label: Carbon React's `aria-label`. |
| `@checked` | `boolean` | `false` | Whether the control is checked, false unless set. It goes back to this unless `@onChange` updates it. An indeterminate control is unchecked. |
| `@disabled` | `boolean` |  | Disables the checkbox. |
| `@id` (required) | `string` |  | The `id` of the `<input>`, which its label points at. |
| `@indeterminate` | `boolean` |  | Whether the control is in an indeterminate state. |
| `@name` (required) | `string` |  | The `name` of the `<input>`. |
| `@onChange` | `(checked: boolean, id: string, event: Event) => void` |  | Called with the new checked state, the `<input>`'s id and the `change` event. |
| `@onClick` | `(event: MouseEvent) => void` |  | Called with the `click` event on the `<input>`, after an indeterminate control is unchecked. |
| `@title` | `string` |  | The label's tooltip. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import { InlineCheckbox } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ checked: false });

const onChange = (checked: boolean, id: string, event: Event) => {
  state.checked = checked;
  args.onChange?.(checked, id, event);
};

<template>
  <InlineCheckbox
    @id="inline-checkbox"
    @name="inline-checkbox"
    @ariaLabel="Select row"
    @checked={{state.checked}}
    @indeterminate={{false}}
    @disabled={{false}}
    @onChange={{onChange}}
  />
</template>
```

### Checked

```gts
import { trackedObject } from '@ember/reactive/collections';
import { InlineCheckbox } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ checked: true });

const onChange = (checked: boolean, id: string, event: Event) => {
  state.checked = checked;
  args.onChange?.(checked, id, event);
};

<template>
  <InlineCheckbox
    @id="inline-checkbox"
    @name="inline-checkbox"
    @ariaLabel="Select row"
    @checked={{state.checked}}
    @indeterminate={{false}}
    @disabled={{false}}
    @onChange={{onChange}}
  />
</template>
```

### Indeterminate

```gts
import { trackedObject } from '@ember/reactive/collections';
import { InlineCheckbox } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ checked: false });

const onChange = (checked: boolean, id: string, event: Event) => {
  state.checked = checked;
  args.onChange?.(checked, id, event);
};

<template>
  <InlineCheckbox
    @id="inline-checkbox"
    @name="inline-checkbox"
    @ariaLabel="Select row"
    @checked={{state.checked}}
    @indeterminate={{true}}
    @disabled={{false}}
    @onChange={{onChange}}
  />
</template>
```

### Disabled

```gts
import { trackedObject } from '@ember/reactive/collections';
import { InlineCheckbox } from 'carbon-components-ember/components';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({ checked: false });

const onChange = (checked: boolean, id: string, event: Event) => {
  state.checked = checked;
  args.onChange?.(checked, id, event);
};

<template>
  <InlineCheckbox
    @id="inline-checkbox"
    @name="inline-checkbox"
    @ariaLabel="Select row"
    @checked={{state.checked}}
    @indeterminate={{false}}
    @disabled={{true}}
    @onChange={{onChange}}
  />
</template>
```
