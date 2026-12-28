/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { task, timeout } from 'ember-concurrency';
import FileUploadItem from './file-upload-item.gts';
import { FileStatusValue } from './-file-uploads/types.ts';
import { textDefaults } from '../../utils/translator.ts';
import './file-uploads.scss';
import { observeResize } from '../../utils/resize-observer.ts';

import type {
  FileRemoveEventDetail,
  FileUpload,
} from './-file-uploads/types.ts';

export { FileStatusValue };
export type {
  FileAttachment,
  FileRemoveEventDetail,
  FileUpload,
} from './-file-uploads/types.ts';

export interface FileUploadsSignature {
  Element: HTMLDivElement;
  Args: {
    /** The files to list, in order. */
    uploads?: FileUpload[];
    /**
     * Names each remove button, unless `@getRemoveFileLabel` names it.
     * @default 'Remove file'
     */
    removeFileLabel?: string;
    /**
     * Names a file's progress while it uploads.
     * @default 'Uploading file'
     */
    uploadingFileLabel?: string;
    /**
     * Announced when a file is removed.
     * @default 'File removed.'
     */
    fileRemovedLabel?: string;
    /**
     * Announced when a file finishes uploading successfully.
     * @default 'The file was uploaded successfully.'
     */
    uploadSuccessLabel?: string;
    /**
     * Announced when a file fails to upload, ahead of the host's own reasons.
     * @default 'There was an error uploading the file.'
     */
    uploadFailureLabel?: string;
    /** Names one file's remove button, so each has its own name. A file with no name falls back to `@removeFileLabel`. */
    getRemoveFileLabel?: (args: { name?: string }) => string;
    /** The announcement made when uploads fail. Receives one reason per failed file. Also states a failed chip's failure in its name. */
    getFileUploadFailureText?: (args: { messages: string[] }) => string;
    /** Announcement made when one or more files are added in the same frame. Receives the batch count. */
    getFilesAddedText?: (args: { count: number }) => string;
    /** Announcement made when one or more files begin uploading in the same frame. Receives the batch count. */
    getFilesUploadingText?: (args: { count: number }) => string;
    /** Called with `{ fileId }` when a file's remove button is clicked, after the removal is announced. */
    onRemove?: (detail: FileRemoveEventDetail) => void;
  };
}

interface UploadSnapshot {
  status: FileStatusValue;
  isError: boolean;
  errorMessage?: string;
}

/**
 * Displays a list of staged file uploads with status indicators, and
 * announces upload-state changes (added / uploading / success / failure /
 * removed) to screen readers via a pair of alternating `aria-live` regions
 * (alternating - rather than writing the same region twice - is what makes
 * two back-to-back identical announcements both actually fire; a
 * single region only announces on a text *change*).
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-file-uploads`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/file-uploads).
 * `FileUploadItem` is unrelated to this addon's `FileUploaderItem` (part
 * of Carbon React's `FileUploader`), despite the similar name.
 */
export default class FileUploads extends Component<FileUploadsSignature> {
  defaultText = textDefaults(this, 'ai-chat.file-uploads', {
    'file-removed-label': 'File removed.',
    'upload-failure-label': 'There was an error uploading the file.',
    'upload-success-label': 'The file was uploaded successfully.',
  });

  removeFileText = textDefaults<'get-remove-file-label', { name: string }>(
    this,
    'ai-chat.file-uploads',
    (_, { name }) => `Remove ${name}`,
  );

  countText = textDefaults<
    'get-files-added-text' | 'get-files-uploading-text',
    { count: number }
  >(this, 'ai-chat.file-uploads', (id, { count }) => {
    if (id === 'get-files-added-text') {
      return count === 1 ? 'File added.' : `${count} files added.`;
    }

    return count === 1 ? 'Uploading file.' : `Uploading ${count} files.`;
  });

  @tracked hasOverflow = false;
  @tracked politeA = '';
  @tracked politeB = '';
  @tracked assertiveA = '';
  @tracked assertiveB = '';

  // Plain (untracked) bookkeeping, deliberately not @tracked: several
  // transitions can be announced synchronously within one
  // `announceTransitions()` call (e.g. two files erroring in the same
  // frame), each calling `announce()` in turn. Reading a @tracked value
  // that a *previous* call in the same computation already wrote trips
  // Ember's backtracking-rerender assertion - this value is never read by
  // the template, so there's no reactivity to lose by keeping it plain.
  private activeRegion: Record<'polite' | 'assertive', 0 | 1> = {
    polite: 0,
    assertive: 0,
  };
  // Reordering chips moves their DOM nodes, and moving a focused node drops
  // its focus. The sort notes the focused chip part before the DOM moves.
  private root: HTMLElement | null = null;
  private focusedBeforeMove: HTMLElement | null = null;
  private focusRecordedFor: FileUpload[] | null = null;
  private pending: Record<'polite' | 'assertive', string[]> = {
    polite: [],
    assertive: [],
  };
  private scheduled = { polite: false, assertive: false };

  private snapshots = new Map<string, UploadSnapshot>();
  private hasSeededSnapshots = false;

  get uploads() {
    return this.args.uploads ?? [];
  }

  /** Errored uploads first, then the rest, each alphabetical by name. */
  get sortedUploads() {
    // Noted once per @uploads array, as upstream's changedProperties.has('uploads'):
    // a render for something else (a file's name) must not leave a stale record.
    if (this.focusRecordedFor !== this.uploads) {
      const active = (
        this.root?.getRootNode() as Document | ShadowRoot | undefined
      )?.activeElement;

      // Plain fields no template reads, set before this render moves the DOM.
      // eslint-disable-next-line ember/no-side-effects
      this.focusRecordedFor = this.uploads;
      // eslint-disable-next-line ember/no-side-effects
      this.focusedBeforeMove =
        active instanceof HTMLElement && this.root?.contains(active)
          ? active
          : null;
    }

    const byName = (a: FileUpload, b: FileUpload) =>
      (a.file?.name ?? '').localeCompare(b.file?.name ?? '', undefined, {
        sensitivity: 'base',
      });
    const errored = this.uploads.filter((upload) => upload.isError);
    const healthy = this.uploads.filter((upload) => !upload.isError);

    return [...errored.sort(byName), ...healthy.sort(byName)];
  }

  // As upstream's announcer: messages in one window are joined, and written
  // 250 ms later, since a live region written as it is inserted, or with a
  // focus change, can be dropped (an NVDA bug).
  announce(text: string, priority: 'polite' | 'assertive' = 'polite') {
    if (!text) {
      return;
    }

    this.pending[priority].push(text);

    if (this.scheduled[priority]) {
      return;
    }

    this.scheduled[priority] = true;
    void this.flush.perform(priority);
  }

  flush = task(async (priority: 'polite' | 'assertive') => {
    await timeout(250);
    this.scheduled[priority] = false;
    const text = this.pending[priority].join(' ');

    this.pending[priority] = [];
    const first = this.activeRegion[priority] === 0;

    if (priority === 'polite') {
      this.politeA = first ? text : '';
      this.politeB = first ? '' : text;
    } else {
      this.assertiveA = first ? text : '';
      this.assertiveB = first ? '' : text;
    }

    this.activeRegion[priority] = first ? 1 : 0;
  });

  // As upstream's default, "Remove <name>"; a custom `@removeFileLabel` leads
  // the name instead, so it isn't lost.
  removeLabel = (name: string | undefined) => {
    if (this.args.getRemoveFileLabel) {
      return this.args.getRemoveFileLabel({ name });
    }

    if (!name) {
      return this.args.removeFileLabel;
    }

    const label = this.args.removeFileLabel;

    return label
      ? `${label} - ${name}`
      : this.removeFileText('get-remove-file-label', { name });
  };

  failureText = (messages: string[]) =>
    this.args.getFileUploadFailureText
      ? this.args.getFileUploadFailureText({ messages })
      : [
          this.args.uploadFailureLabel ??
            this.defaultText('upload-failure-label'),
          ...messages,
        ]
          .filter(Boolean)
          .join(' ');

  errorDescription = (upload: FileUpload) =>
    upload.isError
      ? this.failureText(upload.errorMessage ? [upload.errorMessage] : [])
      : undefined;

  // As upstream's willUpdate: give back the focus the move dropped.
  restoreFocus() {
    const element = this.focusedBeforeMove;

    this.focusedBeforeMove = null;
    const active = (
      this.root?.getRootNode() as Document | ShadowRoot | undefined
    )?.activeElement;

    if (element?.isConnected && (!active || active === document.body)) {
      element.focus();
    }
  }

  snapshotOf(uploads: FileUpload[]): Map<string, UploadSnapshot> {
    return new Map(
      uploads.map((upload) => [
        upload.id,
        {
          status: upload.status,
          isError: Boolean(upload.isError),
          errorMessage: upload.errorMessage,
        },
      ]),
    );
  }

  // Re-observes on new uploads, which check again: they change the scroll
  // width, not the box's size.
  watchOverflow = modifier(
    (element: HTMLElement, [uploads]: [readonly FileUpload[]]) => {
      void uploads;

      return observeResize(element, () => {
        this.hasOverflow = element.scrollWidth > element.clientWidth;
      });
    },
  );

  // Fires on install (seeds `snapshots` from the already-rendered set, so
  // it doesn't produce a burst of "added" announcements on first paint -
  // matching upstream's own `firstUpdated` seeding) and again whenever
  // `@uploads`' identity changes (a consumer is expected to pass a new
  // array reference on each real change, same as every other tracked-array
  // arg in this addon).
  watchUploadsAction = modifier(
    (element: HTMLElement, positional: [FileUpload[]]) => {
      const uploads = positional[0];

      this.root = element;

      if (!this.hasSeededSnapshots) {
        // Failures stay unseeded, so the diff below announces those present at
        // mount: a blocking failure must not be swallowed when the input is
        // hidden and re-shown.
        this.snapshots = this.snapshotOf(
          uploads.filter((upload) => !upload.isError),
        );
        this.hasSeededSnapshots = true;
        this.announceTransitions();

        return;
      }

      this.announceTransitions();
      this.restoreFocus();
    },
  );

  announceTransitions() {
    const previous = this.snapshots;
    let addedCount = 0;
    let uploadingCount = 0;

    for (const upload of this.uploads) {
      const before = previous.get(upload.id);
      const isError = Boolean(upload.isError);

      if (!before) {
        if (upload.status === FileStatusValue.UPLOADING) {
          uploadingCount += 1;
        } else if (!isError) {
          addedCount += 1;
        }
      } else if (
        before.status === FileStatusValue.UPLOADING &&
        upload.status !== FileStatusValue.UPLOADING &&
        !isError
      ) {
        this.announce(
          this.args.uploadSuccessLabel ??
            this.defaultText('upload-success-label'),
        );
      } else if (
        before.status !== FileStatusValue.UPLOADING &&
        upload.status === FileStatusValue.UPLOADING
      ) {
        uploadingCount += 1;
      }
    }

    if (addedCount > 0) {
      const text = this.args.getFilesAddedText
        ? this.args.getFilesAddedText({ count: addedCount })
        : this.countText('get-files-added-text', { count: addedCount });

      this.announce(text);
    }

    if (uploadingCount > 0) {
      const text = this.args.getFilesUploadingText
        ? this.args.getFilesUploadingText({ count: uploadingCount })
        : this.countText('get-files-uploading-text', { count: uploadingCount });

      this.announce(text);
    }

    // Failures are diffed as a set, so uploads that fail one at a time don't
    // repeat the title for each, and a failure with no reason still announces.
    const key = (id: string, message: string | undefined) =>
      `${id}:${message ?? ''}`;
    const failed = this.uploads.filter((upload) => upload.isError);
    // Sorted, unlike upstream's, so reordering the same failures is silent.
    const signature = failed
      .map((upload) => key(upload.id, upload.errorMessage))
      .sort()
      .join('\n');
    const previousSignature = [...previous.entries()]
      .filter(([, snapshot]) => snapshot.isError)
      .map(([id, snapshot]) => key(id, snapshot.errorMessage))
      .sort()
      .join('\n');

    if (failed.length > 0 && signature !== previousSignature) {
      this.announce(
        this.failureText(
          failed.map((upload) => upload.errorMessage ?? '').filter(Boolean),
        ),
        'assertive',
      );
    }

    this.snapshots = this.snapshotOf(this.uploads);
  }

  handleRemove = (detail: FileRemoveEventDetail) => {
    this.announce(
      this.args.fileRemovedLabel ?? this.defaultText('file-removed-label'),
    );
    this.args.onRemove?.(detail);
  };

  // The outer element - and this modifier - stay mounted for the whole
  // component lifetime, even while @uploads is empty, so the live regions
  // survive a file list going empty, and no "added" announcement is
  // missed by only starting to watch once the list first becomes
  // non-empty.
  <template>
    <div ...attributes {{this.watchUploadsAction this.uploads}}>
      <div
        class="cds-aichat-file-uploads__live-region"
        aria-live="polite"
      >{{this.politeA}}</div>
      <div
        class="cds-aichat-file-uploads__live-region"
        aria-live="polite"
      >{{this.politeB}}</div>
      <div
        class="cds-aichat-file-uploads__live-region"
        aria-live="assertive"
      >{{this.assertiveA}}</div>
      <div
        class="cds-aichat-file-uploads__live-region"
        aria-live="assertive"
      >{{this.assertiveB}}</div>

      {{#if this.uploads.length}}
        <div
          class="cds-aichat-file-uploads__gradient-wrapper
            {{if
              this.hasOverflow
              'cds-aichat-file-uploads__gradient-wrapper--overflow'
            }}"
        >
          <div
            class="cds-aichat-file-uploads__container"
            {{this.watchOverflow this.sortedUploads}}
          >
            {{#each this.sortedUploads key="id" as |upload|}}
              <FileUploadItem
                @upload={{upload}}
                @removeFileLabel={{@removeFileLabel}}
                @removeFileNamedLabel={{this.removeLabel upload.file.name}}
                @errorDescription={{this.errorDescription upload}}
                @uploadingFileLabel={{@uploadingFileLabel}}
                @onRemove={{this.handleRemove}}
              />
            {{/each}}
          </div>
        </div>
      {{/if}}
    </div>
  </template>
}
