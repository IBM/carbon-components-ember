# FormLabel

`FormLabel` renders a standalone `<label>` element styled to match the rest of the Carbon form controls. It is useful when you need a label that is not already built into a form control, such as when labeling a custom or composite widget.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/form-label.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/form/usage) | [Accessibility](https://www.carbondesignsystem.com/components/form/accessibility)

```js
import { FormLabel } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@id` | `string` |  | Provide a unique id for the given `FormLabel`. Used as the `for` attribute so the label is associated with its form control. |

## Blocks

- default block: Specify the content of the form label

## Element

`...attributes` are applied to `HTMLLabelElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`FormLabel` renders a standalone `<label>` with the form controls' label styles. `@id` is the `id` of the control it labels, its `for`.

```gts
import { FormLabel } from 'carbon-components-ember/components';

<template>
  <FormLabel>Form label</FormLabel>
</template>
```

### With Toggletip

Place a `Toggletip` (or `Tooltip`) beside a `FormLabel`, not inside it.

```gts
import {
  ActionableNotification,
  FormLabel,
  Toggletip,
} from 'carbon-components-ember/components';
import Information from 'carbon-components-ember/components/icons/information';

<template>
  <div class="form-label-story__wrapper form-label-story__row">
    <FormLabel>Form label with Toggletip</FormLabel>
    <Toggletip @align="bottom" as |t|>
      <t.Button @label="Show information">
        <Information />
      </t.Button>
      <t.Content>
        This can be used to provide more information about a field.
      </t.Content>
    </Toggletip>
  </div>
  <ActionableNotification
    @kind="info"
    @hideCloseButton={{true}}
    @lowContrast={{true}}
    @inline={{true}}
    @title="Accessibility note"
    class="form-label-story__notification"
    aria-label="Accessibility note on form labels"
  >
    <p>
      <strong>Note:</strong>
      It is not recommended to include interactive items, such as links or
      tooltips, inside a form label for accessibility reasons. For this reason,
      we place the tooltip and toggletip as sibling components rather than
      children. You can read more about this
      <a
        href="https://developer.mozilla.org/en-US/docs/Web/HTML/Element/label#accessibility_concerns"
      >here</a>
      and
      <a
        href="https://css-tricks.com/html-inputs-and-labels-a-love-story/#aa-dont-put-interactive-elements-inside-labels"
      >here</a>.
    </p>
  </ActionableNotification>
</template>
```

### Associated With Input

Pass `@id` to associate the label with a form control via the `for` attribute.

```gts
import { FormLabel } from 'carbon-components-ember/components';

<template>
  <FormLabel @id="my-input">Name</FormLabel>
  {{! eslint-disable-next-line ember/template-no-duplicate-id }}
  <input id="my-input" class="cds--text-input" type="text" />
</template>
```
