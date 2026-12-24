/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import { followTextDirection } from './-private/text-direction.ts';
import captureElement from '../modifiers/capture-element.ts';
import FileUploaderButton from './file-uploader/file-uploader-button.gts';
import { layoutSize } from './file-uploader/-layout-size.ts';
import FileUploaderStatusIcon from './file-uploader/-status-icon.gts';
import { ScopedFeatureFlags } from '../utils/feature-flags.ts';

import type { FileUploaderButtonSignature } from './file-uploader/file-uploader-button.gts';
import type { FileUploaderAddedFile } from './file-uploader/file-uploader-drop-container.gts';

export interface FileUploaderFileItem {
  name: string;
  uuid: string;
  file: File;
  /** Disables the file's remove button and dims its name. Set it with the yielded `setCurrentFiles`. */
  disabled?: boolean;
}

interface FileUploaderFiles {
  /** The files after the change. */
  currentFiles: FileUploaderFileItem[];
  /** `currentFiles`' `File`s. */
  files: File[];
}

/** A removed file, as `@onDelete` and `@onChange` get it. */
export interface FileUploaderDeletion extends FileUploaderFiles {
  action: 'remove';
  deletedFile: FileUploaderFileItem;
  deletedFileName: string;
  remainingFiles: FileUploaderFileItem[];
}

/** A change to the files, with what Carbon React's `enable-enhanced-file-uploader` puts on the event's `target`. */
export type FileUploaderChange =
  | (FileUploaderFiles & { action: 'add'; addedFiles: FileUploaderFileItem[] })
  | FileUploaderDeletion
  | (FileUploaderFiles & {
      action: 'clear';
      clearedFiles: FileUploaderFileItem[];
    });

export interface FileUploaderSignature {
  Element: HTMLDivElement;
  Args: {
    /** Specify the types of files that this input should be able to receive */
    accept?: string[];
    /** Specify the type of the underlying `FileUploaderButton` */
    buttonKind?:
      | 'primary'
      | 'secondary'
      | 'danger'
      | 'ghost'
      | 'danger--primary'
      | 'danger--ghost'
      | 'danger--tertiary'
      | 'tertiary';
    /** Provide the label text read by screen readers for the upload button */
    buttonLabel?: string;
    /**
     * Specify whether file input is disabled. As in Carbon React, it leaves
     * the files' remove buttons enabled: disable a file with `setCurrentFiles`.
     */
    disabled?: boolean;
    /** Specify the status applied to every selected file */
    filenameStatus: 'edit' | 'complete' | 'uploading';
    /** Provide a description for the status icon, read by screen readers */
    iconDescription?: string;
    /** Specify the description text of this FileUploader */
    labelDescription?: string;
    /** Specify the title text of this FileUploader */
    labelTitle?: string;
    /** Maximum file size allowed in bytes. Files larger than this are marked invalid */
    maxFileSize?: number;
    /** Specify if the component should accept multiple files to upload */
    multiple?: boolean;
    /** Provide a name for the underlying `<input>` node */
    name?: string;
    /** Called after files are added, before they're marked invalid/filtered */
    onAddFiles?: (
      event: Event,
      data: { addedFiles: FileUploaderAddedFile[] },
    ) => void;
    /**
     * Called when files are added. With Carbon's
     * `enable-enhanced-file-uploader` flag, as in Carbon React, also when a
     * file is removed or the files are cleared.
     */
    onChange?: (event: Event, data: FileUploaderChange) => void;
    /** Called each time a selected file's status icon is activated */
    onClick?: (event: Event) => void;
    /** Called when a selected file is removed (only reachable when `@filenameStatus` is `'edit'`) */
    onDelete?: (event: Event, data: FileUploaderDeletion) => void;
    /** Specify the size of the FileUploaderButton, from a list of available sizes */
    size?: FileUploaderButtonSignature['Args']['size'];
  };
  Blocks: {
    /**
     * Yields what Carbon React's ref offers: `clearFiles` empties the list,
     * e.g. after a successful upload, and `getCurrentFiles` and
     * `setCurrentFiles` read and replace the files, e.g. to disable some.
     * React's ref has those two only with `enable-enhanced-file-uploader`;
     * they're yielded whatever the flag.
     */
    default: [
      clearFiles: () => void,
      getCurrentFiles: () => FileUploaderFileItem[],
      setCurrentFiles: (files: FileUploaderFileItem[]) => void,
    ];
  };
}

/**
 * The simple, button-triggered (no drag-and-drop) file upload pattern: a
 * label, an upload button, and a list of selected files that all share
 * `@filenameStatus`. For a real upload flow where files progress through
 * their own uploading -> complete/edit states independently, compose
 * `FileUploaderDropContainer` and `FileUploaderItem` directly instead (see
 * the docs for the full pattern) - that's what Carbon React's own docs
 * recommend `FileUploader` be replaced with for anything beyond the basic
 * case.
 */
export default class FileUploader extends Component<FileUploaderSignature> {
  @tracked fileItems: FileUploaderFileItem[] = [];

  featureFlags = new ScopedFeatureFlags(this);
  guid = guidFor(this);
  buttonElement?: HTMLButtonElement;

  get helperTextId() {
    return `file-uploader-helper-${this.guid}`;
  }

  /** Whether `@onChange` also reports removed and cleared files. */
  get enhanced() {
    return this.featureFlags.enabled('enable-enhanced-file-uploader');
  }

  selectedFileClasses = (item: FileUploaderFileItem) => {
    const { size } = this.args;
    const classes = ['cds--file__selected-file'];

    if (size) {
      classes.push(`cds--layout--size-${layoutSize(size)}`);
    }

    if (size === 'field' || size === 'md') {
      classes.push('cds--file__selected-file--md');
    }

    if (size === 'small' || size === 'sm') {
      classes.push('cds--file__selected-file--sm');
    }

    if (item.disabled) {
      classes.push('cds--file__selected-file--disabled');
    }

    return classes.join(' ');
  };

  setButtonElement = (element: HTMLElement) => {
    this.buttonElement = element as HTMLButtonElement;
  };

  // Where a removal left focus with nowhere to go, for `focusAfterRemoval`.
  #removedIndex?: number;

  // Once the list has re-rendered: the remove button now in the removed
  // file's place, else the nearest one before it.
  focusAfterRemoval = modifier(
    (container: HTMLElement, [items]: [FileUploaderFileItem[]]) => {
      void items;
      const index = this.#removedIndex;

      if (index === undefined) {
        return;
      }

      this.#removedIndex = undefined;

      const buttons = [
        ...container.querySelectorAll('.cds--file__selected-file'),
      ].map((item) =>
        item.querySelector<HTMLButtonElement>('.cds--file-close:enabled'),
      );

      (
        buttons.slice(index).find(Boolean) ??
        buttons.slice(0, index).reverse().find(Boolean)
      )?.focus();
    },
  );

  /** Resets the selected-file list, e.g. after a successful upload. Yielded to callers as `clearFiles`. */
  clear = () => {
    const clearedFiles = this.fileItems;

    if (!clearedFiles.length) {
      return;
    }

    this.fileItems = [];

    if (this.enhanced) {
      this.args.onChange?.(new Event('change'), {
        action: 'clear',
        clearedFiles,
        currentFiles: [],
        files: [],
      });
    }
  };

  getCurrentFiles = () => [...this.fileItems];

  setCurrentFiles = (files: FileUploaderFileItem[]) => {
    this.fileItems = [...files];
  };

  handleFilesAdded = (event: Event) => {
    const incoming = Array.from((event.target as HTMLInputElement).files ?? []);
    const files: FileUploaderAddedFile[] = this.args.multiple
      ? incoming
      : incoming.slice(0, 1);

    for (const file of files) {
      if (this.args.maxFileSize && file.size > this.args.maxFileSize) {
        file.invalidFileType = true;
      }
    }

    this.args.onAddFiles?.(event, { addedFiles: files });

    const validFiles = files.filter((file) => !file.invalidFileType);

    if (!validFiles.length) {
      return;
    }

    const addedFiles: FileUploaderFileItem[] = validFiles.map((file) => ({
      name: file.name,
      uuid: `${this.guid}-${Date.now()}-${Math.random().toString(36).slice(2)}`,
      file,
    }));

    let currentFiles: FileUploaderFileItem[];

    if (this.args.multiple) {
      const existingNames = new Set(this.fileItems.map((item) => item.name));

      currentFiles = [
        ...this.fileItems,
        ...addedFiles.filter((item) => !existingNames.has(item.name)),
      ];
    } else {
      currentFiles = addedFiles;
    }

    this.fileItems = currentFiles;
    this.args.onChange?.(event, {
      action: 'add',
      addedFiles,
      currentFiles,
      files: currentFiles.map((item) => item.file),
    });
  };

  handleItemActivate = (index: number, event: Event) => {
    if (this.args.filenameStatus !== 'edit') {
      return;
    }

    const deletedFile = this.fileItems[index];

    if (!deletedFile) {
      return;
    }

    const remainingFiles = this.fileItems.filter((_, i) => i !== index);
    const deletion: FileUploaderDeletion = {
      action: 'remove',
      deletedFile,
      deletedFileName: deletedFile.name,
      remainingFiles,
      currentFiles: remainingFiles,
      files: remainingFiles.map((item) => item.file),
    };

    this.fileItems = remainingFiles;
    this.args.onDelete?.(event, deletion);

    if (this.enhanced) {
      this.args.onChange?.(event, deletion);
    }

    this.args.onClick?.(event);

    // Focus goes back to the upload button. A disabled one can't take it, so
    // a remove button does, as they work while the uploader is disabled.
    if (this.buttonElement && !this.buttonElement.disabled) {
      this.buttonElement.focus();
    } else {
      this.#removedIndex = index;
    }
  };

  <template>
    {{~this.featureFlags.marker~}}
    <div class="cds--form-item" ...attributes>
      {{#if @labelTitle}}
        <h3
          dir="auto"
          {{followTextDirection}}
          class="cds--file--label
            {{if @disabled 'cds--label-description--disabled'}}"
        >{{@labelTitle}}</h3>
      {{/if}}
      <p
        dir="auto"
        {{followTextDirection}}
        class="cds--label-description
          {{if @disabled 'cds--label-description--disabled'}}"
        id={{this.helperTextId}}
      >{{@labelDescription}}</p>
      <FileUploaderButton
        @disabled={{@disabled}}
        @labelText={{@buttonLabel}}
        @multiple={{@multiple}}
        @buttonKind={{@buttonKind}}
        @disableLabelChanges={{true}}
        @accept={{@accept}}
        @name={{@name}}
        @size={{@size}}
        @onChange={{this.handleFilesAdded}}
        {{captureElement this.setButtonElement}}
        aria-describedby={{this.helperTextId}}
      />
      <div
        class="cds--file-container"
        {{this.focusAfterRemoval this.fileItems}}
      >
        {{~#each this.fileItems key="uuid" as |item index|}}
          <span class={{this.selectedFileClasses item}}>
            <p
              dir="auto"
              {{followTextDirection}}
              class="cds--file-filename"
              id="{{this.guid}}-file-{{item.uuid}}"
            >{{item.name}}</p>
            <span class="cds--file__state-container">
              <FileUploaderStatusIcon
                @status={{@filenameStatus}}
                @name={{item.name}}
                @disabled={{item.disabled}}
                @iconDescription={{@iconDescription}}
                @onActivate={{fn this.handleItemActivate index}}
              />
            </span>
          </span>
        {{/each~}}
      </div>
      {{~yield this.clear this.getCurrentFiles this.setCurrentFiles~}}
    </div>
  </template>
}
