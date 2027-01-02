# FormItem

`FormItem` is a simple layout wrapper that provides consistent spacing between a form control and its label/helper text. It renders a `<div>` with the `cds--form-item` class around its contents and passes through any HTML attributes.

```js
import { FormItem } from 'carbon-components-ember/components';
```

## Blocks

- default block: Specify the content of the form item

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { FormItem, FormLabel } from 'carbon-components-ember/components';

<template>
  <FormItem>
    <FormLabel @id="name-input">Name</FormLabel>
    {{! eslint-disable-next-line ember/template-no-duplicate-id }}
    <input id="name-input" class="cds--text-input" type="text" />
  </FormItem>
</template>
```

### Custom Attributes

Any HTML attributes, including `class`, passed to `FormItem` are applied to the rendered `<div>`.

```gts
import { FormItem, FormLabel } from 'carbon-components-ember/components';

<template>
  <FormItem class="custom-form-item" data-test-form-item>
    <FormLabel @id="email-input">Email</FormLabel>
    {{! eslint-disable-next-line ember/template-no-duplicate-id }}
    <input id="email-input" class="cds--text-input" type="email" />
  </FormItem>
</template>
```
