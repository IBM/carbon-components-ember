# FileUploader

`FileUploader` lets a user upload one or more files via a button that opens the native file picker, showing every selected file with the same `@filenameStatus`. It's the simple case; for a real upload flow — where files progress through their own `uploading` → `complete`/`edit` states independently, and users can drag and drop files onto the page — compose `FileUploaderDropContainer` and `FileUploaderItem` directly (see the drag-and-drop example applications).

`FileUploader` yields what Carbon React's ref offers: a `clearFiles` action that resets the selected-file list, e.g. once a caller has finished uploading every file, and `getCurrentFiles` and `setCurrentFiles`, which read and replace the files (see the Feature Flag page). React's ref has those two only with the `enable-enhanced-file-uploader` flag; `FileUploader` yields them whatever the flag.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/file-uploader.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/file-uploader/usage) | [Accessibility](https://www.carbondesignsystem.com/components/file-uploader/accessibility)

```js
import { FileUploader } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@accept` | `string[]` |  | Specify the types of files that this input should be able to receive |
| `@buttonKind` | `"primary" \| "secondary" \| "tertiary" \| "ghost" \| "danger" \| "danger--primary" \| "danger--tertiary" \| "danger--ghost"` |  | Specify the type of the underlying `FileUploaderButton` |
| `@buttonLabel` | `string` |  | Provide the label text read by screen readers for the upload button |
| `@disabled` | `boolean` |  | Specify whether file input is disabled. As in Carbon React, it leaves the files' remove buttons enabled: disable a file with `setCurrentFiles`. |
| `@filenameStatus` (required) | `"edit" \| "complete" \| "uploading"` |  | Specify the status applied to every selected file |
| `@iconDescription` | `string` |  | Provide a description for the status icon, read by screen readers |
| `@labelDescription` | `string` |  | Specify the description text of this FileUploader |
| `@labelTitle` | `string` |  | Specify the title text of this FileUploader |
| `@maxFileSize` | `number` |  | Maximum file size allowed in bytes. Files larger than this are marked invalid |
| `@multiple` | `boolean` |  | Specify if the component should accept multiple files to upload |
| `@name` | `string` |  | Provide a name for the underlying `<input>` node |
| `@onAddFiles` | `(event: Event, data: { addedFiles: FileUploaderAddedFile[]; }) => void` |  | Called after files are added, before they're marked invalid/filtered |
| `@onChange` | `(event: Event, data: FileUploaderChange) => void` |  | Called when files are added. With Carbon's `enable-enhanced-file-uploader` flag, as in Carbon React, also when a file is removed or the files are cleared. |
| `@onClick` | `(event: Event) => void` |  | Called each time a selected file's status icon is activated |
| `@onDelete` | `(event: Event, data: FileUploaderDeletion) => void` |  | Called when a selected file is removed (only reachable when `@filenameStatus` is `'edit'`) |
| `@size` | `"sm" \| "md" \| "lg" \| "xs" \| "small" \| "field"` |  | Specify the size of the FileUploaderButton, from a list of available sizes |

## Blocks

- default block: Yields what Carbon React's ref offers: `clearFiles` empties the list, e.g. after a successful upload, and `getCurrentFiles` and `setCurrentFiles` read and replace the files, e.g. to disable some. React's ref has those two only with `enable-enhanced-file-uploader`; they're yielded whatever the flag.
  - yields `clearFiles` (`() => void`)
  - yields `getCurrentFiles` (`() => FileUploaderFileItem[]`)
  - yields `setCurrentFiles` (`(files: FileUploaderFileItem[]) => void`)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A button opens the file picker, and each file picked is listed with the `@filenameStatus` icon, here `edit`, whose button removes the file. Unless `@size` is set, the button and items take the size of the surrounding layout.

```gts
import { FileUploader } from 'carbon-components-ember/components';

const accept = ['.jpg', '.png'];
const maxFileSize = 1024 * 1024;
const onAddFiles = (...values: unknown[]) =>
  console.log('onAddFiles', ...values);
const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onDelete = (...values: unknown[]) => console.log('onDelete', ...values);

<template>
  <div class="cds--file__container">
    <FileUploader
      @accept={{accept}}
      @buttonKind="primary"
      @buttonLabel="Add file"
      @disabled={{false}}
      @filenameStatus="edit"
      @iconDescription="Delete file"
      @labelDescription="Max file size is 1 MB. Only .jpg files are supported."
      @labelTitle="Upload files"
      @maxFileSize={{maxFileSize}}
      @multiple={{true}}
      @name=""
      @size="md"
      @onAddFiles={{onAddFiles}}
      @onChange={{onChange}}
      @onClick={{onClick}}
      @onDelete={{onDelete}}
    />
  </div>
</template>
```

### With Clear Files

The yielded `clearFiles` action resets the selected-file list, e.g. once every file has been uploaded.

```gts
import { Button, FileUploader } from 'carbon-components-ember/components';

const accept = ['.jpg', '.png'];
const maxFileSize = 1024 * 1024;
const onAddFiles = (...values: unknown[]) =>
  console.log('onAddFiles', ...values);
const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onDelete = (...values: unknown[]) => console.log('onDelete', ...values);

<template>
  <FileUploader
    @accept={{accept}}
    @buttonKind="primary"
    @buttonLabel="Add file"
    @disabled={{false}}
    @filenameStatus="edit"
    @iconDescription="Delete file"
    @labelDescription="Max file size is 1 MB. Only .jpg and .png files are supported."
    @labelTitle="Upload files"
    @maxFileSize={{maxFileSize}}
    @multiple={{true}}
    @name=""
    @size="md"
    @onAddFiles={{onAddFiles}}
    @onChange={{onChange}}
    @onClick={{onClick}}
    @onDelete={{onDelete}}
    as |clearFiles|
  >
    <Button @kind="ghost" @size="sm" {{on "click" clearFiles}}>
      Clear files
    </Button>
  </FileUploader>
</template>
```

### File Uploader Item

`FileUploaderItem` is one file in the list: its `@name`, `@status` (`uploading`, `complete` or `edit`) and, with `@invalid`, `@errorSubject` and `@errorBody`. `@onDelete` is called when it is removed.

```gts
import { FileUploaderItem } from 'carbon-components-ember/components';

const onDelete = (...values: unknown[]) => console.log('onDelete', ...values);

<template>
  <FileUploaderItem
    @align="bottom"
    @autoAlign={{false}}
    @disabled={{false}}
    @errorBody="1 MB max file size. Select a new file and try again."
    @errorSubject="File size exceeds limit"
    @iconDescription="Delete file"
    @invalid={{false}}
    @name="THIS IS A VERY LONG FILENAME WHICH WILL BE TRUNCATED"
    @size="md"
    @status="edit"
    @uuid="storybook-file"
    @onDelete={{onDelete}}
  />
</template>
```

### File Uploader Item (invalid)

With `@invalid`, the item shows `@errorSubject` and `@errorBody`.

```gts
import { FileUploaderItem } from 'carbon-components-ember/components';

const onDelete = (...values: unknown[]) => console.log('onDelete', ...values);

<template>
  <FileUploaderItem
    @align="bottom"
    @autoAlign={{false}}
    @disabled={{false}}
    @errorBody="1 MB max file size. Select a new file and try again."
    @errorSubject="File size exceeds limit"
    @iconDescription="Delete file"
    @invalid={{true}}
    @name="THIS IS A VERY LONG FILENAME WHICH WILL BE TRUNCATED"
    @size="md"
    @status="edit"
    @uuid="storybook-file"
    @onDelete={{onDelete}}
  />
</template>
```

### File Uploader Drop Container

`FileUploaderDropContainer` is a drop target with a hidden file picker. It calls `@onAddFiles` with the files added, and `@multiple` lets it take more than one. Files that fail `@accept` or `@maxFileSize` still arrive, marked `invalidFileType`.

```gts
import { FileUploaderDropContainer } from 'carbon-components-ember/components';

const accept = ['image/jpeg', 'image/png'];
const maxFileSize = 1024 * 1024;
const onAddFiles = (...values: unknown[]) =>
  console.log('onAddFiles', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <FileUploaderDropContainer
    @accept={{accept}}
    @disabled={{false}}
    @labelText="Drag and drop files here or click to upload"
    @maxFileSize={{maxFileSize}}
    @multiple={{true}}
    @name=""
    @onAddFiles={{onAddFiles}}
    {{on "click" onClick}}
  />
</template>
```

### Drag And Drop Upload Container Example Application

`FileUploaderDropContainer` renders the drop target (with a hidden file picker fallback) and calls `@onAddFiles` with whatever files were added, without rendering the selected-file list itself — that’s left to the caller so each file’s status can progress independently, most commonly by rendering a `FileUploaderItem` per file. This example simulates a real upload: each file starts `uploading`, becomes `complete`, and then `edit` (so it can be removed) once its simulated upload finishes. `SimulatedUpload` stands in for your upload code.

```gts
import { trackedObject } from '@ember/reactive/collections';
import Component from '@glimmer/component';
import { task, timeout } from 'ember-concurrency';
import {
  FileUploaderDropContainer,
  FileUploaderItem,
  FormItem,
} from 'carbon-components-ember/components';
import captureElement from '../modifiers/capture-element.ts';

import type { FileUploaderSignature } from 'carbon-components-ember/components/file-uploader';
import type { FileUploaderAddedFile } from 'carbon-components-ember/components/file-uploader/file-uploader-drop-container';
import type { FileUploaderItemSignature } from 'carbon-components-ember/components/file-uploader/file-uploader-item';

type Size = FileUploaderItemSignature['Args']['size'];

type Status = 'uploading' | 'edit' | 'complete';

// One meta covers the uploader and its sub-components (as React's does), so
// the story args are the union of what each story's component takes.
type StoryArgs = Omit<
  FileUploaderSignature['Args'],
  'onClick' | 'onDelete' | 'filenameStatus' | 'size'
> & {
  filenameStatus?: Status;
  size?: Size;
  // Always a spy, set on the meta.
  onClick: (event: Event) => void;
  onDelete?: (...args: unknown[]) => void;
  // FileUploaderItem
  align?: FileUploaderItemSignature['Args']['align'];
  autoAlign?: boolean;
  status?: Status;
  uuid?: string;
  invalid?: boolean;
  errorBody?: string;
  errorSubject?: string;
  // FileUploaderDropContainer
  labelText?: string;
};

interface UploadedFile {
  uuid: string;
  name: string;
  filesize: number;
  status: Status;
  iconDescription: string;
  invalid?: boolean;
  invalidFileType?: boolean;
  errorSubject?: string;
  errorBody?: string;
}

let nextId = 0;

/** Stands in for an app's upload: `uploading` -> `complete` -> `edit`. */
class SimulatedUpload extends Component<{
  Args: { onProgress: (uuid: string, changes: Partial<UploadedFile>) => void };
  Blocks: { default: [upload: (uuid: string) => void] };
}> {
  // A task, so that it stops with the story. Fixed (rather than React's
  // random) delays keep the tests predictable.
  finishUpload = task(async (uuid: string) => {
    await timeout(500);
    this.args.onProgress(uuid, {
      status: 'complete',
      iconDescription: 'Upload complete',
    });
    await timeout(1000);
    this.args.onProgress(uuid, {
      status: 'edit',
      iconDescription: 'Delete file',
    });
  });

  upload = (uuid: string) => {
    void this.finishUpload.perform(uuid);
  };

  <template>{{yield this.upload}}</template>
}

function uploadState(args: StoryArgs) {
  const state = trackedObject<{ files: UploadedFile[] }>({ files: [] });
  let dropArea: HTMLElement | undefined;

  const update = (uuid: string, changes: Partial<UploadedFile>) => {
    state.files = state.files.map((file) =>
      file.uuid === uuid ? { ...file, ...changes } : file,
    );
  };

  const uploadFile = (file: UploadedFile, upload: (uuid: string) => void) => {
    if (file.filesize > 512000) {
      update(file.uuid, {
        status: 'edit',
        iconDescription: 'Delete file',
        invalid: true,
        errorSubject: 'File size exceeds limit',
        errorBody: '1 MB max file size. Select a new file and try again.',
      });

      return;
    }

    if (file.invalidFileType) {
      update(file.uuid, {
        status: 'edit',
        iconDescription: 'Delete file',
        invalid: true,
        errorSubject: 'Invalid file type',
        errorBody: `"${file.name}" does not have a valid file type.`,
      });

      return;
    }

    upload(file.uuid);
  };

  const addFiles = (
    upload: (uuid: string) => void,
    event: Event,
    { addedFiles }: { addedFiles: FileUploaderAddedFile[] },
  ) => {
    event.stopPropagation();
    args.onAddFiles?.(event, { addedFiles });
    const newFiles: UploadedFile[] = addedFiles.map((file) => ({
      uuid: `example-file-${++nextId}`,
      name: file.name,
      filesize: file.size,
      status: 'uploading',
      iconDescription: 'Uploading',
      invalidFileType: file.invalidFileType,
    }));

    if (args.multiple) {
      state.files = [...state.files, ...newFiles];
      newFiles.forEach((file) => uploadFile(file, upload));
    } else if (newFiles[0]) {
      state.files = [newFiles[0]];
      uploadFile(newFiles[0], upload);
    }
  };

  const captureDropArea = (element: HTMLElement) => {
    dropArea = element;
  };

  const deleteFile = (event: Event, { uuid }: { uuid: string }) => {
    args.onDelete?.(event, { uuid });
    // The deleted file's button had focus: hand it to the drop area.
    dropArea?.focus();
    state.files = state.files.filter((file) => file.uuid !== uuid);
  };

  return { state, update, addFiles, captureDropArea, deleteFile };
}

const args: StoryArgs = {
  accept: ['image/jpeg', 'image/png'],
  buttonKind: 'primary',
  buttonLabel: 'Add file',
  disabled: false,
  filenameStatus: 'edit',
  iconDescription: 'Delete file',
  labelDescription: 'Max file size is 1 MB. Only .jpg files are supported.',
  labelTitle: 'Upload files',
  maxFileSize: 1024 * 1024,
  multiple: true,
  name: '',
  size: 'md',
  onAddFiles: (...values: unknown[]) => console.log('onAddFiles', ...values),
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onClick: (...values: unknown[]) => console.log('onClick', ...values),
  onDelete: (...values: unknown[]) => console.log('onDelete', ...values),
  labelText: 'Drag and drop files here or click to upload',
};
const accept = ['image/jpeg', 'image/png'];
const maxFileSize = 1024 * 1024;
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const { state, update, addFiles, captureDropArea, deleteFile } =
  uploadState(args);

<template>
  <div class="file-uploader-story__container">
    <SimulatedUpload @onProgress={{update}} as |upload|>
      <FormItem>
        <p class="cds--file--label">Upload files</p>
        <p class="cds--label-description">Max file size is 1 MB. Supported file
          types are .jpg and .png.</p>
        <FileUploaderDropContainer
          @accept={{accept}}
          @disabled={{false}}
          @labelText="Drag and drop files here or click to upload"
          @maxFileSize={{maxFileSize}}
          @multiple={{true}}
          @name=""
          @onAddFiles={{fn addFiles upload}}
          {{captureElement captureDropArea}}
          {{on "click" onClick}}
        />
        <div class="cds--file-container cds--file-container--drop">
          {{#each state.files key="uuid" as |file|}}
            <FileUploaderItem
              @disabled={{false}}
              @uuid={{file.uuid}}
              @name={{file.name}}
              @size="md"
              @status={{file.status}}
              @iconDescription={{file.iconDescription}}
              @invalid={{file.invalid}}
              @errorSubject={{file.errorSubject}}
              @errorBody={{file.errorBody}}
              @onDelete={{deleteFile}}
            />
          {{/each}}
        </div>
      </FormItem>
    </SimulatedUpload>
  </div>
</template>

// app/modifiers/capture-element.ts
import { modifier } from 'ember-modifier';

/**
 * Hands the element to `onInsert` once it renders, as a React ref would, for
 * a component that measures its element or drives it itself (`.click()`,
 * `.value = ''`).
 */
export default modifier(
  (element: HTMLElement, [onInsert]: [(element: HTMLElement) => void]) => {
    onInsert(element);
  },
);
```

### Drag And Drop Upload Single Container Example Application

The same example with `@multiple` off: a file added replaces the one before. `SimulatedUpload` stands in for your upload code.

```gts
// As in an example above: StoryArgs, SimulatedUpload, uploadState, app/modifiers/capture-element.ts.

import { trackedObject } from '@ember/reactive/collections';
import Component from '@glimmer/component';
import { task, timeout } from 'ember-concurrency';
import {
  FileUploaderDropContainer,
  FileUploaderItem,
  FormItem,
} from 'carbon-components-ember/components';
import captureElement from '../modifiers/capture-element.ts';

import type { FileUploaderSignature } from 'carbon-components-ember/components/file-uploader';
import type { FileUploaderAddedFile } from 'carbon-components-ember/components/file-uploader/file-uploader-drop-container';
import type { FileUploaderItemSignature } from 'carbon-components-ember/components/file-uploader/file-uploader-item';

type Size = FileUploaderItemSignature['Args']['size'];

type Status = 'uploading' | 'edit' | 'complete';

interface UploadedFile {
  uuid: string;
  name: string;
  filesize: number;
  status: Status;
  iconDescription: string;
  invalid?: boolean;
  invalidFileType?: boolean;
  errorSubject?: string;
  errorBody?: string;
}

let nextId = 0;

const args: StoryArgs = {
  accept: ['image/jpeg', 'image/png'],
  buttonKind: 'primary',
  buttonLabel: 'Add file',
  disabled: false,
  filenameStatus: 'edit',
  iconDescription: 'Delete file',
  labelDescription: 'Max file size is 1 MB. Only .jpg files are supported.',
  labelTitle: 'Upload files',
  maxFileSize: 1024 * 1024,
  multiple: false,
  name: '',
  size: 'md',
  onAddFiles: (...values: unknown[]) => console.log('onAddFiles', ...values),
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
  onClick: (...values: unknown[]) => console.log('onClick', ...values),
  onDelete: (...values: unknown[]) => console.log('onDelete', ...values),
  labelText: 'Drag and drop a file here or click to upload',
};
const accept = ['image/jpeg', 'image/png'];
const maxFileSize = 1024 * 1024;
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const { state, update, addFiles, captureDropArea, deleteFile } =
  uploadState(args);

<template>
  <div class="file-uploader-story__container">
    <SimulatedUpload @onProgress={{update}} as |upload|>
      <FormItem>
        <p class="cds--file--label">Upload files</p>
        <p class="cds--label-description">Max file size is 1 MB. Supported file
          types are .jpg and .png.</p>
        <FileUploaderDropContainer
          @accept={{accept}}
          @disabled={{false}}
          @labelText="Drag and drop a file here or click to upload"
          @maxFileSize={{maxFileSize}}
          @multiple={{false}}
          @name=""
          @onAddFiles={{fn addFiles upload}}
          {{captureElement captureDropArea}}
          {{on "click" onClick}}
        />
        <div class="cds--file-container cds--file-container--drop">
          {{#each state.files key="uuid" as |file|}}
            <FileUploaderItem
              @disabled={{false}}
              @uuid={{file.uuid}}
              @name={{file.name}}
              @size="md"
              @status={{file.status}}
              @iconDescription={{file.iconDescription}}
              @invalid={{file.invalid}}
              @errorSubject={{file.errorSubject}}
              @errorBody={{file.errorBody}}
              @onDelete={{deleteFile}}
            />
          {{/each}}
        </div>
      </FormItem>
    </SimulatedUpload>
  </div>
</template>
```

### Skeleton

`FileUploaderSkeleton` stands in for the component while its content loads.

```gts
import { FileUploaderSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="file-uploader-story__skeleton">
    <FileUploaderSkeleton />
  </div>
</template>
```
