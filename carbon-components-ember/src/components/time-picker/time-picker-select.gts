/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import type Owner from '@ember/owner';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import ChevronDown from '../icons/chevron-down.ts';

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
    /**
     * Called with the `change` event on each change, as Carbon React's
     * `onChange`; the value is `event.target.value`.
     */
    onChange?: (event: Event & { target: HTMLSelectElement }) => void;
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
  // attribute would select nothing. Select it once they're in.
  syncValue = modifier(
    (select: HTMLSelectElement, [value]: [value: string | undefined]) => {
      if (value !== undefined) select.value = value;
    },
  );

  handleChange = (event: Event) => {
    const select = event.currentTarget as HTMLSelectElement;
    this.internalValue = select.value;
    this.args.onChange?.(event as Event & { target: HTMLSelectElement });
    // A controlled select goes back to `@value` if the change didn't update it.
    if (this.args.value !== undefined) select.value = this.args.value;
  };

  // A read-only select takes focus, but doesn't open or change from the
  // keyboard.
  handleMouseDown = (event: MouseEvent) => {
    if (!this.readOnly) return;
    event.preventDefault();
    (event.currentTarget as HTMLSelectElement).focus();
  };

  handleKeyDown = (event: KeyboardEvent) => {
    if (this.readOnly && ['ArrowDown', 'ArrowUp', ' '].includes(event.key)) {
      event.preventDefault();
    }
  };

  <template>
    <div class="cds--select cds--time-picker__select {{@className}}">
      <select
        aria-label="open list of options"
        class="cds--select-input"
        id={{this.id}}
        disabled={{this.disabled}}
        aria-readonly={{if this.readOnly "true"}}
        ...attributes
        {{this.syncValue this.value}}
        {{on "change" this.handleChange}}
        {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- a select opens on mousedown, so a read-only one prevents it there }}
        {{on "mousedown" this.handleMouseDown}}
        {{on "keydown" this.handleKeyDown}}
      >
        {{~yield~}}
      </select>
      <ChevronDown @size="16" @svgClass="cds--select__arrow" />
    </div>
  </template>
}
