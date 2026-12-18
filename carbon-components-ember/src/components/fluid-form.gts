/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import FluidComboBox from './fluid-combo-box.gts';
import FluidDatePicker from './fluid-date-picker.gts';
import FluidDropdown from './fluid-dropdown.gts';
import FluidMultiSelect from './fluid-multi-select.gts';
import FluidNumberInput from './fluid-number-input.gts';
import FluidPasswordInput from './fluid-password-input.gts';
import FluidSearch from './fluid-search.gts';
import FluidSelect from './fluid-select.gts';
import FluidTextArea from './fluid-text-area.gts';
import FluidTextInput from './fluid-text-input.gts';
import Form from './form.gts';

import type { TOC } from '@ember/component/template-only';
import type { FormSignature } from './form.gts';

export interface FluidFormSignature {
  Blocks: {
    default: [
      {
        ComboBox: typeof FluidComboBox;
        DatePicker: typeof FluidDatePicker;
        Dropdown: typeof FluidDropdown;
        MultiSelect: typeof FluidMultiSelect;
        NumberInput: typeof FluidNumberInput;
        PasswordInput: typeof FluidPasswordInput;
        Search: typeof FluidSearch;
        Select: typeof FluidSelect;
        TextArea: typeof FluidTextArea;
        TextInput: typeof FluidTextInput;
      },
    ];
  };
  Element: FormSignature['Element'];
}

/**
 * Carbon React's FluidForm: a Form in the fluid style. It yields the inputs
 * Carbon React's FluidForm makes fluid, as their Fluid components:
 * `<form.TextInput>` is `FluidTextInput`, and `<form.MultiSelect
 * @isFilterable={{true}}>` stands in for FilterableMultiSelect. Ember has no
 * context to make the plain ones fluid.
 */
const FluidForm: TOC<FluidFormSignature> = <template>
  <Form class="cds--form--fluid" ...attributes>
    {{~yield
      (hash
        ComboBox=FluidComboBox
        DatePicker=FluidDatePicker
        Dropdown=FluidDropdown
        MultiSelect=FluidMultiSelect
        NumberInput=FluidNumberInput
        PasswordInput=FluidPasswordInput
        Search=FluidSearch
        Select=FluidSelect
        TextArea=FluidTextArea
        TextInput=FluidTextInput
      )
    ~}}
  </Form>
</template>;

export default FluidForm;
