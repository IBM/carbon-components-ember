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
import readOnlySelect from '../../modifiers/read-only-select.ts';
import { changesOf, countChange } from '../../utils/control-changes.ts';
import { textDefaults } from '../../utils/translator.ts';

import type Owner from '@ember/owner';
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
     * Pass in `<option>`/`SelectItemGroup` elements
     */
    default: [];
  };
}

export default class TimePickerSelect extends Component<TimePickerSelectSignature> {
  @tracked internalValue?: string;

  guid = guidFor(this);

  defaultText = textDefaults(this, 'time-picker-select', {
    'aria-label': 'open list of options',
  });

  constructor(owner: Owner, args: TimePickerSelectSignature['Args']) {
    super(owner, args);
    this.internalValue = args.defaultValue;
  }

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
  // the user picks another and it stays as it was.
  syncValue = modifier(
    (select: HTMLSelectElement, [value]: [value: string | undefined]) => {
      void changesOf(select);

      if (value !== undefined) {
        select.value = value;
      }
    },
  );

  handleChange = (event: Event) => {
    this.internalValue = (event.currentTarget as HTMLSelectElement).value;
    countChange(event);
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
        {{this.syncValue this.value}}
        {{on "change" this.handleChange}}
      >
        {{~yield~}}
      </select>
      <ChevronDown @size="16" @svgClass="cds--select__arrow" />
    </div>
  </template>
}
