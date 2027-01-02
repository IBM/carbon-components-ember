# File uploads

`FileUploads` displays a list of staged file uploads with status indicators (uploading / done / error), and announces upload-state changes to screen readers.

See also `FileUploadItem` (`AI Chat/File uploads/Item`), which renders a single chip and is also used for a file already attached to a sent message.

`@uploads` is controlled: removing a file calls `@onRemove` with `{ fileId }`, and the host passes a new array without it. Each upload's `status` is a `FileStatusValue`, which `carbon-components-ember/ai-chat` exports too.

```js
import { FileUploads } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@uploads` | `FileUpload[]` |  | The files to list, in order. |
| `@removeFileLabel` | `string` | `'Remove file'` | Names each remove button, unless `@getRemoveFileLabel` names it. |
| `@uploadingFileLabel` | `string` | `'Uploading file'` | Names a file's progress while it uploads. |
| `@fileRemovedLabel` | `string` | `'File removed.'` | Announced when a file is removed. |
| `@uploadSuccessLabel` | `string` | `'The file was uploaded successfully.'` | Announced when a file finishes uploading successfully. |
| `@uploadFailureLabel` | `string` | `'There was an error uploading the file.'` | Announced when a file fails to upload, ahead of the host's own reasons. |
| `@getRemoveFileLabel` | `(args: { name?: string \| undefined; }) => string` |  | Names one file's remove button, so each has its own name. A file with no name falls back to `@removeFileLabel`. |
| `@getFileUploadFailureText` | `(args: { messages: string[]; }) => string` |  | The announcement made when uploads fail. Receives one reason per failed file. Also states a failed chip's failure in its name. |
| `@getFilesAddedText` | `(args: { count: number; }) => string` |  | Announcement made when one or more files are added in the same frame. Receives the batch count. |
| `@getFilesUploadingText` | `(args: { count: number; }) => string` |  | Announcement made when one or more files begin uploading in the same frame. Receives the batch count. |
| `@onRemove` | `(detail: FileRemoveEventDetail) => void` |  | Called with `{ fileId }` when a file's remove button is clicked, after the removal is announced. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import { FileStatusValue, FileUploads } from 'carbon-components-ember/ai-chat';

import type {
  FileRemoveEventDetail,
  FileUpload,
} from 'carbon-components-ember/components/ai-chat/file-uploads';

const SVG_SOURCE =
  '<svg xmlns="http://www.w3.org/2000/svg" width="36" height="36"><rect width="36" height="36" fill="#0f62fe"/></svg>';

function sampleUploads(): FileUpload[] {
  return [
    {
      id: '1',
      file: new File(['hello'], 'notes.txt', { type: 'text/plain' }),
      status: FileStatusValue.UPLOADING,
    },
    {
      id: '2',
      file: new File(['a,b,c'], 'data.csv', { type: 'text/csv' }),
      status: FileStatusValue.EDIT,
    },
    {
      id: '3',
      file: new File([SVG_SOURCE], 'photo.svg', { type: 'image/svg+xml' }),
      status: FileStatusValue.EDIT,
    },
    {
      id: '4',
      file: new File(['{}'], 'broken.json', { type: 'application/json' }),
      status: FileStatusValue.EDIT,
      isError: true,
      errorMessage: 'File exceeds the 10MB limit',
    },
  ];
}

const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

const state = trackedObject({ uploads: sampleUploads() });

const remove = (detail: FileRemoveEventDetail) => {
  state.uploads = state.uploads.filter((upload) => upload.id !== detail.fileId);
  onRemove(detail);
};

<template>
  <div class="ai-chat-file-uploads-story__container">
    <FileUploads @uploads={{state.uploads}} @onRemove={{remove}} />
  </div>
</template>
```

### Custom Labels

The remove/uploading labels and every screen-reader announcement can be localized.

```gts
// As in an example above: sampleUploads.

import { trackedObject } from '@ember/reactive/collections';
import { FileStatusValue, FileUploads } from 'carbon-components-ember/ai-chat';

import type {
  FileRemoveEventDetail,
  FileUpload,
} from 'carbon-components-ember/components/ai-chat/file-uploads';

const SVG_SOURCE =
  '<svg xmlns="http://www.w3.org/2000/svg" width="36" height="36"><rect width="36" height="36" fill="#0f62fe"/></svg>';

const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

const state = trackedObject({ uploads: sampleUploads() });

const remove = (detail: FileRemoveEventDetail) => {
  state.uploads = state.uploads.filter((upload) => upload.id !== detail.fileId);
  onRemove(detail);
};

<template>
  <div class="ai-chat-file-uploads-story__container">
    <FileUploads
      @uploads={{state.uploads}}
      @removeFileLabel="Delete attachment"
      @uploadingFileLabel="Attachment uploading"
      @fileRemovedLabel="Attachment deleted."
      @onRemove={{remove}}
    />
  </div>
</template>
```

### Empty

With no uploads only the (empty) live regions render, so announcements survive the list going empty.

```gts
// As in an example above: sampleUploads.

import { trackedObject } from '@ember/reactive/collections';
import { FileStatusValue, FileUploads } from 'carbon-components-ember/ai-chat';

import type {
  FileRemoveEventDetail,
  FileUpload,
} from 'carbon-components-ember/components/ai-chat/file-uploads';

const SVG_SOURCE =
  '<svg xmlns="http://www.w3.org/2000/svg" width="36" height="36"><rect width="36" height="36" fill="#0f62fe"/></svg>';

const args = { uploads: [] };
const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

const state = trackedObject({ uploads: args.uploads ?? sampleUploads() });

const remove = (detail: FileRemoveEventDetail) => {
  state.uploads = state.uploads.filter((upload) => upload.id !== detail.fileId);
  onRemove(detail);
};

<template>
  <div class="ai-chat-file-uploads-story__container">
    <FileUploads @uploads={{state.uploads}} @onRemove={{remove}} />
  </div>
</template>
```
