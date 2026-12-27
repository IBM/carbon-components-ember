import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';

import Button from '../../../src/components/button.gts';
import Checkbox from '../../../src/components/checkbox.gts';
import Layer from '../../../src/components/layer.gts';
import Popover from '../../../src/components/popover.gts';
import FilterIcon from '../../../src/components/icons/filter.ts';

import './table-toolbar-filter.css';

import type { PopoverSignature } from '../../../src/components/popover.gts';

// The `TableToolbarFilter` example from Carbon React's DataTable stories: a
// table toolbar's filter menu, whose checkboxes apply together. Copy it and
// its stylesheet into your app, and import the components from the package:
//
//   import { Button, Checkbox, Layer, Popover } from 'carbon-components-ember/components';
//   import { Filter as FilterIcon } from 'carbon-components-ember/icons';
//
//   import type { PopoverSignature } from 'carbon-components-ember/components/popover';

export interface TableToolbarFilterSignature {
  Element: HTMLButtonElement;
  Args: {
    /** Where the menu opens. Defaults to `bottom-end`. */
    align?: PopoverSignature['Args']['align'];
    /** The checkboxes' labels. */
    options: string[];
    /** The options that filter the table now, which the menu opens with. */
    applied?: string[];
    /** Called with the checked options when the user applies them. */
    onApplyFilter?: (options: string[]) => void;
    /** Called when the user resets the filters. */
    onResetFilter?: () => void;
  };
}

export default class TableToolbarFilter extends Component<TableToolbarFilterSignature> {
  @tracked open = false;
  @tracked checked: string[] = [];

  isChecked = (option: string) => this.checked.includes(option);

  toggle = () => {
    this.open = !this.open;
    this.checked = this.args.applied ?? this.checked;
  };

  close = () => {
    this.open = false;
  };

  check = (option: string, _event: Event, data: { checked: boolean }) => {
    this.checked = data.checked
      ? [...this.checked, option]
      : this.checked.filter((other) => other !== option);
  };

  apply = () => {
    this.close();
    this.args.onApplyFilter?.(this.checked);
  };

  reset = () => {
    this.close();
    this.checked = [];
    this.args.onResetFilter?.();
  };

  <template>
    <Layer>
      <Popover
        @open={{this.open}}
        @isTabTip={{true}}
        @align={{if @align @align "bottom-end"}}
        @onRequestClose={{this.close}}
        as |PopoverContent trigger|
      >
        <button
          type="button"
          class="cds--toolbar-action"
          aria-label="Filtering"
          aria-expanded={{if this.open "true" "false"}}
          {{on "click" this.toggle}}
          {{trigger}}
          ...attributes
        >
          <FilterIcon />
        </button>
        <PopoverContent>
          <div class="table-toolbar-filter-story__options">
            <fieldset class="cds--fieldset">
              <legend class="cds--label">Filter options</legend>
              {{#each @options key="@identity" as |option|}}
                <Checkbox
                  @labelText={{option}}
                  @checked={{this.isChecked option}}
                  @onChange={{fn this.check option}}
                />
              {{/each}}
            </fieldset>
          </div>
          <Button @kind="secondary" {{on "click" this.reset}}>Reset filters</Button>
          <Button {{on "click" this.apply}}>Apply filter</Button>
        </PopoverContent>
      </Popover>
    </Layer>
  </template>
}
