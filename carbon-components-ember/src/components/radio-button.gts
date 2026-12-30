import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { followTextDirection } from './-private/text-direction.ts';
import AILabel from './ai-label.gts';
import { FieldMessage, fieldState } from './-private/field.gts';
import controlledChecked from '../modifiers/controlled-checked.ts';
import formReset from '../modifiers/form-reset.ts';

import type RadioButtonGroup from './radio-button/radio-button-group.gts';
import type { WithBoundArgs } from '@glint/template';
import type {
  FieldHelperArgs,
  FieldLabelArgs,
  FieldValidationArgs,
  FieldValidationBlocks,
} from './-private/field.gts';

export type Value = string | number;

export interface RadioButtonSignature {
  Args: Pick<FieldHelperArgs, 'readOnly'> &
    FieldLabelArgs &
    FieldValidationArgs & {
      /**
       * Classes for the wrapper, as Carbon React's `className`. `class` and the
       * other attributes go on the `<input>`.
       */
      className?: string;
      /**
       * The `id` of the `<input>`, which its label points at. Auto-generated
       * when omitted.
       */
      id?: string;
      /** Defaults to an empty string, as in Carbon React. */
      value?: Value;
      /**
       * The `name` of the `<input>`. Defaults to the group's, else one shared
       * by radio buttons of the same group.
       */
      name?: string;
      /** In a group, it counts only while the group has no selection. */
      checked?: boolean;
      /**
       * Whether it is checked at first, for the uncontrolled case, when
       * `@checked` isn't set.
       */
      defaultChecked?: boolean;
      /**
       * Disables the radio button. A disabled group's fieldset disables it too.
       * @default false
       */
      disabled?: boolean;
      /**
       * Which side of the control the label goes on, `'left'` or `'right'`.
       * @default 'right'
       */
      labelPosition?: 'left' | 'right';
      /** Whether a choice is required. Defaults to the group's `@required`. */
      required?: boolean;
      /**
       * The `RadioButtonGroup` it belongs to. The group's yielded `RadioButton`
       * has it set.
       */
      group?: RadioButtonGroup;
      /**
       * Called when it is chosen, with its value, its name and the `change`
       * event. In a group, the group's `@onChange` is called too.
       */
      onChange?: (value: Value, name: string | undefined, event: Event) => void;
    };
  Element: HTMLInputElement;
  Blocks: {
    /** The label's content. Keep it text: put an AI label or other controls in `<:decorator>`. */
    default: [];
    /**
     * **Experimental:** an AI label, or any other decorator, shown after the label.
     * Yields an `AILabel` already set up for it;
     * with `@kind="inline"`, also pass `@size="md"`.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  } & FieldValidationBlocks;
}

export default class RadioButton extends Component<RadioButtonSignature> {
  guid = guidFor(this);

  #defaultChecked = !!this.args.defaultChecked;

  get groupGuid() {
    return this.args.group ? guidFor(this.args.group) : this.guid;
  }

  get id() {
    return this.args.id ?? `radio-button-${this.guid}`;
  }

  get name() {
    return (
      this.args.name ??
      this.args.group?.args.name ??
      `radio-button-group-${this.groupGuid}`
    );
  }

  get value() {
    return this.args.value ?? '';
  }

  get field() {
    return fieldState(this.id, this.args);
  }

  get required() {
    return this.args.required ?? this.args.group?.args.required ?? false;
  }

  get wrapperClass() {
    const classes = ['cds--radio-button-wrapper'];

    if (this.args.labelPosition === 'left') {
      classes.push('cds--radio-button-wrapper--label-left');
    }

    if (this.field.invalid) {
      classes.push('cds--radio-button-wrapper--invalid');
    }

    if (this.field.warn) {
      classes.push('cds--radio-button-wrapper--warning');
    }

    return classes.join(' ');
  }

  // As in Carbon React, a group's selection wins, and a radio button's own
  // `@checked` counts only while the group has none.
  get checked() {
    const selected = this.args.group?.selectedValue;

    if (selected !== undefined) {
      return selected === this.value;
    }

    return this.args.checked ?? this.#defaultChecked;
  }

  reset = () => {
    this.args.group?.reset();

    return this.checked;
  };

  // The group hears every change, and a radio button's own `@onChange` runs
  // too, where Carbon React drops it. A read-only group takes none.
  handleChange = (event: Event) => {
    const { group } = this.args;

    if (group?.args.readOnly) {
      return;
    }

    group?.setCurrent(this.value, this.name, event);
    this.args.onChange?.(this.value, this.name, event);
  };

  <template>
    <div
      class="{{this.wrapperClass}}
        {{if (has-block 'decorator') 'cds--radio-button-wrapper--decorator'}}
        {{@className}}"
    >
      <input
        disabled={{this.field.disabled}}
        readonly={{this.field.readOnly}}
        ...attributes
        type="radio"
        class="cds--radio-button"
        id={{this.id}}
        value={{this.value}}
        required={{this.required}}
        name={{this.name}}
        checked={{this.checked}}
        {{controlledChecked (if @group this.checked @checked)}}
        {{formReset this.reset}}
        {{on "change" this.handleChange}}
      />
      <label for={{this.id}} class="cds--radio-button__label">
        <span class="cds--radio-button__appearance"></span>
        {{#if (or (has-block) @labelText)}}
          <span
            class="cds--radio-button__label-text
              {{if @hideLabel 'cds--visually-hidden'}}"
            dir="auto"
            {{followTextDirection}}
          >
            {{~#if (has-block)~}}
              {{yield}}
            {{~else~}}
              {{@labelText}}
            {{~/if~}}
          </span>
        {{/if}}
      </label>
      {{#if (and (has-block "decorator") (or (has-block) @labelText))}}
        <div class="cds--radio-button-wrapper-inner--decorator">
          {{~yield (component AILabel size="mini") to="decorator"~}}
        </div>
      {{/if}}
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
    </div>
  </template>
}
