# FormGroup

`FormGroup` renders a `<fieldset>` with a `<legend>`, used to group related form controls together under a shared heading.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/form-group.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/form/usage) | [Accessibility](https://www.carbondesignsystem.com/components/form/accessibility)

```js
import { FormGroup } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` | `false` | Specify whether the FormGroup should be disabled |
| `@invalid` | `boolean` | `false` | Specify whether the FormGroup is invalid |
| `@legendId` | `string` |  | Provide id for the fieldset legend which corresponds to the fieldset `aria-labelledby` |
| `@legendText` | `string` |  | Provide the text to be rendered inside of the fieldset legend |
| `@message` | `boolean` | `false` | Specify whether the message should be displayed in the FormGroup |
| `@messageText` | `string` |  | Provide the text for the message in the FormGroup |

## Blocks

- default block
- `<:legendText>`: The legend, in place of `@legendText`, when it's more than plain text, such as one with a required marker. An AI label goes in `<:decorator>`, where the group has one, so the group's name leaves it out.

## Element

`...attributes` are applied to `HTMLFieldSetElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`FormGroup` renders a `<fieldset>` with a `<legend>` from `@legendText`, to group related controls under one heading.

```gts
import { Checkbox, FormGroup, Stack } from 'carbon-components-ember/components';

<template>
  <FormGroup
    @legendId="form-group-1"
    @legendText="Contact preferences"
    @disabled={{false}}
    @invalid={{false}}
    @message={{false}}
    @messageText="Form group message"
    class="form-group-story__form-group"
  >
    <Stack @gap={{3}}>
      <Checkbox @id="form-group-email" @labelText="Email" />
      <Checkbox @id="form-group-phone" @labelText="Phone" />
      <Checkbox @id="form-group-text-message" @labelText="Text message" />
    </Stack>
  </FormGroup>
</template>
```

### Disabled

Passing `@disabled={{true}}` disables the `<fieldset>`, which disables every form control nested inside of it.

```gts
import { Checkbox, FormGroup, Stack } from 'carbon-components-ember/components';

<template>
  <FormGroup
    @legendId="form-group-1"
    @legendText="Disabled FormGroup"
    @disabled={{true}}
    @invalid={{false}}
    @message={{false}}
    @messageText="Form group message"
    class="form-group-story__form-group"
  >
    <Stack @gap={{3}}>
      <Checkbox @id="form-group-email" @labelText="Email" />
      <Checkbox @id="form-group-phone" @labelText="Phone" />
      <Checkbox @id="form-group-text-message" @labelText="Text message" />
    </Stack>
  </FormGroup>
</template>
```

### Invalid

Passing `@invalid={{true}}` marks the `<fieldset>` as invalid via `data-invalid`. `@message={{true}}` renders `@messageText` below the group’s contents, commonly used to surface a validation message.

```gts
import { Checkbox, FormGroup, Stack } from 'carbon-components-ember/components';

<template>
  <FormGroup
    @legendId="form-group-1"
    @legendText="Invalid FormGroup"
    @disabled={{false}}
    @invalid={{true}}
    @message={{true}}
    @messageText="A valid value is required"
    class="form-group-story__form-group"
  >
    <Stack @gap={{3}}>
      <Checkbox @id="form-group-email" @labelText="Email" />
      <Checkbox @id="form-group-phone" @labelText="Phone" />
      <Checkbox @id="form-group-text-message" @labelText="Text message" />
    </Stack>
  </FormGroup>
</template>
```
