import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import RadioTile from '../radio-tile.gts';

import type { WithBoundArgs } from '@glint/template';
import type { Value } from '../radio-tile.gts';

export interface TileGroupSignature {
  Args: {
    legend?: string;
    name: string;
    disabled?: boolean;
    required?: boolean;
    /** The selected value. The group goes back to it unless `@onChange` updates it. */
    valueSelected?: Value;
    defaultSelected?: Value;
    onChange?: (
      value: Value | undefined,
      name: string | undefined,
      event: Event,
    ) => void;
  };
  Element: HTMLFieldSetElement;
  Blocks: {
    default: [RadioTile: WithBoundArgs<typeof RadioTile, 'group'>];
  };
}

export default class TileGroup extends Component<TileGroupSignature> {
  @tracked _selectedValue?: Value;
  #defaultSelected = this.args.defaultSelected;

  get selectedValue() {
    return (
      this.args.valueSelected ?? this._selectedValue ?? this.#defaultSelected
    );
  }

  // A form reset: its tiles call this.
  reset() {
    this._selectedValue = undefined;
  }

  setCurrent = (
    value: Value | undefined,
    name: string | undefined,
    event: Event,
  ) => {
    this._selectedValue = value;
    this.args.onChange?.(value, name, event);
  };

  <template>
    <fieldset class="cds--tile-group" disabled={{@disabled}} ...attributes>
      {{#if @legend}}
        <legend class="cds--label">{{@legend}}</legend>
      {{/if}}
      <div>
        {{~yield (component RadioTile group=this)~}}
      </div>
    </fieldset>
  </template>
}
