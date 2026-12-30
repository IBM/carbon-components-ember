/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import FileUploaderStatusIcon from '../file-uploader/-status-icon.gts';
import ErrorFilled from '../icons/error-filled.ts';
import PlayFilledAlt from '../icons/play-filled-alt.ts';
import { pickFileTypeIcon } from './-file-uploads/file-type-icon.ts';
import { FileStatusValue } from './-file-uploads/types.ts';
import { textDefaults } from '../../utils/translator.ts';
import './file-uploads.scss';

import type { TOC } from '@ember/component/template-only';
import type Owner from '@ember/owner';
import type {
  FileAttachment,
  FileRemoveEventDetail,
  FileUpload,
} from './-file-uploads/types.ts';

export interface FileUploadItemSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The file to show: a `FileUpload` being uploaded, or a `FileAttachment` of
     * a sent message.
     */
    upload: FileUpload | FileAttachment | null;
    /**
     * Renders the chip without status or a remove button, for a file on an already-sent message.
     * @default false
     */
    readOnly?: boolean;
    /**
     * Names the remove button when no `@removeFileNamedLabel` is given.
     * @default 'Remove file'
     */
    removeFileLabel?: string;
    /** The remove button's exact accessible name, which states the file's name. */
    removeFileNamedLabel?: string;
    /**
     * Names the progress while the file uploads.
     * @default 'Uploading file'
     */
    uploadingFileLabel?: string;
    /** States the failure in the chip's accessible name, ahead of the upload's own error message. */
    errorDescription?: string;
    /**
     * Text shown when the file's name is not known.
     * @default 'Attachment'
     */
    fallbackLabel?: string;
    /** Called with `{ fileId }` when the remove button is clicked. */
    onRemove?: (detail: FileRemoveEventDetail) => void;
  };
}

function isUpload(value: FileUpload | FileAttachment): value is FileUpload {
  return typeof (value as FileUpload).status === 'string';
}

interface PreviewImageSignature {
  Element: HTMLImageElement;
  Args: { src: string | null; onError: () => void };
}

const PreviewImage: TOC<PreviewImageSignature> = <template>
  <img
    class="cds-aichat-file-upload-item__preview"
    src={{@src}}
    width="36"
    height="36"
    alt=""
    aria-hidden="true"
    ...attributes
    {{on "error" @onError}}
  />
</template>;

/**
 * A single file chip with an optional media preview or file-type icon.
 *
 * Serves both places a file appears: in the input area (driven by
 * `@upload` as a `FileUpload`, showing live status and a remove button)
 * and on a sent message (`@readOnly`, driven by either a `FileUpload` or a
 * `FileAttachment` - the latter for a message restored from conversation
 * history, where there is no live `File`).
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-file-upload-item`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/file-uploads).
 * Upstream wraps `@carbon/web-components`' `cds-file-uploader-item` and
 * patches its shadow-root-internal styles and error icon. This port renders
 * that item's markup itself, with this addon's (private)
 * `FileUploaderStatusIcon`, so those patches don't apply.
 */
export default class FileUploadItem extends Component<FileUploadItemSignature> {
  defaultText = textDefaults(this, 'ai-chat.file-upload-item', {
    'fallback-label': 'Attachment',
    'open-image': 'Open image',
    'play-video': 'Play video',
    'remove-file-label': 'Remove file',
    'uploaded-file': 'File uploaded',
    'uploading-file-label': 'Uploading file',
  });

  @tracked failedPreviewURL: string | null = null;
  /**
   * Deliberately not `@tracked`: it's never bound directly in the template,
   * only read (via `previewURL`, whose own reactivity traces back to
   * `@upload`) and written inside `getOrCreateObjectURL`. Tracking it would
   * make that method's read-then-write of the same field within one
   * computation trip Ember's backtracking-rerender assertion on first
   * render - the same class of bug `FileUploads.activeRegion` already
   * works around elsewhere in this component family.
   */
  private objectURL: string | null = null;
  private objectURLFile: File | null = null;

  constructor(owner: Owner, args: FileUploadItemSignature['Args']) {
    super(owner, args);
    registerDestructor(this, () => {
      if (this.objectURL) {
        URL.revokeObjectURL(this.objectURL);
      }
    });
  }

  get resolved(): {
    name?: string;
    mimeType?: string;
    file?: File;
    url?: string;
  } | null {
    const value = this.args.upload;

    if (!value) {
      return null;
    }

    const attachment = value as FileAttachment;
    const file =
      (value as FileUpload).file instanceof File
        ? (value as FileUpload).file
        : undefined;

    if (file) {
      return {
        name: attachment.name ?? file.name,
        mimeType: attachment.mimeType ?? file.type,
        file,
      };
    }

    return {
      name: attachment.name,
      mimeType: attachment.mimeType,
      url: attachment.url,
    };
  }

  get uploadStatus() {
    const value = this.args.upload;

    return value && isUpload(value) ? value.status : undefined;
  }

  /** The status icon's state. `complete` (the settled, no-longer-transient state) intentionally renders no icon at all. */
  get iconStatus(): 'uploading' | 'edit' | 'complete' | undefined {
    if (this.args.readOnly) {
      return undefined;
    }

    switch (this.uploadStatus) {
      case FileStatusValue.UPLOADING:
        return 'uploading';
      case FileStatusValue.EDIT:
        return 'edit';
      case FileStatusValue.SUCCESS:
        return 'complete';
      default:
        return undefined;
    }
  }

  // Upstream names an uploaded file's checkmark after the remove button.
  get statusLabel() {
    const { uploadingFileLabel, removeFileNamedLabel, removeFileLabel } =
      this.args;

    switch (this.iconStatus) {
      case 'uploading':
        return uploadingFileLabel || this.defaultText('uploading-file-label');
      case 'complete':
        return this.defaultText('uploaded-file');
      default:
        return (
          removeFileNamedLabel ||
          removeFileLabel ||
          this.defaultText('remove-file-label')
        );
    }
  }

  get uploadError() {
    const value = this.args.upload;

    if (!value || !isUpload(value)) {
      return { isError: false, message: '' };
    }

    return {
      isError: Boolean(value.isError),
      message: value.errorMessage ?? '',
    };
  }

  get invalid() {
    return !this.args.readOnly && this.uploadError.isError;
  }

  /** `cds-file-uploader-item` hides its error block unless it's invalid or has error text. */
  get showError() {
    return this.invalid || Boolean(this.uploadError.message);
  }

  /** The chip's name, which also states a failure: a screen reader reads it when the chip takes focus. */
  get chipLabel() {
    if (this.args.readOnly) {
      return undefined;
    }

    // Upstream names an unnamed file's chip nothing, failure included.
    const name = this.displayName;
    const failure = this.args.errorDescription || this.uploadError.message;

    return this.invalid && failure ? `${name}. ${failure}` : name;
  }

  get displayName() {
    return (
      this.resolved?.name ||
      this.args.fallbackLabel ||
      this.defaultText('fallback-label')
    );
  }

  get hasImagePreview() {
    const resolved = this.resolved;

    if (!resolved) {
      return false;
    }

    const type = resolved.mimeType ?? '';

    if (resolved.file) {
      return type.startsWith('image/');
    }

    return this.canPreviewURL(resolved.url) && type.startsWith('image/');
  }

  // A blob URL opens in the app's origin, served as the blob's own type, where
  // an SVG would run its scripts. A file's is its type; another blob's we can't
  // know. Upstream links any image.
  get previewHref() {
    const resolved = this.resolved;

    if (resolved?.file && !/^image\/(?!svg)/.test(resolved.file.type)) {
      return null;
    }

    const url = resolved?.url;

    if (url && URL.parse(url, document.baseURI)?.protocol === 'blob:') {
      return null;
    }

    return this.previewURL;
  }

  get hasVideoPreview() {
    const resolved = this.resolved;

    return Boolean(
      resolved?.file && (resolved.mimeType ?? '').startsWith('video/'),
    );
  }

  get previewURL(): string | null {
    const resolved = this.resolved;

    if (!resolved) {
      return null;
    }

    if (resolved.file) {
      return this.getOrCreateObjectURL(resolved.file);
    }

    return this.canPreviewURL(resolved.url) ? resolved.url : null;
  }

  get fileTypeIcon() {
    return pickFileTypeIcon(this.resolved?.name, this.resolved?.mimeType);
  }

  canPreviewURL(url: string | undefined): url is string {
    return Boolean(url) && url !== this.failedPreviewURL;
  }

  getOrCreateObjectURL(file: File): string | null {
    if (this.objectURLFile !== file) {
      if (this.objectURL) {
        URL.revokeObjectURL(this.objectURL);
      }

      this.objectURLFile = file;
      this.objectURL = URL.createObjectURL(file);
    }

    return this.objectURL;
  }

  handleImageError = () => {
    this.failedPreviewURL = this.resolved?.url ?? null;
  };

  openVideo = () => {
    if (this.previewURL) {
      window.open(this.previewURL, '_blank', 'noopener');
    }
  };

  handleRemove = () => {
    const upload = this.args.upload;

    if (!upload) {
      return;
    }

    this.args.onRemove?.({ fileId: upload.id });
  };

  <template>
    <div
      class="cds-aichat-file-upload-item
        {{if @readOnly 'cds-aichat-file-upload-item--read-only'}}"
      role={{unless @readOnly "group"}}
      aria-label={{this.chipLabel}}
      aria-invalid={{if this.invalid "true"}}
      tabindex={{unless @readOnly "0"}}
      ...attributes
    >
      <p class="cds--file-filename">
        {{#if this.hasImagePreview}}
          {{#if this.previewHref}}
            <a
              class="cds-aichat-file-upload-item__preview-wrapper"
              href={{this.previewHref}}
              target="_blank"
              rel="noopener noreferrer"
              aria-label={{this.defaultText "open-image"}}
            >
              <PreviewImage
                @src={{this.previewURL}}
                @onError={{this.handleImageError}}
              />
            </a>
          {{else}}
            <span class="cds-aichat-file-upload-item__preview-wrapper">
              <PreviewImage
                @src={{this.previewURL}}
                @onError={{this.handleImageError}}
              />
            </span>
          {{/if}}
        {{else if this.hasVideoPreview}}
          <button
            type="button"
            class="cds-aichat-file-upload-item__preview-wrapper"
            aria-label={{this.defaultText "play-video"}}
            {{on "click" this.openVideo}}
          >
            <video
              class="cds-aichat-file-upload-item__preview"
              src={{this.previewURL}}
              width="36"
              height="36"
              preload="metadata"
              muted
              playsinline
              aria-hidden="true"
            ></video>
            <span
              class="cds-aichat-file-upload-item__play-badge"
              aria-hidden="true"
            >
              <PlayFilledAlt @size="16" />
            </span>
          </button>
        {{else if this.fileTypeIcon}}
          <span class="cds-aichat-file-upload-item__icon" aria-hidden="true">
            <this.fileTypeIcon @size={{20}} />
          </span>
        {{/if}}
        {{this.displayName}}
      </p>
      <span class="cds--file__state-container">
        {{#if this.iconStatus}}
          <FileUploaderStatusIcon
            @status={{this.iconStatus}}
            @name={{unless @removeFileNamedLabel this.resolved.name}}
            @invalid={{this.invalid}}
            @invalidIcon={{ErrorFilled}}
            @iconDescription={{this.statusLabel}}
            @onActivate={{this.handleRemove}}
          />
        {{/if}}
      </span>
      <div class="cds--form-requirement" hidden={{not this.showError}}>
        <div
          class="cds--form-requirement__title"
        >{{this.uploadError.message}}</div>
        <p class="cds--form-requirement__supplement" hidden></p>
      </div>
    </div>
  </template>
}
