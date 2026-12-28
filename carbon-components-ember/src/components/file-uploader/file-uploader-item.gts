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
import { followTextDirection } from '../-private/text-direction.ts';
import Tooltip from '../tooltip.gts';
import { isTruncated } from '../../utils/truncation.ts';
import FileUploaderStatusIcon from './-status-icon.gts';

import type { TooltipSignature } from '../tooltip.gts';

export interface FileUploaderItemSignature {
  Element: HTMLSpanElement;
  Args: {
    /**
     * How the tooltip shown for a truncated file name aligns with it.
     * @default 'bottom'
     */
    align?: TooltipSignature['Args']['align'];
    /** **Experimental:** moves the tooltip shown for a truncated file name to keep it in view. */
    autoAlign?: TooltipSignature['Args']['autoAlign'];
    /** Specify whether the file uploader item is disabled */
    disabled?: boolean;
    /** Error message body for an invalid file upload */
    errorBody?: string;
    /** Error message subject for an invalid file upload */
    errorSubject?: string;
    /** Description of the status icon (read by assistive technology) */
    iconDescription?: string;
    /** Specify if the currently uploaded file is invalid */
    invalid?: boolean;
    /** Name of the uploaded file */
    name?: string;
    /** Called after the item is removed, with the item's `uuid` */
    onDelete?: (event: Event, data: { uuid: string }) => void;
    /** Specify the size of the item, from a list of available sizes */
    size?: 'xs' | 'sm' | 'md' | 'lg';
    /**
     * Status of the file upload
     * @default 'uploading'
     */
    status?: 'uploading' | 'edit' | 'complete';
    /** Unique identifier for the file, generated when omitted */
    uuid?: string;
  };
}

// Measures whether the filename is actually being clipped by CSS
// text-overflow, so the tooltip only wraps it when truncation is real.
// Re-measures whenever `name` changes, mirroring React's
// `useIsomorphicEffect(..., [prefix, name])`.
const measureEllipsis = modifier<{
  Element: HTMLElement;
  Args: { Named: { onMeasure: (active: boolean) => void; name?: string } };
}>((element, _positional, { onMeasure, name }) => {
  void name;
  onMeasure(isTruncated(element));
});

/**
 * A single row in a selected-file list: filename (truncated with a tooltip
 * when it overflows), a status icon (uploading spinner / complete
 * checkmark / edit-mode delete button), and an optional invalid-file error
 * message. Composes with `FileUploaderDropContainer` to build a real
 * drag-and-drop upload flow - see the docs for the full pattern.
 */
export default class FileUploaderItem extends Component<FileUploaderItemSignature> {
  @tracked isEllipsisApplied = false;

  guid = guidFor(this);

  get uuid() {
    return this.args.uuid ?? this.guid;
  }

  get status() {
    return this.args.status ?? 'uploading';
  }

  get filteredName() {
    return this.args.name?.replace(/\s+/g, '');
  }

  get errorId() {
    return `${this.filteredName}-id-error`;
  }

  get classes() {
    const classes = ['cds--file__selected-file'];

    if (this.args.size) {
      classes.push(`cds--layout--size-${this.args.size}`);
    }

    if (this.args.invalid) {
      classes.push('cds--file__selected-file--invalid');
    }

    if (this.args.size === 'md') {
      classes.push('cds--file__selected-file--md');
    }

    if (this.args.size === 'sm') {
      classes.push('cds--file__selected-file--sm');
    }

    if (this.args.disabled) {
      classes.push('cds--file__selected-file--disabled');
    }

    return classes.join(' ');
  }

  setEllipsisApplied = (active: boolean) => {
    this.isEllipsisApplied = active;
  };

  handleDelete = (event: Event) => {
    this.args.onDelete?.(event, { uuid: this.uuid });
  };

  <template>
    <span class={{this.classes}} ...attributes>
      {{#if this.isEllipsisApplied}}
        <div
          class={{if
            @invalid
            "cds--file-filename-container-wrap-invalid"
            "cds--file-filename-container-wrap"
          }}
        >
          <Tooltip
            @label={{@name}}
            @align={{or @align "bottom"}}
            @autoAlign={{@autoAlign}}
            class="cds--file-filename-tooltip"
            as |trigger|
          >
            <button type="button" class="cds--file-filename-button" {{trigger}}>
              <p
                dir="auto"
                {{followTextDirection}}
                title={{@name}}
                class="cds--file-filename-button"
                id={{this.filteredName}}
                {{measureEllipsis onMeasure=this.setEllipsisApplied name=@name}}
              >{{@name}}</p>
            </button>
          </Tooltip>
        </div>
      {{else}}
        <p
          dir="auto"
          {{followTextDirection}}
          title={{@name}}
          class="cds--file-filename"
          id={{this.filteredName}}
          {{measureEllipsis onMeasure=this.setEllipsisApplied name=@name}}
        >{{@name}}</p>
      {{/if}}

      <div class="cds--file-container-item">
        <span class="cds--file__state-container">
          <FileUploaderStatusIcon
            @status={{this.status}}
            @name={{@name}}
            @invalid={{@invalid}}
            @disabled={{@disabled}}
            @iconDescription={{@iconDescription}}
            @onActivate={{this.handleDelete}}
            @ariaDescribedby={{if (and @invalid @errorSubject) this.errorId}}
          />
        </span>
      </div>

      {{#if (and @invalid @errorSubject)}}
        <div class="cds--form-requirement" role="alert" id={{this.errorId}}>
          <div
            dir="auto"
            {{followTextDirection}}
            class="cds--form-requirement__title"
          >{{@errorSubject}}</div>
          {{#if @errorBody}}
            <p
              dir="auto"
              {{followTextDirection}}
              class="cds--form-requirement__supplement"
            >{{@errorBody}}</p>
          {{/if}}
        </div>
      {{/if}}
    </span>
  </template>
}
