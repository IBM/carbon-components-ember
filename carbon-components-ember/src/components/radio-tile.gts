import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { followTextDirection } from './-private/text-direction.ts';
import AILabel from './ai-label.gts';
import CheckmarkFilled from './icons/checkmark-filled.ts';
import RadioButton from './icons/radio-button.ts';
import RadioButtonChecked from './icons/radio-button-checked.ts';
import controlledChecked from '../modifiers/controlled-checked.ts';
import formReset from '../modifiers/form-reset.ts';
import { ScopedFeatureFlags } from '../utils/feature-flags.ts';

import type RadioTileGroup from './tile/tile-group.gts';
import type { WithBoundArgs } from '@glint/template';

export type Value = string | number;

export interface RadioTileSignature {
  Args: {
    /** Goes on the radio `<input>`, as in Carbon React; other attributes go on the `<label>`. */
    'aria-describedby'?: string;
    /** Goes on the radio `<input>`, as in Carbon React; other attributes go on the `<label>`. */
    'aria-labelledby'?: string;
    id?: string;
    value: Value;
    name?: string;
    /** For a tile of its own; in a group, the group's selection says. */
    checked?: boolean;
    disabled?: boolean;
    /**
     * The tab index of the radio `<input>`.
     * @default 0
     */
    tabIndex?: number;
    /**
     * **Experimental:** rounds the tile's corners. Only applies with a
     * `decorator`.
     */
    hasRoundedCorners?: boolean;
    required?: boolean;
    group?: RadioTileGroup;
    onChange?: (
      value: Value | undefined,
      name: string | undefined,
      event: Event,
    ) => void;
  };
  Element: HTMLLabelElement;
  Blocks: {
    default: [];
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the
     * tile's corner. Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  };
}

export default class RadioTile extends Component<RadioTileSignature> {
  guid = guidFor(this);
  featureFlags = new ScopedFeatureFlags(this);

  get id() {
    return this.args.id ?? `radio-tile-${this.guid}`;
  }

  get name() {
    return this.args.name ?? this.args.group?.args.name;
  }

  get disabled() {
    return this.args.disabled ?? this.args.group?.args.disabled ?? false;
  }

  get required() {
    return this.args.required ?? this.args.group?.args.required ?? false;
  }

  // Matches @carbon/react's RadioTile: the underlying <input> is tabbable
  // (tabIndex defaults to 0) unless disabled, in which case it's removed
  // from the tab order entirely rather than left at its native default.
  get tabIndex() {
    return this.disabled ? undefined : (this.args.tabIndex ?? 0);
  }

  get checked() {
    if (this.args.group) {
      return this.args.group.selectedValue === this.args.value;
    }

    return !!this.args.checked;
  }

  reset = () => {
    this.args.group?.reset();

    return this.checked;
  };

  // With `enable-v12-tile-radio-icons`, a radio button, as Carbon React's.
  get checkmark() {
    if (!this.featureFlags.enabled('enable-v12-tile-radio-icons')) {
      return CheckmarkFilled;
    }

    return this.checked ? RadioButtonChecked : RadioButton;
  }

  handleChange = (event: Event) => {
    this.args.group?.setCurrent(this.args.value, this.name, event);
    this.args.onChange?.(this.args.value, this.name, event);
  };

  // As Carbon React's, Enter selects it too, and doesn't submit its form.
  handleKeyDown = (event: KeyboardEvent) => {
    if (event.key === 'Enter') {
      event.preventDefault();
      (event.currentTarget as HTMLInputElement).click();
    }
  };

  // As Carbon React's: the radio is hidden, so it brings its tile into view.
  revealTile = (event: FocusEvent) => {
    (event.currentTarget as HTMLElement).nextElementSibling?.scrollIntoView({
      block: 'nearest',
      inline: 'nearest',
    });
  };

  <template>
    {{~this.featureFlags.marker~}}
    <div
      class="cds--radio-tile__wrapper
        {{if (has-block 'decorator') 'cds--radio-tile__wrapper--decorator'}}"
    >
      <input
        type="radio"
        class="cds--tile-input"
        id={{this.id}}
        value={{@value}}
        disabled={{this.disabled}}
        required={{this.required}}
        name={{this.name}}
        checked={{this.checked}}
        {{controlledChecked (if @group this.checked @checked)}}
        {{formReset this.reset}}
        {{! eslint-disable-next-line ember/template-no-positive-tabindex }}
        tabindex={{this.tabIndex}}
        aria-describedby={{@aria-describedby}}
        aria-labelledby={{@aria-labelledby}}
        {{on "change" this.handleChange}}
        {{on "keydown" this.handleKeyDown}}
        {{on "focus" this.revealTile}}
      />
      <label
        ...attributes
        for={{this.id}}
        class="cds--tile cds--tile--selectable cds--tile--radio
          {{if this.checked 'cds--tile--is-selected'}}
          {{if this.disabled 'cds--tile--disabled'}}
          {{if (has-block 'decorator') 'cds--tile--decorator'}}
          {{if
            (and (has-block 'decorator') @hasRoundedCorners)
            'cds--tile--decorator-rounded'
          }}"
      >
        <span class="cds--tile__checkmark">
          <this.checkmark />
        </span>
        {{! @carbon/react wraps this in Text, which defaults to a span with dir='auto' - same Text/dir='auto' pattern as Tag/ListItem }}
        <span class="cds--tile-content" dir="auto" {{followTextDirection}}>
          {{~yield~}}
        </span>
      </label>
      {{~#if (has-block "decorator")~}}
        <div class="cds--tile--inner-decorator">
          {{~yield (component AILabel size="xs") to="decorator"~}}
        </div>
      {{~/if~}}
    </div>
  </template>
}
