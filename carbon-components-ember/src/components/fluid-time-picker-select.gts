/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import FluidSelect from './fluid-select.gts';
import { afterRender } from '../utils/after-render.ts';
import type Owner from '@ember/owner';
import type FluidTimePicker from './fluid-time-picker.gts';
import type { FluidSelectSignature } from './fluid-select.gts';

export interface FluidTimePickerSelectSignature {
  Args: Pick<
    FluidSelectSignature['Args'],
    | 'className'
    | 'defaultValue'
    | 'disabled'
    | 'id'
    | 'labelText'
    | 'onChange'
    | 'readOnly'
  > & {
    /** Bound by the `FluidTimePicker` that yields this select. */
    picker?: FluidTimePicker;
  };
  Blocks: { default: FluidSelectSignature['Blocks']['default'] };
  Element: FluidSelectSignature['Element'];
}

/**
 * Carbon React's FluidTimePickerSelect: a FluidSelect beside a
 * `FluidTimePicker`'s field, such as for AM and PM or the time zone.
 */
export default class FluidTimePickerSelect extends Component<FluidTimePickerSelectSignature> {
  constructor(owner: Owner, args: FluidTimePickerSelectSignature['Args']) {
    super(owner, args);
    const { picker } = args;
    if (!picker) return;
    // The picker sizes its selects by how many there are.
    afterRender(this, () => {
      picker.registerSelect();
      registerDestructor(this, () => picker.unregisterSelect());
    });
  }

  // As Carbon React's FluidTimePicker passes them to its selects: disabled
  // while it is, else read-only while it is.
  get disabled() {
    return this.args.picker?.args.disabled ? true : this.args.disabled;
  }

  get readOnly() {
    const picker = this.args.picker?.args;
    return picker && !picker.disabled && picker.readOnly
      ? true
      : this.args.readOnly;
  }

  <template>
    <FluidSelect
      @className={{@className}}
      @defaultValue={{@defaultValue}}
      @disabled={{this.disabled}}
      @id={{@id}}
      @labelText={{@labelText}}
      @onChange={{@onChange}}
      @readOnly={{this.readOnly}}
      ...attributes
      as |SelectItem|
    >{{yield SelectItem}}</FluidSelect>
  </template>
}
