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
import captureElement from '../../modifiers/capture-element.ts';
import { afterRender } from '../../utils/after-render.ts';
import { textDefaults } from '../../utils/translator.ts';
import { layoutSize } from './-layout-size.ts';

export interface FileUploaderButtonSignature {
  Element: HTMLButtonElement;
  Args: {
    /** Specify the types of files that this input should be able to receive */
    accept?: string[];
    /** Specify the type of underlying button */
    buttonKind?:
      | 'primary'
      | 'secondary'
      | 'danger'
      | 'ghost'
      | 'danger--primary'
      | 'danger--ghost'
      | 'danger--tertiary'
      | 'tertiary';
    /** Specify whether file input is disabled */
    disabled?: boolean;
    /** Specify whether you want to disable any updates to the button's label */
    disableLabelChanges?: boolean;
    /** Provide a unique id for the underlying `<input>` node */
    id?: string;
    /** Provide the label text to be read by screen readers when interacting with this control */
    labelText?: string;
    /** Specify if the component should accept multiple files to upload */
    multiple?: boolean;
    /** Provide a name for the underlying `<input>` node */
    name?: string;
    /** Called each time the `<input>` value changes */
    onChange?: (event: Event) => void;
    /** Called with the underlying `<button>` element once it's inserted, so a caller can drive it imperatively (e.g. restoring focus) */
    onButtonInsert?: (element: HTMLButtonElement) => void;
    /** Specify the size of the FileUploaderButton, from a list of available sizes */
    size?: 'xs' | 'sm' | 'small' | 'md' | 'field' | 'lg';
  };
}

/**
 * A button that opens the native file picker for a hidden
 * `<input type="file">`. Used internally by `FileUploader`, and usable
 * standalone as the minimal button-triggered (non-drag-and-drop) upload
 * pattern.
 */
export default class FileUploaderButton extends Component<FileUploaderButtonSignature> {
  // The chosen files' label, until `@labelText` changes, as in Carbon React.
  @tracked chosen?: { count: number; name: string; labelText?: string };

  guid = guidFor(this);
  inputElement?: HTMLInputElement;
  #seenLabelText?: string;

  defaultText = textDefaults(this, 'file-uploader-button', {
    'label-text': 'Add file',
  });

  filesText = textDefaults<'files', { count: number }>(
    this,
    'file-uploader-button',
    (_, { count }) => `${count} files`,
  );

  get inputId() {
    return this.args.id ?? `file-uploader-button-${this.guid}`;
  }

  get label() {
    const { chosen } = this;

    if (
      !this.args.disableLabelChanges &&
      chosen &&
      chosen.labelText === this.args.labelText
    ) {
      const { count, name } = chosen;

      return count > 1 ? this.filesText('files', { count }) : name;
    }

    return this.args.labelText ?? this.defaultText('label-text');
  }

  get acceptAttr() {
    return this.args.accept?.join(',');
  }

  get classes() {
    const { size } = this.args;
    const classes = [
      'cds--btn',
      'cds--file-uploader-button',
      `cds--btn--${this.args.buttonKind ?? 'primary'}`,
    ];

    if (this.args.disabled) {
      classes.push('cds--btn--disabled');
    }

    if (size === 'xs') {
      classes.push('cds--btn--xs');
    }

    if (size === 'field' || size === 'md') {
      classes.push('cds--btn--md');
    }

    if (size === 'small' || size === 'sm') {
      classes.push('cds--btn--sm');
    }

    if (size) {
      classes.push(`cds--layout--size-${layoutSize(size)}`);
    }

    return classes.join(' ');
  }

  // Forgets the chosen files once `@labelText` changes, so changing it back
  // doesn't bring them back.
  forgetChosen = modifier(
    (_element: HTMLElement, [labelText]: [string | undefined]) => {
      const seen = this.#seenLabelText;

      this.#seenLabelText = labelText;

      if (seen === labelText) {
        return;
      }

      afterRender(this, () => {
        if (this.chosen && this.chosen.labelText !== labelText) {
          this.chosen = undefined;
        }
      });
    },
  );

  setInputElement = (element: HTMLElement) => {
    this.inputElement = element as HTMLInputElement;
  };

  setButtonElement = (element: HTMLElement) => {
    this.args.onButtonInsert?.(element as HTMLButtonElement);
  };

  handleButtonClick = () => {
    if (this.inputElement) {
      this.inputElement.value = '';
      this.inputElement.click();
    }
  };

  handleFileChange = (event: Event) => {
    const files = (event.target as HTMLInputElement).files;

    if (files && !this.args.disableLabelChanges) {
      const { labelText } = this.args;

      if (files.length > 0) {
        this.chosen = { count: files.length, name: files[0]!.name, labelText };
      }
    }

    this.args.onChange?.(event);
  };

  <template>
    <button
      type="button"
      disabled={{@disabled}}
      class={{this.classes}}
      {{on "click" this.handleButtonClick}}
      {{captureElement this.setButtonElement}}
      {{this.forgetChosen @labelText}}
      ...attributes
    >{{this.label}}</button><label
      class="cds--visually-hidden"
      for={{this.inputId}}
    ><span>{{this.label}}</span></label><input
      class="cds--visually-hidden"
      id={{this.inputId}}
      type="file"
      tabindex="-1"
      disabled={{@disabled}}
      multiple={{@multiple}}
      accept={{this.acceptAttr}}
      name={{@name}}
      {{captureElement this.setInputElement}}
      {{on "change" this.handleFileChange}}
    />
  </template>
}
