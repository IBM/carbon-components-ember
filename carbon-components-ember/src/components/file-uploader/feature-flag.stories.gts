import { expect, fn as spy } from 'storybook/test';

import { withFeatureFlags } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import Button from '../button.gts';
import FileUploader from '../file-uploader.gts';

import type {
  FileUploaderFileItem,
  FileUploaderSignature,
} from '../file-uploader.gts';

// Mirrors Carbon React's `Components/FileUploader/Feature Flag` page.
//
// Parity gaps:
// - `ControlledFileState` disables the files from a button, where React's
//   story does it when the `disabled` control changes: the yielded
//   `setCurrentFiles` is only in reach of what FileUploader's block renders.

type StoryArgs = FileUploaderSignature['Args'];

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/FileUploader/Feature Flag',
  component: FileUploader,
  decorators: [withFeatureFlags],
  parameters: {
    docs: {
      description: {
        component:
          "With the `enable-enhanced-file-uploader` flag, `@onChange` reports every change to the files: adding, removing and clearing them, as its data's `action` says. Without it, as in Carbon React, it reports only added files. The yielded `getCurrentFiles` and `setCurrentFiles` read and replace the files, here to disable them; unlike React's ref, they're there without the flag too. This page turns every flag on, as Carbon React's does.",
      },
    },
    controls: {
      include: [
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
      ],
    },
  },
  args: {
    accept: ['.jpg', '.png'],
    buttonKind: 'primary',
    buttonLabel: 'Add file(s)',
    disabled: false,
    filenameStatus: 'edit',
    iconDescription: 'Remove uploaded file',
    labelDescription:
      'Open the Actions panel to see the callback data when adding or removing files',
    labelTitle: 'Enhanced FileUploader Demo',
    maxFileSize: 1024 * 1024,
    multiple: true,
    name: '',
    size: 'md',
  },
  argTypes: {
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
    size: { control: 'select', options: ['xs', 'sm', 'md', 'lg'] },
  },
});

export const EnhancedCallbacks = meta.story({
  args: {
    onAddFiles: spy(),
    onChange: spy(),
    onClick: spy(),
    onDelete: spy(),
  },
  render: (args) => <template>
    <FileUploader
      @accept={{args.accept}}
      @buttonKind={{args.buttonKind}}
      @buttonLabel={{args.buttonLabel}}
      @disabled={{args.disabled}}
      @filenameStatus={{args.filenameStatus}}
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
  </template>,
});

EnhancedCallbacks.test(
  'reports removed files to @onChange too',
  async ({ canvas, userEvent, args }) => {
    await userEvent.upload(canvas.getByLabelText('Add file(s)'), [
      new File(['a'], 'one.png', { type: 'image/png' }),
      new File(['b'], 'two.jpg', { type: 'image/jpeg' }),
    ]);
    await userEvent.click(
      canvas.getByRole('button', { name: 'Remove uploaded file - one.png' }),
    );

    await expect(args.onDelete).toHaveBeenCalledWith(
      expect.anything(),
      expect.objectContaining({ deletedFileName: 'one.png' }),
    );
    await expect(args.onChange).toHaveBeenLastCalledWith(
      expect.anything(),
      expect.objectContaining({
        action: 'remove',
        deletedFileName: 'one.png',
      }),
    );
  },
);

export const ControlledFileState = meta.story({
  args: {
    labelDescription:
      'Add files, then disable or enable them with the button below.',
    onAddFiles: spy(),
    onChange: spy(),
    onClick: spy(),
    onDelete: spy(),
  },
  render: (args) => {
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

    return <template>
      <FileUploader
        @accept={{args.accept}}
        @buttonKind={{args.buttonKind}}
        @buttonLabel={{args.buttonLabel}}
        @disabled={{args.disabled}}
        @filenameStatus={{args.filenameStatus}}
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
    </template>;
  },
});

ControlledFileState.test(
  'disables and enables the files',
  async ({ canvas, userEvent }) => {
    const input = canvas.getByLabelText('Add file(s)');
    const remove = (name: string) =>
      canvas.getByRole('button', { name: `Remove uploaded file - ${name}` });

    await userEvent.upload(
      input,
      new File(['a'], 'one.png', { type: 'image/png' }),
    );
    await userEvent.click(
      canvas.getByRole('button', { name: 'Disable files' }),
    );
    await expect(remove('one.png')).toBeDisabled();

    // A file added afterwards comes in enabled.
    await userEvent.upload(
      input,
      new File(['b'], 'two.png', { type: 'image/png' }),
    );
    await expect(remove('two.png')).toBeEnabled();
    await userEvent.click(
      canvas.getByRole('button', { name: 'Disable files' }),
    );
    await expect(remove('two.png')).toBeDisabled();

    await userEvent.click(canvas.getByRole('button', { name: 'Enable files' }));
    await expect(remove('one.png')).toBeEnabled();
    await expect(remove('two.png')).toBeEnabled();
  },
);
