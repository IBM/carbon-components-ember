import Component from '@glimmer/component';
import { trackedObject } from '@ember/reactive/collections';
import { task, timeout } from 'ember-concurrency';
import { expect, fn as spy, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import captureElement from '../modifiers/capture-element.ts';
import Button from './button.gts';
import FileUploader from './file-uploader.gts';
import FileUploaderButton from './file-uploader/file-uploader-button.gts';
import FileUploaderDropContainer from './file-uploader/file-uploader-drop-container.gts';
import FileUploaderItem from './file-uploader/file-uploader-item.gts';
import FileUploaderSkeleton from './file-uploader/file-uploader-skeleton.gts';
import FormItem from './form-item.gts';
import { NewPopoverAlignments } from './popover.gts';

import '#storybook/styles/file-uploader.css';

import type { FileUploaderSignature } from './file-uploader.gts';
import type { FileUploaderAddedFile } from './file-uploader/file-uploader-drop-container.gts';
import type { FileUploaderItemSignature } from './file-uploader/file-uploader-item.gts';

// Mirrors Carbon React's `Components/FileUploader` stories: `Default`,
// `FileUploaderItem`, `FileUploaderDropContainer`, the two drag-and-drop
// example applications and `Skeleton`. The docs-app's "clear files" example
// is `WithClearFiles`.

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

// The callback args are spies set once on the meta; the per-story arg sets
// below only hold data.
type DataArgs = Omit<
  StoryArgs,
  'onAddFiles' | 'onChange' | 'onClick' | 'onDelete'
>;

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

// What Carbon React's `ExampleDropContainerApp` / `ExampleDropContainerAppSingle`
// keep and do.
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

const fileUploaderArgs: DataArgs = {
  accept: ['.jpg', '.png'],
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
};

const fileUploaderItemArgs: DataArgs = {
  align: 'bottom',
  autoAlign: false,
  disabled: false,
  errorBody: '1 MB max file size. Select a new file and try again.',
  errorSubject: 'File size exceeds limit',
  iconDescription: 'Delete file',
  invalid: false,
  name: 'THIS IS A VERY LONG FILENAME WHICH WILL BE TRUNCATED',
  size: 'md',
  status: 'edit',
  uuid: 'storybook-file',
};

const dropContainerArgs: DataArgs = {
  accept: ['image/jpeg', 'image/png'],
  disabled: false,
  labelText: 'Drag and drop files here or click to upload',
  maxFileSize: 1024 * 1024,
  multiple: true,
  name: '',
  size: 'md',
};

const fileUploaderControls = [
  'accept',
  'buttonKind',
  'buttonLabel',
  'disabled',
  'filenameStatus',
  'iconDescription',
  'labelDescription',
  'labelTitle',
  'maxFileSize',
  'multiple',
  'name',
  'size',
];
const fileUploaderItemControls = Object.keys(fileUploaderItemArgs);
const dropContainerControls = Object.keys(dropContainerArgs).filter(
  (key) => key !== 'size',
);

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/FileUploader',
  component: FileUploader,
  subcomponents: {
    FileUploaderButton,
    FileUploaderSkeleton,
    FileUploaderItem,
    FileUploaderDropContainer,
  },
  parameters: {
    docs: {
      description: {
        component: `\`FileUploader\` lets a user upload one or more files via a button that opens the native file picker, showing every selected file with the same \`@filenameStatus\`. It's the simple case; for a real upload flow — where files progress through their own \`uploading\` → \`complete\`/\`edit\` states independently, and users can drag and drop files onto the page — compose \`FileUploaderDropContainer\` and \`FileUploaderItem\` directly (see the drag-and-drop example applications).

\`FileUploader\` yields what Carbon React's ref offers: a \`clearFiles\` action that resets the selected-file list, e.g. once a caller has finished uploading every file, and \`getCurrentFiles\` and \`setCurrentFiles\`, which read and replace the files (see the Feature Flag page). React's ref has those two only with the \`enable-enhanced-file-uploader\` flag; \`FileUploader\` yields them whatever the flag.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/file-uploader.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/file-uploader/usage) | [Accessibility](https://www.carbondesignsystem.com/components/file-uploader/accessibility)`,
      },
    },
  },
  args: {
    ...fileUploaderArgs,
    onAddFiles: spy(),
    onChange: spy(),
    onClick: spy(),
    onDelete: spy(),
  },
  argTypes: {
    align: { control: 'select', options: NewPopoverAlignments },
    buttonKind: {
      control: 'select',
      options: [
        'primary',
        'secondary',
        'danger',
        'ghost',
        'danger--primary',
        'tertiary',
      ],
    },
    filenameStatus: {
      control: 'select',
      options: ['edit', 'complete', 'uploading'],
    },
    status: {
      control: 'inline-radio',
      options: ['edit', 'complete', 'uploading'],
    },
    size: { control: 'select', options: ['xs', 'sm', 'md', 'lg'] },
  },
  render: (args) => <template>
    <div class="cds--file__container">
      <FileUploader
        @accept={{args.accept}}
        @buttonKind={{args.buttonKind}}
        @buttonLabel={{args.buttonLabel}}
        @disabled={{args.disabled}}
        @filenameStatus={{if args.filenameStatus args.filenameStatus "edit"}}
        @iconDescription={{args.iconDescription}}
        @labelDescription={{args.labelDescription}}
        @labelTitle={{args.labelTitle}}
        @maxFileSize={{args.maxFileSize}}
        @multiple={{args.multiple}}
        @name={{args.name}}
        @size={{args.size}}
        @onAddFiles={{args.onAddFiles}}
        @onChange={{args.onChange}}
        @onClick={{args.onClick}}
        @onDelete={{args.onDelete}}
      />
    </div>
  </template>,
});

export const Default = meta.story({
  parameters: {
    controls: { include: fileUploaderControls },
    docs: {
      description: {
        story:
          'A button opens the file picker, and each file picked is listed with the `@filenameStatus` icon, here `edit`, whose button removes the file. Unless `@size` is set, the button and items take the size of the surrounding layout.',
      },
    },
  },
});

Default.test(
  'lists picked files and removes them again',
  async ({ canvas, userEvent, args }) => {
    await userEvent.upload(
      canvas.getByLabelText('Add file'),
      new File(['a'], 'photo.png', { type: 'image/png' }),
    );
    await expect(canvas.getByText('photo.png')).toBeVisible();
    await expect(args.onChange).toHaveBeenLastCalledWith(
      expect.anything(),
      expect.objectContaining({ action: 'add' }),
    );

    await userEvent.click(
      canvas.getByRole('button', { name: 'Delete file - photo.png' }),
    );
    await expect(canvas.queryByText('photo.png')).toBeNull();
    await expect(args.onDelete).toHaveBeenCalledWith(
      expect.anything(),
      expect.objectContaining({ action: 'remove', currentFiles: [] }),
    );
    // Only with enable-enhanced-file-uploader, as in Carbon React.
    await expect(args.onChange).toHaveBeenCalledOnce();
  },
);

export const WithClearFiles = meta.story({
  args: {
    labelDescription:
      'Max file size is 1 MB. Only .jpg and .png files are supported.',
  },
  parameters: {
    controls: { include: fileUploaderControls },
    docs: {
      description: {
        story:
          'The yielded `clearFiles` action resets the selected-file list, e.g. once every file has been uploaded.',
      },
    },
  },
  render: (args) => <template>
    <FileUploader
      @accept={{args.accept}}
      @buttonKind={{args.buttonKind}}
      @buttonLabel={{args.buttonLabel}}
      @disabled={{args.disabled}}
      @filenameStatus={{if args.filenameStatus args.filenameStatus "edit"}}
      @iconDescription={{args.iconDescription}}
      @labelDescription={{args.labelDescription}}
      @labelTitle={{args.labelTitle}}
      @maxFileSize={{args.maxFileSize}}
      @multiple={{args.multiple}}
      @name={{args.name}}
      @size={{args.size}}
      @onAddFiles={{args.onAddFiles}}
      @onChange={{args.onChange}}
      @onClick={{args.onClick}}
      @onDelete={{args.onDelete}}
      as |clearFiles|
    >
      <Button @kind="ghost" @size="sm" {{on "click" clearFiles}}>
        Clear files
      </Button>
    </FileUploader>
  </template>,
});

WithClearFiles.test(
  'clears every selected file',
  async ({ canvas, userEvent, args }) => {
    await userEvent.upload(canvas.getByLabelText('Add file'), [
      new File(['a'], 'one.png', { type: 'image/png' }),
      new File(['b'], 'two.jpg', { type: 'image/jpeg' }),
    ]);
    await expect(canvas.getByText('one.png')).toBeVisible();
    await expect(canvas.getByText('two.jpg')).toBeVisible();

    await userEvent.click(canvas.getByRole('button', { name: 'Clear files' }));
    await expect(canvas.queryByText('one.png')).toBeNull();
    await expect(canvas.queryByText('two.jpg')).toBeNull();
    // Only with enable-enhanced-file-uploader, as in Carbon React.
    await expect(args.onChange).toHaveBeenCalledOnce();
  },
);

export const FileUploaderItemStory = meta.story({
  name: 'File Uploader Item',
  args: { ...fileUploaderItemArgs },
  parameters: {
    controls: { include: fileUploaderItemControls },
    docs: {
      description: {
        story:
          '`FileUploaderItem` is one file in the list: its `@name`, `@status` (`uploading`, `complete` or `edit`) and, with `@invalid`, `@errorSubject` and `@errorBody`. `@onDelete` is called when it is removed.',
      },
    },
  },
  render: (args) => <template>
    <FileUploaderItem
      @align={{args.align}}
      @autoAlign={{args.autoAlign}}
      @disabled={{args.disabled}}
      @errorBody={{args.errorBody}}
      @errorSubject={{args.errorSubject}}
      @iconDescription={{args.iconDescription}}
      @invalid={{args.invalid}}
      @name={{args.name}}
      @size={{args.size}}
      @status={{args.status}}
      @uuid={{args.uuid}}
      @onDelete={{args.onDelete}}
    />
  </template>,
});

FileUploaderItemStory.test(
  'reports its uuid when deleted',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(
      canvas.getByRole('button', {
        name: 'Delete file - THIS IS A VERY LONG FILENAME WHICH WILL BE TRUNCATED',
      }),
    );
    await expect(args.onDelete).toHaveBeenCalledWith(expect.anything(), {
      uuid: 'storybook-file',
    });
  },
);

export const FileUploaderItemInvalid = FileUploaderItemStory.extend({
  name: 'File Uploader Item (invalid)',
  args: { invalid: true },
  parameters: {
    docs: {
      description: {
        story:
          'With `@invalid`, the item shows `@errorSubject` and `@errorBody`.',
      },
    },
  },
});

FileUploaderItemInvalid.test('shows the error', async ({ canvas }) => {
  await expect(canvas.getByText('File size exceeds limit')).toBeVisible();
  await expect(
    canvas.getByText('1 MB max file size. Select a new file and try again.'),
  ).toBeVisible();
});

export const FileUploaderDropContainerStory = meta.story({
  name: 'File Uploader Drop Container',
  args: { ...dropContainerArgs },
  parameters: {
    controls: { include: dropContainerControls },
    docs: {
      description: {
        story:
          '`FileUploaderDropContainer` is a drop target with a hidden file picker. It calls `@onAddFiles` with the files added, and `@multiple` lets it take more than one. Files that fail `@accept` or `@maxFileSize` still arrive, marked `invalidFileType`.',
      },
    },
  },
  render: (args) => <template>
    <FileUploaderDropContainer
      @accept={{args.accept}}
      @disabled={{args.disabled}}
      @labelText={{args.labelText}}
      @maxFileSize={{args.maxFileSize}}
      @multiple={{args.multiple}}
      @name={{args.name}}
      @onAddFiles={{args.onAddFiles}}
      {{on "click" args.onClick}}
    />
  </template>,
});

FileUploaderDropContainerStory.test(
  'reports added files',
  async ({ canvas, userEvent, args }) => {
    const file = new File(['hello'], 'photo.png', { type: 'image/png' });

    await userEvent.upload(
      canvas.getByLabelText('Drag and drop files here or click to upload'),
      file,
    );
    await expect(args.onAddFiles).toHaveBeenCalledWith(expect.anything(), {
      addedFiles: [file],
    });
  },
);

export const DragAndDropUploadContainerExampleApplication = meta.story({
  args: { ...dropContainerArgs },
  parameters: {
    controls: { include: dropContainerControls },
    docs: {
      description: {
        story:
          '`FileUploaderDropContainer` renders the drop target (with a hidden file picker fallback) and calls `@onAddFiles` with whatever files were added, without rendering the selected-file list itself — that’s left to the caller so each file’s status can progress independently, most commonly by rendering a `FileUploaderItem` per file. This example simulates a real upload: each file starts `uploading`, becomes `complete`, and then `edit` (so it can be removed) once its simulated upload finishes. `SimulatedUpload` stands in for your upload code.',
      },
    },
  },
  render: (args: StoryArgs) => {
    const { state, update, addFiles, captureDropArea, deleteFile } =
      uploadState(args);

    return <template>
      <div class="file-uploader-story__container">
        <SimulatedUpload @onProgress={{update}} as |upload|>
          <FormItem>
            <p
              class="cds--file--label
                {{if args.disabled 'cds--file--label--disabled'}}"
            >Upload files</p>
            <p
              class="cds--label-description
                {{if args.disabled 'cds--label-description--disabled'}}"
            >Max file size is 1 MB. Supported file types are .jpg and .png.</p>
            <FileUploaderDropContainer
              @accept={{args.accept}}
              @disabled={{args.disabled}}
              @labelText={{args.labelText}}
              @maxFileSize={{args.maxFileSize}}
              @multiple={{args.multiple}}
              @name={{args.name}}
              @onAddFiles={{fn addFiles upload}}
              {{captureElement captureDropArea}}
              {{on "click" args.onClick}}
            />
            <div class="cds--file-container cds--file-container--drop">
              {{#each state.files key="uuid" as |file|}}
                <FileUploaderItem
                  @disabled={{args.disabled}}
                  @uuid={{file.uuid}}
                  @name={{file.name}}
                  @size={{args.size}}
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
    </template>;
  },
});

DragAndDropUploadContainerExampleApplication.test(
  'uploads each added file and lets it be removed',
  async ({ canvas, userEvent, args }) => {
    const input = canvas.getByLabelText(
      'Drag and drop files here or click to upload',
    );

    await userEvent.upload(input, [
      new File(['a'], 'first.png', { type: 'image/png' }),
      new File(['b'], 'second.jpg', { type: 'image/jpeg' }),
    ]);
    await expect(args.onAddFiles).toHaveBeenCalledOnce();
    await expect(canvas.getByText('first.png')).toBeVisible();
    await expect(canvas.getByText('second.jpg')).toBeVisible();

    const remove = await waitFor(
      () => canvas.getByRole('button', { name: 'Delete file - first.png' }),
      { timeout: 4000 },
    );

    await userEvent.click(remove);
    await expect(args.onDelete).toHaveBeenCalledOnce();
    await expect(
      canvas.getByRole('button', {
        name: 'Drag and drop files here or click to upload',
      }),
    ).toHaveFocus();
    await expect(canvas.queryByText('first.png')).toBeNull();
    await expect(canvas.getByText('second.jpg')).toBeVisible();
  },
);

export const DragAndDropUploadSingleContainerExampleApplication =
  DragAndDropUploadContainerExampleApplication.extend({
    parameters: {
      docs: {
        description: {
          story:
            'The same example with `@multiple` off: a file added replaces the one before. `SimulatedUpload` stands in for your upload code.',
        },
      },
    },
    args: {
      labelText: 'Drag and drop a file here or click to upload',
      multiple: false,
    },
  });

DragAndDropUploadSingleContainerExampleApplication.test(
  'replaces the previous file',
  async ({ canvas, userEvent }) => {
    const input = canvas.getByLabelText(
      'Drag and drop a file here or click to upload',
    );

    await userEvent.upload(
      input,
      new File(['a'], 'first.png', { type: 'image/png' }),
    );
    await expect(canvas.getByText('first.png')).toBeVisible();
    await userEvent.upload(
      input,
      new File(['b'], 'second.png', { type: 'image/png' }),
    );
    await expect(canvas.getByText('second.png')).toBeVisible();
    await expect(canvas.queryByText('first.png')).toBeNull();
  },
);

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`FileUploaderSkeleton` stands in for the component while its content loads.',
      },
    },
  },
  render: () => <template>
    <div class="file-uploader-story__skeleton">
      <FileUploaderSkeleton />
    </div>
  </template>,
});
