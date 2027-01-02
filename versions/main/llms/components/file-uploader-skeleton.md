# FileUploader/FileUploaderSkeleton

A loading placeholder for a `FileUploader`: the title, the description and the button. It takes no arguments; any attributes are applied to its root `<div>`.

```js
import { FileUploaderSkeleton } from 'carbon-components-ember/components';
```

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { FileUploaderSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="file-uploader-file-uploader-skeleton-story__container">
    <FileUploaderSkeleton />
  </div>
</template>
```
