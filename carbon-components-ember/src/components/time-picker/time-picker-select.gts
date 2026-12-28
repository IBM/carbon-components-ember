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
import ChevronDown from '../icons/chevron-down.ts';
import SelectItem from '../select-item.gts';
import formReset from '../../modifiers/form-reset.ts';
import readOnlySelect from '../../modifiers/read-only-select.ts';
import { afterRender } from '../../utils/after-render.ts';
import { changesOf, countChange } from '../../utils/control-changes.ts';
import { selectValue } from '../../utils/select-value.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { WithBoundArgs } from '@glint/template';
import type TimePicker from '../time-picker.gts';

export interface TimePickerSelectSignature {
  Args: {
    /**
     * Classes for the wrapper, as Carbon React's `className`. `class` and the
     * other attributes go on the `<select>`.
     */
    className?: string;
    /**
     * Specify a custom `id` for the `<select>`
     */
    id?: string;
    /**
     * Specify whether the control is disabled
     * @default false
     */
    disabled?: boolean;
    /**
     * Specify whether the `<select>` is read-only. One a read-only
     * `TimePicker` yields always is, unless it's disabled.
     */
    readOnly?: boolean;
    /**
     * Specify the value of the `<select>`
     */
    value?: string;
    /**
     * Optionally provide the default value of the `<select>`
     */
    defaultValue?: string;
    /** Bound by the `TimePicker` that yields this select. */
    picker?: TimePicker;
  };
  Element: HTMLSelectElement;
  Blocks: {
    /**
     * Yields `SelectItem` for the options. With it, `@value` selects one that
     * renders later too, where it can't see a plain `<option>` do so.
     */
    default: [SelectItem: WithBoundArgs<typeof SelectItem, 'select'>];
  };
}

export default class TimePickerSelect extends Component<TimePickerSelectSignature> {
  #defaultValue = this.args.defaultValue;

  @tracked internalValue = this.#defaultValue;
  @tracked optionChanges = 0;

  guid = guidFor(this);

  defaultText = textDefaults(this, 'time-picker-select', {
    'aria-label': 'open list of options',
  });

  get id() {
    return this.args.id ?? `time-picker-select-${this.guid}`;
  }

  get value() {
    return this.args.value ?? this.internalValue;
  }

  // As Carbon React's TimePicker passes them to its selects.
  get disabled() {
    return this.args.disabled ?? this.args.picker?.args.disabled;
  }

  get readOnly() {
    return (
      !!(this.args.readOnly || this.args.picker?.args.readOnly) &&
      !this.disabled
    );
  }

  // Glimmer sets a <select>'s value before its options render, so a value
  // attribute would select nothing. Select it once they're in, and again when
  // they change, or the user picks another and it stays as it was.
  syncValue = modifier(
    (
      select: HTMLSelectElement,
      [value, optionChanges]: [
        value: string | undefined,
        optionChanges: number,
      ],
    ) => {
      void changesOf(select);
      void optionChanges;

      if (value !== undefined) {
        selectValue(select, value);
      }
    },
  );

  optionsChanged = () => afterRender(this, () => void this.optionChanges++);

  handleChange = (event: Event) => {
    this.internalValue = (event.currentTarget as HTMLSelectElement).value;
    countChange(event);
  };

  reset = () => {
    this.internalValue = this.#defaultValue;

    return this.value;
  };

  <template>
    <div
      class="cds--select cds--time-picker__select {{@className}}"
      {{readOnlySelect this.readOnly}}
    >
      <select
        aria-label={{this.defaultText "aria-label"}}
        class="cds--select-input"
        id={{this.id}}
        disabled={{this.disabled}}
        aria-readonly={{if this.readOnly "true"}}
        ...attributes
        {{this.syncValue this.value this.optionChanges}}
        {{formReset this.reset}}
        {{on "change" this.handleChange}}
      >
        {{~yield (component SelectItem select=this)~}}
      </select>
      <ChevronDown @size="16" @svgClass="cds--select__arrow" />
    </div>
  </template>
}
