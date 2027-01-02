# FileUploader/FileUploaderButton

A button that opens the native file picker for a hidden `<input type="file">`, and then shows the picked file name (or the number of files) as its label unless `@disableLabelChanges` is set. `FileUploader` renders one; it can also be used on its own as the minimal button-triggered (non-drag-and-drop) upload pattern.

```js
import { FileUploaderButton } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@accept` | `string[]` |  | Specify the types of files that this input should be able to receive |
| `@buttonKind` | `"primary" \| "secondary" \| "tertiary" \| "ghost" \| "danger" \| "danger--primary" \| "danger--tertiary" \| "danger--ghost"` | `'primary'` | Specify the type of underlying button |
| `@disabled` | `boolean` | `false` | Specify whether file input is disabled |
| `@disableLabelChanges` | `boolean` | `false` | Specify whether you want to disable any updates to the button's label |
| `@id` | `string` |  | Provide a unique id for the underlying `<input>` node |
| `@labelText` | `string` | `'Add file'` | Provide the label text to be read by screen readers when interacting with this control |
| `@multiple` | `boolean` | `false` | Specify if the component should accept multiple files to upload |
| `@name` | `string` |  | Provide a name for the underlying `<input>` node |
| `@onChange` | `(event: Event) => void` |  | Called each time the `<input>` value changes |
| `@size` | `"sm" \| "md" \| "lg" \| "xs" \| "small" \| "field"` |  | Specify the size of the FileUploaderButton, from a list of available sizes |

## Element

`...attributes` are applied to `HTMLButtonElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { FileUploaderButton } from 'carbon-components-ember/components';

const accept = ['.jpg', '.png'];
const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <FileUploaderButton
    @labelText="Add file"
    @accept={{accept}}
    @multiple={{false}}
    @disabled={{false}}
    @disableLabelChanges={{false}}
    @onChange={{onChange}}
    @buttonKind="primary"
    @size="md"
  />
</template>
```
