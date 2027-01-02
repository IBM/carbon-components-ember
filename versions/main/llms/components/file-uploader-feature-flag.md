# FileUploader/Feature Flag

With the `enable-enhanced-file-uploader` flag, `@onChange` reports every change to the files: adding, removing and clearing them, as its data's `action` says. Without it, as in Carbon React, it reports only added files. The yielded `getCurrentFiles` and `setCurrentFiles` read and replace the files, here to disable them; unlike React's ref, they're there without the flag too. This page turns every flag on, as Carbon React's does.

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

### Enhanced Callbacks

```gts
import { FeatureFlags, FileUploader } from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const accept = ['.jpg', '.png'];
const maxFileSize = 1024 * 1024;
const onAddFiles = (...values: unknown[]) =>
  console.log('onAddFiles', ...values);
const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onDelete = (...values: unknown[]) => console.log('onDelete', ...values);

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <FileUploader
          @accept={{accept}}
          @buttonKind="primary"
          @buttonLabel="Add file(s)"
          @disabled={{false}}
          @filenameStatus="edit"
          @iconDescription="Remove uploaded file"
          @labelDescription="Open the Actions panel to see the callback data when adding or removing files"
          @labelTitle="Enhanced FileUploader Demo"
          @maxFileSize={{maxFileSize}}
          @multiple={{true}}
          @name=""
          @size="md"
          @onAddFiles={{onAddFiles}}
          @onChange={{onChange}}
          @onClick={{onClick}}
          @onDelete={{onDelete}}
        />

      </FeatureFlags>
    </div>
  </div>
</template>
```

### Controlled File State

```gts
import {
  Button,
  FeatureFlags,
  FileUploader,
} from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

import type { FileUploaderFileItem } from 'carbon-components-ember/components/file-uploader';

const accept = ['.jpg', '.png'];
const maxFileSize = 1024 * 1024;
const onAddFiles = (...values: unknown[]) =>
  console.log('onAddFiles', ...values);
const onChange = (...values: unknown[]) => console.log('onChange', ...values);
const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onDelete = (...values: unknown[]) => console.log('onDelete', ...values);

const allDisabled = (getCurrentFiles: () => FileUploaderFileItem[]) => {
  const files = getCurrentFiles();

  return files.length > 0 && files.every((file) => file.disabled);
};

const toggleFiles = (
  getCurrentFiles: () => FileUploaderFileItem[],
  setCurrentFiles: (files: FileUploaderFileItem[]) => void,
) => {
  const disabled = !allDisabled(getCurrentFiles);

  setCurrentFiles(getCurrentFiles().map((file) => ({ ...file, disabled })));
};

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <FileUploader
          @accept={{accept}}
          @buttonKind="primary"
          @buttonLabel="Add file(s)"
          @disabled={{false}}
          @filenameStatus="edit"
          @iconDescription="Remove uploaded file"
          @labelDescription="Add files, then disable or enable them with the button below."
          @labelTitle="Enhanced FileUploader Demo"
          @maxFileSize={{maxFileSize}}
          @multiple={{true}}
          @name=""
          @size="md"
          @onAddFiles={{onAddFiles}}
          @onChange={{onChange}}
          @onClick={{onClick}}
          @onDelete={{onDelete}}
          as |clearFiles getCurrentFiles setCurrentFiles|
        >
          <Button
            @kind="ghost"
            @size="sm"
            {{on "click" (fn toggleFiles getCurrentFiles setCurrentFiles)}}
          >
            {{if (allDisabled getCurrentFiles) "Enable files" "Disable files"}}
          </Button>
        </FileUploader>

      </FeatureFlags>
    </div>
  </div>
</template>
```
