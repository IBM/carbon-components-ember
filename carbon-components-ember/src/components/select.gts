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
import AILabel from './ai-label.gts';
import SelectItem from './select-item.gts';
import ChevronDown from './icons/chevron-down.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import WarningFilled from './icons/warning-filled.ts';
import describedBy from '../modifiers/described-by.ts';
import formReset from '../modifiers/form-reset.ts';
import readOnlySelect from '../modifiers/read-only-select.ts';
import { afterRender } from '../utils/after-render.ts';
import { changesOf, countChange } from '../utils/control-changes.ts';
import { optionFor, selectValue } from '../utils/select-value.ts';
import { textDefaults } from '../utils/translator.ts';
import { FieldMessage, fieldState } from './-private/field.gts';

import type { WithBoundArgs } from '@glint/template';
import type {
  FieldHelperArgs,
  FieldHelperBlocks,
  FieldLabelArgs,
  FieldLabelBlocks,
  FieldValidationArgs,
  FieldValidationBlocks,
} from './-private/field.gts';

export interface SelectSignature {
  Element: HTMLSelectElement;
  Args: FieldValidationArgs &
    FieldHelperArgs &
    FieldLabelArgs & {
      /**
       * Specify an optional className to be applied to the node containing the
       * label and the select box. Attributes go to the `<select>`.
       */
      className?: string;
      /**
       * Optionally provide the default value of the `<select>`
       */
      defaultValue?: string | number;
      /**
       * Specify whether the control is disabled
       * @default false
       */
      disabled?: boolean;
      /**
       * Specify a custom `id` for the `<select>`
       */
      id?: string;
      /**
       * Specify whether you want the inline version of this control
       * @default false
       */
      inline?: boolean;
      /**
       * The field's label.
       * @default 'Select'
       */
      labelText?: string;
      /**
       * Reserved for use with Pagination component. Will not render a label for
       * the select since Pagination renders one for us.
       * @default false
       */
      noLabel?: boolean;
      /**
       * Specify the size of the Select Input.
       */
      size?: 'xs' | 'sm' | 'md' | 'lg';
      /**
       * The value of the `<select>`. While it's set, the select shows it, and
       * goes back to it after a change that isn't passed back to `@value`.
       */
      value?: string | number;
      /**
       * Set by FluidSelect, as Carbon React's `FormContext`: the fluid style,
       * with the invalid or warning text inside the field.
       * @internal
       */
      isFluid?: boolean;
    };
  Blocks: {
    /**
     * The options: the yielded `SelectItem`, optionally grouped in
     * `SelectItemGroup`s. It keeps `@value` selected as the options change.
     */
    default: [SelectItem: WithBoundArgs<typeof SelectItem, 'select'>];
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the
     * field. Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  } & FieldLabelBlocks &
    FieldValidationBlocks &
    FieldHelperBlocks;
}

// Carbon titles the select with the selected option's text, or the first
// option's.
const selectedText = (select: HTMLSelectElement) =>
  select.options[select.selectedIndex]?.text || select.options[0]?.text || '';

export default class Select extends Component<SelectSignature> {
  @tracked title?: string;
  @tracked isFocused = false;

  // Toggling `@inline` renders a new <select>.
  selectElement?: HTMLSelectElement;

  // React applies `@defaultValue` to each <select> it mounts.
  defaulted = new WeakSet<HTMLSelectElement>();

  resyncing = false;

  defaultText = textDefaults(this, 'select', { 'label-text': 'Select' });

  get id() {
    return this.args.id ?? `select-${guidFor(this)}`;
  }

  get labelText() {
    return this.args.labelText ?? this.defaultText('label-text');
  }

  // The invalid or warning text replaces the helper text, except inline or
  // fluid: it goes in the field's wrapper, and the helper stays below it.
  showHelper = (hasHelperBlock: boolean) =>
    (hasHelperBlock || !!this.args.helperText) &&
    (!!this.args.inline ||
      !!this.args.isFluid ||
      (!this.field.invalid && !this.field.warn));

  // Fluid, the validation text goes inside the field, under a divider.
  get isFluid() {
    return !!this.args.isFluid && !this.args.inline;
  }

  get fluidClasses() {
    if (!this.isFluid) {
      return undefined;
    }

    return [
      this.field.invalid && 'cds--select--fluid--invalid',
      this.isFocused && 'cds--select--fluid--focus',
    ]
      .filter(Boolean)
      .join(' ');
  }

  get field() {
    return fieldState(this.id, {
      disabled: this.args.disabled,
      readOnly: this.args.readOnly,
      invalid: this.args.invalid,
      warn: this.args.warn,
    });
  }

  describedBy = (hasHelperBlock: boolean) => {
    if (this.field.invalid) {
      return this.field.invalidId;
    }

    if (this.field.warn) {
      return this.field.warnId;
    }

    if (
      !this.args.inline &&
      !this.args.isFluid &&
      (hasHelperBlock || this.args.helperText)
    ) {
      return this.field.helperId;
    }

    return undefined;
  };

  get sizeClasses() {
    const { size } = this.args;

    return size ? `cds--select--${size} cds--layout--size-${size}` : undefined;
  }

  // The options render after the <select>'s attributes are set, so a value
  // attribute would find nothing to select. Select it once they're in, and
  // whenever `@value` changes, or the user picks another and it doesn't.
  syncValue = modifier(
    (
      select: HTMLSelectElement,
      [value]: [value: string | number | undefined],
    ) => {
      void changesOf(select);

      if (value !== undefined) {
        selectValue(select, value);
      } else if (
        !this.defaulted.has(select) &&
        this.args.defaultValue !== undefined
      ) {
        selectValue(select, this.args.defaultValue, true);
      }

      this.defaulted.add(select);
      this.selectElement = select;
      afterRender(this, () => (this.title = selectedText(select)));
    },
  );

  // Options rendered later, or in place of the selected one, would lose
  // `@value`; React selects it again on that render, so this does too.
  optionsChanged = () => {
    if (this.resyncing) {
      return;
    }

    this.resyncing = true;
    afterRender(this, () => {
      this.resyncing = false;
      const select = this.selectElement;

      if (!select?.isConnected) {
        return;
      }

      if (this.args.value !== undefined) {
        selectValue(select, this.args.value);
      }

      this.title = selectedText(select);
    });
  };

  handleFocus = (event: FocusEvent) => {
    this.isFocused = event.type === 'focusin';
  };

  handleChange = (event: Event) => countChange(event);

  // Uncontrolled, the options know their default.
  reset = () => {
    const { value } = this.args;

    this.title = optionFor(this.selectElement!, value)?.text ?? '';

    return value;
  };

  <template>
    <div class="cds--form-item {{@className}}">
      <div
        class="cds--select
          {{if @inline 'cds--select--inline'}}
          {{if this.field.invalid 'cds--select--invalid'}}
          {{if this.field.disabled 'cds--select--disabled'}}
          {{if this.field.readOnly 'cds--select--readonly'}}
          {{if this.field.warn 'cds--select--warning'}}
          {{this.fluidClasses}}
          {{if (has-block 'decorator') 'cds--select--decorator'}}
          {{this.sizeClasses}}"
      >
        {{#unless @noLabel}}
          <label
            for={{this.id}}
            class="cds--label
              {{if @hideLabel 'cds--visually-hidden'}}
              {{if this.field.disabled 'cds--label--disabled'}}
              {{if this.field.readOnly 'cds--label--readonly'}}"
            dir="auto"
            {{followTextDirection}}
          >
            {{~unless (has-block "labelText") this.labelText~}}
            {{~yield to="labelText"~}}
          </label>
        {{/unless}}
        {{! Inline, the field and its validation message share a wrapper. }}
        {{#let (element (if @inline "div" "")) as |InlineWrapper|}}
          <InlineWrapper class="cds--select-input--inline__wrapper">
            <div
              class="cds--select-input__wrapper"
              data-invalid={{if this.field.invalid "true"}}
              {{readOnlySelect this.field.readOnly}}
              {{on "focusin" this.handleFocus}}
              {{on "focusout" this.handleFocus}}
            >
              {{! The title goes first, so a title attribute replaces it. }}
              <select
                title={{this.title}}
                disabled={{this.field.disabled}}
                aria-describedby={{this.describedBy (has-block "helperText")}}
                ...attributes
                {{describedBy (this.describedBy (has-block "helperText"))}}
                id={{this.id}}
                class="cds--select-input"
                aria-invalid={{if this.field.invalid "true"}}
                aria-readonly={{if this.field.readOnly "true"}}
                {{this.syncValue @value}}
                {{formReset this.reset}}
                {{on "change" this.handleChange}}
              >
                {{~yield (component SelectItem select=this)~}}
              </select>
              <ChevronDown @size="16" @svgClass="cds--select__arrow" />
              {{#if this.field.invalid}}
                <WarningFilled
                  @size="16"
                  @svgClass="cds--select__invalid-icon"
                />
              {{else if this.field.warn}}
                <WarningAltFilled
                  @size="16"
                  @svgClass="cds--select__invalid-icon cds--select__invalid-icon--warning"
                />
              {{/if}}
              {{#if (has-block "decorator")}}
                {{#unless @inline}}
                  <div class="cds--select__inner-wrapper--decorator">
                    {{~yield (component AILabel size="mini") to="decorator"~}}
                  </div>
                {{/unless}}
              {{/if}}
              {{#if this.isFluid}}
                <hr class="cds--select__divider" />
                <FieldMessage @field={{this.field}}>
                  <:invalidText>
                    {{~unless (has-block "invalidText") @invalidText~}}
                    {{~yield to="invalidText"~}}
                  </:invalidText>
                  <:warnText>
                    {{~unless (has-block "warnText") @warnText~}}
                    {{~yield to="warnText"~}}
                  </:warnText>
                </FieldMessage>
              {{/if}}
            </div>
            {{#unless this.isFluid}}
              <FieldMessage @field={{this.field}}>
                <:invalidText>
                  {{~unless (has-block "invalidText") @invalidText~}}
                  {{~yield to="invalidText"~}}
                </:invalidText>
                <:warnText>
                  {{~unless (has-block "warnText") @warnText~}}
                  {{~yield to="warnText"~}}
                </:warnText>
              </FieldMessage>
            {{/unless}}
          </InlineWrapper>
        {{/let}}
        {{#if (this.showHelper (has-block "helperText"))}}
          <div
            id={{this.field.helperId}}
            class="cds--form__helper-text
              {{if this.field.disabled 'cds--form__helper-text--disabled'}}"
            dir="auto"
            {{followTextDirection}}
          >{{unless (has-block "helperText") @helperText}}{{yield
              to="helperText"
            }}</div>
        {{/if}}
      </div>
    </div>
  </template>
}
