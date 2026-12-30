/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import AILabel from './ai-label.gts';
import Checkbox from './checkbox.gts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import WarningFilled from './icons/warning-filled.ts';
import { fieldState } from './-private/field.gts';
import describedBy from '../modifiers/described-by.ts';
import legendId from '../modifiers/legend-id.ts';

import type { WithBoundArgs } from '@glint/template';
import type {
  FieldHelperArgs,
  FieldHelperBlocks,
  FieldLegendBlocks,
  FieldValidationArgs,
  FieldValidationBlocks,
} from './-private/field.gts';
import type { FormGroupSignature } from './form-group.gts';

export interface CheckboxGroupSignature {
  Element: HTMLFieldSetElement;
  Args: FieldHelperArgs &
    FieldValidationArgs & {
      /** Specify whether the group, and so each checkbox in it, is disabled. */
      disabled?: boolean;
      /**
       * The `id` of the fieldset's legend, which its `aria-labelledby` points
       * at.
       */
      legendId?: FormGroupSignature['Args']['legendId'];
      /** Provide the text to be rendered inside of the fieldset legend. */
      legendText?: FormGroupSignature['Args']['legendText'];
      /**
       * Provide the orientation for how the checkboxes should be displayed.
       * @default 'vertical'
       */
      orientation?: 'horizontal' | 'vertical';
    };
  Blocks: {
    /**
     * The group's checkboxes. The yielded `Checkbox` gets the group's
     * `@invalid`, `@readOnly`, `@warn` and `@disabled`; one it is given its
     * own keeps it. A disabled group's fieldset disables its checkboxes
     * whatever they are given.
     */
    default: [Checkbox: WithBoundArgs<typeof Checkbox, 'group'>];
    /**
     * **Experimental:** an AI label, or any other decorator, shown after the
     * legend. Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size' | 'kind'>];
  } & FieldLegendBlocks &
    FieldValidationBlocks &
    FieldHelperBlocks;
}

const ariaBoolean = (value?: boolean) =>
  value === undefined ? undefined : String(value);

export default class CheckboxGroup extends Component<CheckboxGroupSignature> {
  guid = guidFor(this);

  get field() {
    return fieldState(`checkbox-group-${this.guid}`, this.args);
  }

  get helperId() {
    return `checkbox-group-helper-text-${this.guid}`;
  }

  showHelper = (hasHelperBlock: boolean) =>
    !this.field.invalid &&
    !this.field.warn &&
    (hasHelperBlock || !!this.args.helperText);

  get readOnlyLabel() {
    return this.args.disabled ? undefined : ariaBoolean(this.args.readOnly);
  }

  get disabledLabel() {
    return ariaBoolean(this.args.disabled);
  }

  <template>
    {{! eslint-disable-next-line ember/template-no-unsupported-role-attributes -- aria-readonly is on Carbon React's fieldset }}
    <fieldset
      class="cds--checkbox-group
        {{if (eq @orientation 'horizontal') 'cds--checkbox-group--horizontal'}}
        {{if this.field.readOnly 'cds--checkbox-group--readonly'}}
        {{if this.field.invalid 'cds--checkbox-group--invalid'}}
        {{if this.field.warn 'cds--checkbox-group--warning'}}
        {{if (has-block 'decorator') 'cds--checkbox-group--decorator'}}"
      disabled={{@disabled}}
      data-invalid={{if this.field.invalid "true"}}
      aria-labelledby={{@legendId}}
      aria-readonly={{this.readOnlyLabel}}
      aria-disabled={{this.disabledLabel}}
      aria-describedby={{if
        (this.showHelper (has-block "helperText"))
        this.helperId
      }}
      ...attributes
      {{describedBy
        (if (this.showHelper (has-block "helperText")) this.helperId)
      }}
      {{legendId @legendId}}
    >
      <legend class="cds--label" id={{@legendId}}>
        {{~unless (has-block "legendText") @legendText~}}
        {{~yield to="legendText"~}}
      </legend>
      {{#if (has-block "decorator")}}
        <div class="cds--checkbox-group-inner--decorator">
          {{~yield
            (component AILabel size="mini" kind="default")
            to="decorator"
          ~}}
        </div>
      {{/if}}
      {{yield (component Checkbox group=this)}}
      <div class="cds--checkbox-group__validation-msg">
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
    </fieldset>
  </template>
}
