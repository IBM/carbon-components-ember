# File uploads/Item

A single file chip with an optional media preview or file-type icon.

Used by `FileUploads` for staged uploads (a `FileUpload`, with live status and a remove button), and directly for a file already attached to a sent message via `@readOnly` (a `FileUpload` or a `FileAttachment` - the latter for a message restored from conversation history, where there is no live `File`).

```js
import { FileUploadItem } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@upload` (required) | `FileUpload \| FileAttachment` |  | The file to show: a `FileUpload` being uploaded, or a `FileAttachment` of a sent message. |
| `@readOnly` | `boolean` | `false` | Renders the chip without status or a remove button, for a file on an already-sent message. |
| `@removeFileLabel` | `string` | `'Remove file'` | Names the remove button when no `@removeFileNamedLabel` is given. |
| `@removeFileNamedLabel` | `string` |  | The remove button's exact accessible name, which states the file's name. |
| `@uploadingFileLabel` | `string` | `'Uploading file'` | Names the progress while the file uploads. |
| `@errorDescription` | `string` |  | States the failure in the chip's accessible name, ahead of the upload's own error message. |
| `@fallbackLabel` | `string` | `'Attachment'` | Text shown when the file's name is not known. |
| `@onRemove` | `(detail: FileRemoveEventDetail) => void` |  | Called with `{ fileId }` when the remove button is clicked. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import {
  FileStatusValue,
  FileUploadItem,
} from 'carbon-components-ember/ai-chat';

import type { FileUploadItemSignature } from 'carbon-components-ember/components/ai-chat/file-upload-item';

const notesFile = new File(['hello'], 'notes.txt', { type: 'text/plain' });

// Typed as the full union so stories can pass either a `FileUpload` or a
// `FileAttachment` (inferred from the literal, `@upload` would narrow to
// the former).
const defaultUpload = {
  id: '1',
  file: notesFile,
  status: FileStatusValue.EDIT,
} as FileUploadItemSignature['Args']['upload'];

const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

<template>
  <FileUploadItem @upload={{defaultUpload}} @onRemove={{onRemove}} />
</template>
```

### Uploading

```gts
import {
  FileStatusValue,
  FileUploadItem,
} from 'carbon-components-ember/ai-chat';

const notesFile = new File(['hello'], 'notes.txt', { type: 'text/plain' });

const upload = { id: '1', file: notesFile, status: FileStatusValue.UPLOADING };
const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

<template>
  <FileUploadItem @upload={{upload}} @onRemove={{onRemove}} />
</template>
```

### Success

`success` is the transient state shown the moment an upload succeeds (a brief checkmark).

```gts
import {
  FileStatusValue,
  FileUploadItem,
} from 'carbon-components-ember/ai-chat';

const notesFile = new File(['hello'], 'notes.txt', { type: 'text/plain' });

const upload = { id: '1', file: notesFile, status: FileStatusValue.SUCCESS };
const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

<template>
  <FileUploadItem @upload={{upload}} @onRemove={{onRemove}} />
</template>
```

### Complete

`complete` is the settled, persisted terminal state: no progress or success affordance at all.

```gts
import {
  FileStatusValue,
  FileUploadItem,
} from 'carbon-components-ember/ai-chat';

const notesFile = new File(['hello'], 'notes.txt', { type: 'text/plain' });

const upload = { id: '1', file: notesFile, status: FileStatusValue.COMPLETE };
const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

<template>
  <FileUploadItem @upload={{upload}} @onRemove={{onRemove}} />
</template>
```

### With Error

```gts
import {
  FileStatusValue,
  FileUploadItem,
} from 'carbon-components-ember/ai-chat';

const notesFile = new File(['hello'], 'notes.txt', { type: 'text/plain' });

const upload = {
  id: '1',
  file: notesFile,
  status: FileStatusValue.EDIT,
  isError: true,
  errorMessage: 'File exceeds the 10MB limit',
};
const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

<template>
  <FileUploadItem @upload={{upload}} @onRemove={{onRemove}} />
</template>
```

### Image Preview

```gts
import {
  FileStatusValue,
  FileUploadItem,
} from 'carbon-components-ember/ai-chat';

const SVG_SOURCE =
  '<svg xmlns="http://www.w3.org/2000/svg" width="36" height="36"><rect width="36" height="36" fill="#0f62fe"/></svg>';

const photoFile = new File([SVG_SOURCE], 'photo.svg', {
  type: 'image/svg+xml',
});

const upload = { id: '1', file: photoFile, status: FileStatusValue.EDIT };
const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

<template>
  <FileUploadItem @upload={{upload}} @onRemove={{onRemove}} />
</template>
```

### Video Preview

```gts
import {
  FileStatusValue,
  FileUploadItem,
} from 'carbon-components-ember/ai-chat';

const videoFile = new File(['not a real video'], 'clip.mp4', {
  type: 'video/mp4',
});

const upload = { id: '1', file: videoFile, status: FileStatusValue.EDIT };
const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

<template>
  <FileUploadItem @upload={{upload}} @onRemove={{onRemove}} />
</template>
```

### Read Only

A file on an already-sent message: no status and no remove button.

```gts
import {
  FileStatusValue,
  FileUploadItem,
} from 'carbon-components-ember/ai-chat';

const reportFile = new File(['%PDF-1.4'], 'report.pdf', {
  type: 'application/pdf',
});

const upload = { id: '1', file: reportFile, status: FileStatusValue.COMPLETE };
const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

<template>
  <FileUploadItem
    @upload={{upload}}
    @onRemove={{onRemove}}
    @readOnly={{true}}
  />
</template>
```

### Read Only Attachment

A `FileAttachment` - a file restored from conversation history, known only by its name and type.

```gts
import { FileUploadItem } from 'carbon-components-ember/ai-chat';

const upload = { id: '1', name: 'report.pdf', mimeType: 'application/pdf' };
const onRemove = (...values: unknown[]) => console.log('onRemove', ...values);

<template>
  <FileUploadItem
    @upload={{upload}}
    @onRemove={{onRemove}}
    @readOnly={{true}}
  />
</template>
```

### Gallery

```gts
import {
  FileStatusValue,
  FileUploadItem,
} from 'carbon-components-ember/ai-chat';

const SVG_SOURCE =
  '<svg xmlns="http://www.w3.org/2000/svg" width="36" height="36"><rect width="36" height="36" fill="#0f62fe"/></svg>';

const notesFile = new File(['hello'], 'notes.txt', { type: 'text/plain' });

const photoFile = new File([SVG_SOURCE], 'photo.svg', {
  type: 'image/svg+xml',
});

const EDIT = FileStatusValue.EDIT;

<template>
  <div class="ai-chat-file-upload-item-story__row">
    <FileUploadItem @upload={{hash id="1" file=notesFile status=EDIT}} />
    <FileUploadItem @upload={{hash id="2" file=photoFile status=EDIT}} />
    <FileUploadItem
      @readOnly={{true}}
      @upload={{hash id="3" name="report.pdf" mimeType="application/pdf"}}
    />
  </div>
</template>
```
