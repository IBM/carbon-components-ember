/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { followTextDirection } from './-private/text-direction.ts';
import AILabel from './ai-label.gts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import WarningFilled from './icons/warning-filled.ts';
import controlledChecked from '../modifiers/controlled-checked.ts';
import formReset from '../modifiers/form-reset.ts';
import indeterminate from '../modifiers/indeterminate.ts';
import { fieldState } from './-private/field.gts';

import type CheckboxGroup from './checkbox-group.gts';
import type { WithBoundArgs } from '@glint/template';
import type {
  FieldHelperArgs,
  FieldLabelArgs,
  FieldValidationArgs,
  FieldValidationBlocks,
  FieldHelperBlocks,
} from './-private/field.gts';

export interface CheckboxSignature {
  Element: HTMLInputElement;
  Args: FieldLabelArgs &
    FieldHelperArgs &
    FieldValidationArgs & {
      /**
       * Classes for the wrapper, as Carbon React's `className`. `class` and
       * the other attributes go on the `<input>`.
       */
      className?: string;
      /** Whether the checkbox is checked. It goes back to this unless `@onChange` updates it. */
      checked?: boolean;
      /**
       * Specify whether the checkbox is checked when first rendered, leaving
       * the state to it afterwards.
       */
      defaultChecked?: boolean;
      /** Specify whether the Checkbox should be disabled */
      disabled?: boolean;
      /**
       * The `CheckboxGroup` it belongs to. The group's yielded `Checkbox` has
       * it set.
       */
      group?: CheckboxGroup;
      /** Provide an `id` to uniquely identify the Checkbox input */
      id?: string;
      /**
       * Specify whether the Checkbox is in an indeterminate state
       * @default false
       */
      indeterminate?: boolean;
      /**
       * Called with the `change` event, as Carbon React's `onChange`, and
       * the new checked state and the `<input>`'s id. A read-only checkbox
       * doesn't call it.
       */
      onChange?: (
        event: Event & { target: HTMLInputElement },
        data: { checked: boolean; id: string },
      ) => void;
      /** The label's tooltip. */
      title?: string;
    };
  Blocks: {
    /** The label's content, in place of `@labelText`. */
    default: [];
    /**
     * **Experimental:** an AI label, or any other decorator, shown after the
     * label. Yields an `AILabel` already set up for it; with
     * `@kind="inline"`, also pass `@size="md"`.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  } & FieldValidationBlocks &
    FieldHelperBlocks;
}

export default class Checkbox extends Component<CheckboxSignature> {
  guid = guidFor(this);

  #defaultChecked = this.args.defaultChecked ?? false;

  get id() {
    return this.args.id ?? `checkbox-${this.guid}`;
  }

  get field() {
    const { args } = this;
    const { group } = args;

    return fieldState(this.id, {
      disabled: args.disabled ?? group?.args.disabled,
      readOnly: args.readOnly ?? group?.args.readOnly,
      invalid: args.invalid ?? group?.field.invalid,
      warn: args.warn ?? group?.field.warn,
    });
  }

  get helperId() {
    return `checkbox-helper-text-${this.guid}`;
  }

  showHelper = (hasHelperBlock: boolean) =>
    !this.field.invalid &&
    !this.field.warn &&
    (hasHelperBlock || !!this.args.helperText);

  get checked() {
    return this.args.checked ?? this.#defaultChecked;
  }

  reset = () => this.checked;

  // A read-only checkbox doesn't toggle or report a change, as in Carbon React.
  preventToggle = (event: MouseEvent) => {
    if (this.field.readOnly) {
      event.preventDefault();
    }
  };

  handleChange = (event: Event) => {
    if (this.field.readOnly) {
      return;
    }

    const input = event.target as HTMLInputElement;

    this.args.onChange?.(event as Event & { target: HTMLInputElement }, {
      checked: input.checked,
      id: this.id,
    });
  };

  <template>
    <div
      class="cds--form-item cds--checkbox-wrapper
        {{if this.field.readOnly 'cds--checkbox-wrapper--readonly'}}
        {{if this.field.invalid 'cds--checkbox-wrapper--invalid'}}
        {{if this.field.warn 'cds--checkbox-wrapper--warning'}}
        {{if (has-block 'decorator') 'cds--checkbox-wrapper--decorator'}}
        {{@className}}"
    >
      <input
        disabled={{this.field.disabled}}
        ...attributes
        type="checkbox"
        data-invalid={{if this.field.invalid "true"}}
        class="cds--checkbox"
        id={{this.id}}
        aria-readonly={{if this.field.readOnly "true"}}
        checked={{this.checked}}
        {{controlledChecked @checked}}
        {{formReset this.reset}}
        {{indeterminate @indeterminate}}
        {{on "click" this.preventToggle}}
        {{on "change" this.handleChange}}
      />
      <label
        for={{this.id}}
        class="cds--checkbox-label"
        title={{if @title @title ""}}
      >
        <div
          class="cds--checkbox-label-text
            {{if @hideLabel 'cds--visually-hidden'}}"
          dir="auto"
          {{followTextDirection}}
        >
          {{~#if (has-block)~}}
            {{yield}}
          {{~else~}}
            {{@labelText}}
          {{~/if~}}
        </div>
      </label>
      {{#if (has-block "decorator")}}
        <div class="cds--checkbox-wrapper-inner--decorator">
          {{~yield (component AILabel size="mini") to="decorator"~}}
        </div>
      {{/if}}
      <div class="cds--checkbox__validation-msg">
        {{~#if this.field.invalid~}}
          <WarningFilled @svgClass="cds--checkbox__invalid-icon" />
          <div class="cds--form-requirement">{{unless
              (has-block "invalidText")
              @invalidText
            }}{{yield to="invalidText"}}</div>
        {{~else if this.field.warn~}}
          <WarningAltFilled
            @svgClass="cds--checkbox__invalid-icon cds--checkbox__invalid-icon--warning"
          />
          <div class="cds--form-requirement">{{unless
              (has-block "warnText")
              @warnText
            }}{{yield to="warnText"}}</div>
        {{~/if~}}
      </div>
      {{#if (this.showHelper (has-block "helperText"))}}
        <div id={{this.helperId}} class="cds--form__helper-text">{{unless
            (has-block "helperText")
            @helperText
          }}{{yield to="helperText"}}</div>
      {{/if}}
    </div>
  </template>
}
