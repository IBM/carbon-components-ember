import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import AILabel from './ai-label.gts';

import type RadioButtonGroup from './radio-button/radio-button-group.gts';
import type { WithBoundArgs } from '@glint/template';
import type { FieldHelperArgs, FieldLabelArgs } from './-private/field.gts';

export type Value = string | number;

export interface RadioButtonSignature {
  Args: Pick<FieldHelperArgs, 'readOnly'> &
    FieldLabelArgs & {
      /**
       * Classes for the wrapper, as Carbon React's `className`. `class` and the
       * other attributes go on the `<input>`.
       */
      className?: string;
      id?: string;
      value?: Value;
      name?: string;
      checked?: boolean;
      defaultChecked?: boolean;
      disabled?: boolean;
      labelPosition?: 'left' | 'right';
      required?: boolean;
      group?: RadioButtonGroup;
      onChange?: (
        value: Value | undefined,
        name: string | undefined,
        event: Event,
      ) => void;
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
  };
}

export default class RadioButton extends Component<RadioButtonSignature> {
  guid = guidFor(this);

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

  get disabled() {
    return this.args.disabled ?? this.args.group?.args.disabled ?? false;
  }

  get readOnly() {
    const readOnly =
      this.args.readOnly ?? this.args.group?.args.readOnly ?? false;

    return readOnly && !this.disabled;
  }

  get required() {
    return this.args.required ?? this.args.group?.args.required ?? false;
  }

  get labelPosition() {
    return (
      this.args.labelPosition ?? this.args.group?.args.labelPosition ?? 'right'
    );
  }

  get wrapperClass() {
    const classes = ['cds--radio-button-wrapper'];

    if (this.labelPosition === 'left') {
      classes.push('cds--radio-button-wrapper--label-left');
    }

    return classes.join(' ');
  }

  get checked() {
    if (this.args.checked !== undefined) {
      return this.args.checked;
    }

    if (this.args.group && this.args.group.selectedValue !== undefined) {
      return this.args.group.selectedValue === this.args.value;
    }

    return !!this.args.defaultChecked;
  }

  handleChange = (event: Event) => {
    this.args.group?.setCurrent(this.args.value, this.name, event);
    this.args.onChange?.(this.args.value, this.name, event);
  };

  <template>
    <div
      class="{{this.wrapperClass}}
        {{if (has-block 'decorator') 'cds--radio-button-wrapper--decorator'}}
        {{@className}}"
    >
      <input
        disabled={{this.disabled}}
        readonly={{this.readOnly}}
        ...attributes
        type="radio"
        class="cds--radio-button"
        id={{this.id}}
        value={{@value}}
        required={{this.required}}
        name={{this.name}}
        checked={{this.checked}}
        {{on "change" this.handleChange}}
      />
      <label for={{this.id}} class="cds--radio-button__label">
        <span class="cds--radio-button__appearance"></span>
        {{#if (or (has-block) @labelText)}}
          <span
            class="cds--radio-button__label-text
              {{if @hideLabel 'cds--visually-hidden'}}"
            dir="auto"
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
    </div>
  </template>
}
