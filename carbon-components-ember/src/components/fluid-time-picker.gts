/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import FluidTextInput from './fluid-text-input.gts';
import FluidTimePickerSelect from './fluid-time-picker-select.gts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import WarningFilled from './icons/warning-filled.ts';
import type { FluidTextInputSignature } from './fluid-text-input.gts';
import type { WithBoundArgs } from '@glint/template';

export interface FluidTimePickerSignature {
  Args: Omit<
    FluidTextInputSignature['Args'],
    | 'className'
    | 'hidePasswordLabel'
    | 'onTogglePasswordVisibility'
    | 'showPasswordLabel'
  > & {
    /** Classes for the picker's wrapper, as Carbon React's `className`. */
    className?: string;
  };
  Blocks: {
    /**
     * Render `FluidTimePickerSelect`s beside the field with the one it
     * yields. As in Carbon React, they're disabled while the picker is, and
     * read-only while it is.
     */
    default: [
      FluidTimePickerSelect: WithBoundArgs<
        typeof FluidTimePickerSelect,
        'picker'
      >,
    ];
    /** The field's label, in place of `@labelText`, as FluidTextInput's. */
    labelText: FluidTextInputSignature['Blocks']['labelText'];
  };
  Element: FluidTextInputSignature['Element'];
}

/**
 * Carbon React's FluidTimePicker: a FluidTextInput for the time, with the
 * `FluidTimePickerSelect`s it yields beside it, and one invalid or warning
 * text under them all.
 */
export default class FluidTimePicker extends Component<FluidTimePickerSignature> {
  @tracked selectCount = 0;

  registerSelect = () => void this.selectCount++;
  unregisterSelect = () => void this.selectCount--;

  get classes() {
    const { disabled, invalid, warn, className } = this.args;
    return [
      className,
      'cds--time-picker--fluid',
      // As Carbon React's: equal widths unless there are two selects.
      this.selectCount !== 2 && 'cds--time-picker--equal-width',
      disabled && 'cds--time-picker--fluid--disabled',
      invalid && 'cds--time-picker--fluid--invalid',
      warn && 'cds--time-picker--fluid--warning',
    ]
      .filter(Boolean)
      .join(' ');
  }

  get hasError() {
    return !!this.args.invalid || !!this.args.warn;
  }

  get errorText() {
    if (this.args.invalid) return this.args.invalidText;
    if (this.args.warn) return this.args.warnText;
    return undefined;
  }

  get showInvalidIcon() {
    return this.hasError && !!this.args.invalid;
  }

  <template>
    <div class={{this.classes}}>
      <div class="cds--time-picker--fluid__wrapper">
        <div class="cds--time-picker__input">
          {{#let
            (component
              FluidTextInput
              defaultValue=@defaultValue
              disabled=@disabled
              enableCounter=@enableCounter
              id=@id
              isPassword=@isPassword
              labelText=@labelText
              maxCount=@maxCount
              onChange=@onChange
              placeholder=@placeholder
              readOnly=@readOnly
              translateWithId=@translateWithId
              value=@value
            )
            as |Input|
          ~}}
            {{#if (has-block "labelText")~}}
              <Input ...attributes>
                <:labelText>{{yield to="labelText"}}</:labelText>
              </Input>
            {{~else~}}
              <Input ...attributes />
            {{~/if}}
          {{~/let}}
        </div>
        {{yield (component FluidTimePickerSelect picker=this)}}
      </div>
      {{#if this.hasError}}
        <hr class="cds--time-picker__divider" />
        <div class="cds--form-requirement">{{this.errorText}}</div>
      {{/if}}
      {{! As Carbon React's: the warning icon renders unless invalid. }}
      {{#if this.showInvalidIcon}}
        <WarningFilled
          @size="16"
          @svgClass="cds--time-picker__icon cds--time-picker__icon--invalid"
        />
      {{else}}
        <WarningAltFilled
          @size="16"
          @svgClass="cds--time-picker__icon cds--time-picker__icon--warn"
        />
      {{/if}}
    </div>
  </template>
}
