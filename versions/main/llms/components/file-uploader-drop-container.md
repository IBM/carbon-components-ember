# FileUploader/FileUploaderDropContainer

A drop target for files, with a hidden file picker as the click/keyboard fallback. It calls `@onAddFiles` with the added files (each marked `invalidFileType` when it doesn’t match `@accept` or exceeds `@maxFileSize`), but doesn’t list them: render a `FileUploaderItem` per file next to it, so each file’s status can progress on its own. See the drag-and-drop example applications on the `FileUploader` page.

```js
import { FileUploaderDropContainer } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@accept` | `string[]` |  | Specify the types of files that this input should be able to receive |
| `@disabled` | `boolean` |  | Specify whether file input is disabled |
| `@id` | `string` |  | Provide a unique id for the underlying `<input>` node |
| `@labelText` | `string` | `'Add file'` | Provide the label text to be read by screen readers when interacting with this control |
| `@maxFileSize` | `number` |  | Maximum file size allowed in bytes. Files larger than this are marked invalid |
| `@multiple` | `boolean` | `false` | Specify if the component should accept multiple files to upload |
| `@name` | `string` |  | Provide a name for the underlying `<input>` node |
| `@onAddFiles` | `(event: Event, data: { addedFiles: FileUploaderAddedFile[]; }) => void` |  | Called after files are added, either by drop or by the file picker |
| `@pattern` | `string` | `'.[0-9a-z]+$'` | Provide a custom regex pattern used to extract a file's extension |
| `@required` | `boolean` |  | Specify if the file input is required |

## Element

`...attributes` are applied to `HTMLButtonElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { FileUploaderDropContainer } from 'carbon-components-ember/components';

const accept = ['image/jpeg', 'image/png'];
const maxFileSize = 1024 * 1024;
const onAddFiles = (...values: unknown[]) =>
  console.log('onAddFiles', ...values);

<template>
  <FileUploaderDropContainer
    @accept={{accept}}
    @disabled={{false}}
    @labelText="Drag and drop files here or click to upload"
    @maxFileSize={{maxFileSize}}
    @multiple={{true}}
    @name=""
    @onAddFiles={{onAddFiles}}
  />
</template>
```
