/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Loading from '../loading.gts';
import Close from '../icons/close.ts';
import CheckmarkFilled from '../icons/checkmark-filled.ts';
import WarningFilled from '../icons/warning-filled.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { LoadingSignature } from '../loading.gts';
import type { IconComponent } from '../icon.gts';

export interface FileUploaderStatusIconSignature {
  Element: LoadingSignature['Element'] | HTMLButtonElement | HTMLSpanElement;
  Args: {
    status?: 'uploading' | 'edit' | 'complete';
    name?: string;
    /** Shows a warning icon before the remove button. */
    invalid?: boolean;
    /** Replaces the warning icon an invalid item draws before its remove button. */
    invalidIcon?: IconComponent;
    disabled?: boolean;
    iconDescription?: string;
    ariaDescribedby?: string;
    onActivate?: (event: Event) => void;
  };
}

/**
 * Renders the status indicator at the end of a selected-file row (mirrors
 * React's private `Filename` component, which this addon does not expose
 * publicly - it has no story/usage of its own in Carbon React's docs, only
 * as an implementation detail of `FileUploader`/`FileUploaderItem`).
 */
export default class FileUploaderStatusIcon extends Component<FileUploaderStatusIconSignature> {
  defaultText = textDefaults(this, 'file-uploader-status-icon', {
    'icon-description': 'Uploading file',
  });

  get status() {
    return this.args.status ?? 'uploading';
  }

  get iconDescription() {
    return this.args.iconDescription ?? this.defaultText('icon-description');
  }

  /** Names the button after the file when the file's name is given; an exact description otherwise. */
  get buttonLabel() {
    return this.args.name
      ? `${this.iconDescription} - ${this.args.name}`
      : this.iconDescription;
  }

  handleClick = (event: Event) => {
    this.args.onActivate?.(event);
  };

  <template>
    {{#if (eq this.status "uploading")~}}
      <Loading
        @description={{this.iconDescription}}
        @small={{true}}
        @withOverlay={{false}}
        class="cds--file-loading"
        ...attributes
      />
    {{~else if (eq this.status "edit")}}
      {{#if @invalid~}}
        {{#if @invalidIcon~}}
          <@invalidIcon @svgClass="cds--file-invalid" />
        {{~else~}}
          <WarningFilled @svgClass="cds--file-invalid" />
        {{~/if~}}
      {{~/if~}}
      <button
        type="button"
        disabled={{@disabled}}
        aria-label={{this.buttonLabel}}
        aria-describedby={{@ariaDescribedby}}
        class="cds--file-close"
        {{on "click" this.handleClick}}
        ...attributes
      >
        <Close @size="16" />
      </button>
    {{else if (eq this.status "complete")~}}
      <span tabindex="-1" ...attributes>
        <CheckmarkFilled @size="16" @svgClass="cds--file-complete" />
        <span class="cds--visually-hidden">{{this.iconDescription}}</span>
      </span>
    {{~/if}}
  </template>
}
