# FileUploader/FileUploaderItem

One selected file in a `FileUploader`: its name plus a status icon that follows `@status` (`uploading`, `complete`, or `edit`, which shows a delete button that calls `@onDelete` with the item’s `@uuid`). `@invalid` shows `@errorSubject`/`@errorBody` below it. Render one per file next to a `FileUploaderDropContainer` to build a drag-and-drop upload flow.

```js
import { FileUploaderItem } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'bottom'` | How the tooltip shown for a truncated file name aligns with it. |
| `@autoAlign` | `boolean` |  | **Experimental:** moves the tooltip shown for a truncated file name to keep it in view. |
| `@disabled` | `boolean` |  | Specify whether the file uploader item is disabled |
| `@errorBody` | `string` |  | Error message body for an invalid file upload |
| `@errorSubject` | `string` |  | Error message subject for an invalid file upload |
| `@iconDescription` | `string` |  | Description of the status icon (read by assistive technology) |
| `@invalid` | `boolean` |  | Specify if the currently uploaded file is invalid |
| `@name` | `string` |  | Name of the uploaded file |
| `@onDelete` | `(event: Event, data: { uuid: string; }) => void` |  | Called after the item is removed, with the item's `uuid` |
| `@size` | `"sm" \| "md" \| "lg" \| "xs"` |  | Specify the size of the item, from a list of available sizes |
| `@status` | `"edit" \| "complete" \| "uploading"` | `'uploading'` | Status of the file upload |
| `@uuid` | `string` |  | Unique identifier for the file, generated when omitted |

## Element

`...attributes` are applied to `HTMLSpanElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { FileUploaderItem } from 'carbon-components-ember/components';

const onDelete = (...values: unknown[]) => console.log('onDelete', ...values);

<template>
  <FileUploaderItem
    @autoAlign={{false}}
    @disabled={{false}}
    @errorBody="1 MB max file size. Select a new file and try again."
    @errorSubject="File size exceeds limit"
    @iconDescription="Delete file"
    @invalid={{false}}
    @name="THIS IS A VERY LONG FILENAME WHICH WILL BE TRUNCATED"
    @uuid="storybook-file"
    @onDelete={{onDelete}}
    @align="bottom"
    @size="md"
    @status="edit"
  />
</template>
```
