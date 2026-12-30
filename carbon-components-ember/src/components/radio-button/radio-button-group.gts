import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { followTextDirection } from '../-private/text-direction.ts';
import AILabel from '../ai-label.gts';
import RadioButton from '../radio-button.gts';
import WarningAltFilled from '../icons/warning-alt-filled.ts';
import WarningFilled from '../icons/warning-filled.ts';
import { fieldState } from '../-private/field.gts';
import describedBy from '../../modifiers/described-by.ts';
import readOnlyRadios from '../../modifiers/read-only-radios.ts';
import { ArgState } from '../../utils/arg-state.ts';

import type Owner from '@ember/owner';
import type { WithBoundArgs } from '@glint/template';
import type { Value } from '../radio-button.gts';
import type {
  FieldHelperArgs,
  FieldValidationArgs,
  FieldValidationBlocks,
  FieldHelperBlocks,
} from '../-private/field.gts';

export interface RadioButtonGroupSignature {
  Args: FieldHelperArgs &
    FieldValidationArgs & {
      /** Classes for the outer `<div>`, as Carbon React's `className`. `class` and the other attributes go on the `<fieldset>`. */
      className?: string;
      /**
       * Whether the buttons are in a row or a column.
       * @default 'horizontal'
       */
      orientation?: 'horizontal' | 'vertical';
      /**
       * The side of its button each label is on.
       * @default 'right'
       */
      labelPosition?: 'left' | 'right';
      /** The legend's text. For markup, use the `<:heading>` block. */
      legendText?: string;
      /**
       * The `name` of the group's radio buttons. Auto-generated when omitted.
       */
      name?: string;
      /** Disables the group, and so each radio button in it. */
      disabled?: boolean;
      /**
       * Whether a choice is required, for each radio button in the group that
       * doesn't say otherwise.
       */
      required?: boolean;
      /**
       * The selected value: pair it with `@onChange`. As in Carbon React, a
       * choice still shows when this stays as it was, and a new one replaces it.
       */
      valueSelected?: Value;
      /**
       * The value selected at first, for the uncontrolled case.
       * `@valueSelected` wins over it.
       */
      defaultSelected?: Value;
      /**
       * Called when a radio button is chosen, with its value, its name and the
       * `change` event.
       */
      onChange?: (value: Value, name: string | undefined, event: Event) => void;
    };
  Element: HTMLFieldSetElement;
  Blocks: {
    /** The legend's content. Keep it text: put an AI label in `<:decorator>`. */
    heading: [];
    default: [RadioButton: WithBoundArgs<typeof RadioButton, 'group'>];
    /**
     * **Experimental:** an AI label, or any other decorator, shown after the
     * legend. Yields an `AILabel` already set up for it; keep its default
     * kind, as Carbon React does.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size' | 'kind'>];
  } & FieldValidationBlocks &
    FieldHelperBlocks;
}

export default class RadioButtonGroup extends Component<RadioButtonGroupSignature> {
  guid = guidFor(this);

  #defaultSelected = this.args.defaultSelected;

  // As Carbon React's, a choice shows until `@valueSelected` changes.
  selection = new ArgState(() => this.args.valueSelected);

  constructor(owner: Owner, args: RadioButtonGroupSignature['Args']) {
    super(owner, args);
    this.reset();
  }

  get field() {
    return fieldState(`radio-button-group-${this.guid}`, this.args);
  }

  get orientation() {
    return this.args.orientation ?? 'horizontal';
  }

  get labelPosition() {
    return this.args.labelPosition ?? 'right';
  }

  get selectedValue() {
    return this.selection.value;
  }

  get helperId() {
    return `radio-button-group-helper-text-${this.guid}`;
  }

  // As in Carbon React, the raw `invalid` and `warn` hide the helper text.
  showHelper = (hasHelperBlock: boolean) =>
    !this.args.invalid &&
    !this.args.warn &&
    !this.args.disabled &&
    (hasHelperBlock || !!this.args.helperText);

  // A form reset too: its radio buttons call this.
  reset() {
    this.selection.value = this.args.valueSelected ?? this.#defaultSelected;
  }

  setCurrent = (value: Value, name: string | undefined, event: Event) => {
    this.selection.value = value;
    this.args.onChange?.(value, name, event);
  };

  <template>
    <div class="cds--form-item {{@className}}">
      <fieldset
        class="cds--radio-button-group
          {{if
            (eq this.orientation 'vertical')
            'cds--radio-button-group--vertical'
          }}
          cds--radio-button-group--label-{{this.labelPosition}}
          {{if @readOnly 'cds--radio-button-group--readonly'}}
          {{if this.field.invalid 'cds--radio-button-group--invalid'}}
          {{if this.field.warn 'cds--radio-button-group--warning'}}
          {{if (has-block 'decorator') 'cds--radio-button-group--decorator'}}"
        disabled={{@disabled}}
        data-invalid={{if @invalid "true"}}
        aria-describedby={{if
          (this.showHelper (has-block "helperText"))
          this.helperId
        }}
        ...attributes
        {{describedBy
          (if (this.showHelper (has-block "helperText")) this.helperId)
        }}
        {{readOnlyRadios @readOnly}}
      >
        {{#if (or (has-block "heading") @legendText)}}
          <legend class="cds--label" dir="auto" {{followTextDirection}}>
            {{~#if (has-block "heading")~}}
              {{yield to="heading"}}
            {{~else~}}
              {{@legendText}}
            {{~/if~}}
          </legend>
          {{#if (has-block "decorator")}}
            <div class="cds--radio-button-group-inner--decorator">
              {{~yield
                (component AILabel size="mini" kind="default")
                to="decorator"
              ~}}
            </div>
          {{/if}}
        {{/if}}
        {{yield (component RadioButton group=this)}}
      </fieldset>
      <div class="cds--radio-button__validation-msg">
        {{~#if this.field.invalid~}}
          <WarningFilled @svgClass="cds--radio-button__invalid-icon" />
          <div class="cds--form-requirement">{{unless
              (has-block "invalidText")
              @invalidText
            }}{{yield to="invalidText"}}</div>
        {{~else if this.field.warn~}}
          <WarningAltFilled
            @svgClass="cds--radio-button__invalid-icon cds--radio-button__invalid-icon--warning"
          />
          <div class="cds--form-requirement">{{unless
              (has-block "warnText")
              @warnText
            }}{{yield to="warnText"}}</div>
        {{~/if~}}
      </div>
      {{#if (this.showHelper (has-block "helperText"))}}
        <div
          id={{this.helperId}}
          class="cds--form__helper-text
            {{if @disabled 'cds--form__helper-text--disabled'}}"
        >{{unless (has-block "helperText") @helperText}}{{yield
            to="helperText"
          }}</div>
      {{/if}}
    </div>
  </template>
}
