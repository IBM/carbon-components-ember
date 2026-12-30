/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { registerDestructor } from '@ember/destroyable';
import { formatPlainDate } from '@carbon/utilities/date-picker';
import AILabel from './ai-label.gts';
import Calendar from './icons/calendar.ts';
import describedBy from '../modifiers/described-by.ts';
import captureElement from '../modifiers/capture-element.ts';
import formReset from '../modifiers/form-reset.ts';
import { afterBlur } from '../utils/after-blur.ts';
import { afterRender } from '../utils/after-render.ts';
import { textDefaults } from '../utils/translator.ts';

import type Owner from '@ember/owner';
import type { WithBoundArgs } from '@glint/template';
import type { InputType } from '@carbon/utilities/date-picker';
import type {
  FieldHelperArgs,
  FieldHelperBlocks,
  FieldLabelArgs,
  FieldLabelBlocks,
  FieldValidationArgs,
  FieldValidationBlocks,
} from './-private/field.gts';
import type { DatePickerInputSignature } from './date-picker-input.gts';
import type PreviewDatePicker from './preview-date-picker.gts';

export interface PreviewDatePickerInputSignature {
  Element: HTMLInputElement;
  Args: FieldValidationArgs &
    FieldHelperArgs &
    FieldLabelArgs & {
      /**
       * Bound by the `PreviewDatePicker` that yields this input, which reads
       * the dates from it and tells it what the user did. The first input of a
       * picker is the start, and the second one, in a `range` picker, the end.
       */
      picker: PreviewDatePicker;
      /**
       * The id of the `<input>`, which its label points at. Auto-generated when
       * omitted.
       */
      id?: string;
      /**
       * The size of the field.
       * @default 'md'
       */
      size?: DatePickerInputSignature['Args']['size'];
      /**
       * Whether the input is disabled.
       * @default false
       */
      disabled?: boolean;
      /** Classes for the wrapper around the input and its icon. */
      className?: string;
      /**
       * Text to show in the input instead of the date. It's shown even once
       * the user picks another date.
       */
      value?: string;
      /**
       * Names the calendar button.
       * @default 'Open calendar'
       */
      iconDescription?: string;
      /**
       * Called when the calendar button is clicked, before the calendar opens
       * or closes.
       */
      onIconClick?: () => void;
      /**
       * Leaves out the calendar button. A `simple` picker has none.
       * @default false
       */
      hideIcon?: boolean;
      /**
       * Marks the field as required, and its label with an asterisk.
       * @default false
       */
      required?: boolean;
    };
  Blocks: {
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the
     * field. Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  } & FieldLabelBlocks &
    FieldValidationBlocks &
    FieldHelperBlocks;
}

/**
 * The text field of `PreviewDatePicker`, as Carbon React's preview
 * `DatePickerInput`: one for a `simple` or `single` picker, two for a
 * `range` one, start then end. It shows the picker's date, formatted with its
 * `@dateFormat`.
 */
export default class PreviewDatePickerInput extends Component<PreviewDatePickerInputSignature> {
  element?: HTMLInputElement;

  guid = guidFor(this);

  defaultText = textDefaults(this, 'preview-date-picker-input', {
    placeholder: 'mm/dd/yyyy',
    'icon-description': 'Open calendar',
  });

  constructor(owner: Owner, args: PreviewDatePickerInputSignature['Args']) {
    super(owner, args);
    // The picker has read its inputs during this render; register after it.
    afterRender(this, () => {
      args.picker.registerInput(this);
      registerDestructor(this, () => args.picker.unregisterInput(this));
    });
  }

  get id() {
    return this.args.id ?? `preview-date-picker-input-${this.guid}`;
  }

  // The start date's input, or in a range the end date's. A picker has no
  // more.
  get role(): InputType | undefined {
    const { picker } = this.args;
    const index = picker.inputs.indexOf(this);

    if (index === 0) {
      return 'from';
    }

    return index === 1 && picker.datePickerType === 'range' ? 'to' : undefined;
  }

  get value() {
    if (this.args.value) {
      return this.args.value;
    }

    const { startDate, endDate, dateFormat } = this.args.picker.context;
    const date = this.role === 'to' ? endDate : startDate;

    return this.role && date ? formatPlainDate(date, dateFormat) : '';
  }

  get isSingle() {
    return this.args.picker.datePickerType === 'single';
  }

  get isFrom() {
    return this.args.picker.datePickerType === 'range' && this.role === 'from';
  }

  get isTo() {
    return this.args.picker.datePickerType === 'range' && this.role === 'to';
  }

  get isReadOnly() {
    return !!(this.args.readOnly || this.args.picker.readOnly);
  }

  // Without `@allowInput` the date can only be picked.
  get isReadonlyAttribute() {
    return this.isReadOnly || !this.args.picker.allowInput;
  }

  get hideIcon() {
    return this.args.picker.datePickerType === 'simple' || this.args.hideIcon;
  }

  get iconDescription() {
    return this.args.iconDescription ?? this.defaultText('icon-description');
  }

  get isWarn() {
    return !this.args.invalid && this.args.warn;
  }

  showInvalidText = (hasBlock: boolean) =>
    this.args.invalid && (hasBlock || this.args.invalidText);

  showWarnText = (hasBlock: boolean) =>
    !this.args.invalid && this.args.warn && (hasBlock || this.args.warnText);

  showHelperText = (hasBlock: boolean) =>
    !this.args.invalid && !this.args.warn && (hasBlock || this.args.helperText);

  describedBy = (
    blocks: Record<'helperText' | 'invalidText' | 'warnText', boolean>,
  ) => {
    if (this.showInvalidText(blocks.invalidText)) {
      return `${this.id}-error`;
    }

    if (this.showWarnText(blocks.warnText)) {
      return `${this.id}-warn`;
    }

    return this.showHelperText(blocks.helperText)
      ? `${this.id}-helper`
      : undefined;
  };

  setElement = (element: HTMLElement) => {
    this.element = element as HTMLInputElement;
  };

  handleFocus = () => {
    this.args.picker.handleInputFocus(this.role === 'to' ? 'to' : 'from');
  };

  handleBlur = (event: FocusEvent) => {
    const { picker } = this.args;
    const blur = () => picker.handleInputBlur();

    // The picker hears of it before the focus of its other input. A render
    // can be what moves focus anywhere else.
    if (picker.inputs.some(({ element }) => element === event.relatedTarget)) {
      blur();
    } else {
      afterBlur(this, event, blur);
    }
  };

  handleClick = () => {
    this.args.picker.handleInputClick();
  };

  // Typing a date, on blur or Enter. What isn't a date, or is one the picker
  // can't have, gives way to the date again, as does what's typed into an
  // input that is neither the start nor the end.
  handleChange = (event: Event) => {
    const input = event.target as HTMLInputElement;
    const { role } = this;

    if (role && !this.isReadonlyAttribute && !this.args.value) {
      this.args.picker.commitText(role, input.value);
    }

    input.value = this.value;
  };

  reset = () => {
    this.args.picker.resetDates();

    return this.value;
  };

  handleIconClick = () => {
    this.args.onIconClick?.();
    this.args.picker.toggleCalendar();
  };

  <template>
    <div
      class="cds--date-picker-container
        {{if this.isSingle 'cds--date-picker-container--single'}}
        {{if this.isFrom 'cds--date-picker-container--from'}}
        {{if this.isTo 'cds--date-picker-container--to'}}"
    >
      {{#if (or (has-block "labelText") @labelText)}}
        <label
          for={{this.id}}
          class="cds--label
            {{if @hideLabel 'cds--visually-hidden'}}
            {{if @disabled 'cds--label--disabled'}}"
        >
          {{~unless (has-block "labelText") @labelText~}}
          {{~yield to="labelText"~}}
          {{~#if @required~}}
            <span class="cds--label__required">*</span>
          {{~/if~}}
        </label>
      {{/if}}
      <div
        class="cds--date-picker-input__wrapper
          {{@className}}
          {{if
            (has-block 'decorator')
            'cds--date-picker-input__wrapper--decorator'
          }}"
      >
        <span>
          <input
            type="text"
            autocomplete="off"
            placeholder={{this.defaultText "placeholder"}}
            aria-describedby={{this.describedBy
              (hash
                helperText=(has-block "helperText")
                invalidText=(has-block "invalidText")
                warnText=(has-block "warnText")
              )
            }}
            ...attributes
            {{describedBy
              (this.describedBy
                (hash
                  helperText=(has-block "helperText")
                  invalidText=(has-block "invalidText")
                  warnText=(has-block "warnText")
                )
              )
            }}
            id={{this.id}}
            class="cds--date-picker__input
              {{if (eq @size 'sm') 'cds--date-picker__input--sm'}}
              {{if (eq @size 'lg') 'cds--date-picker__input--lg'}}
              {{if @invalid 'cds--date-picker__input--invalid'}}
              {{if this.isWarn 'cds--date-picker__input--warn'}}"
            value={{this.value}}
            disabled={{@disabled}}
            readonly={{this.isReadonlyAttribute}}
            required={{@required}}
            aria-invalid={{if @invalid "true"}}
            {{captureElement this.setElement}}
            {{on "focus" this.handleFocus}}
            {{on "blur" this.handleBlur}}
            {{on "click" this.handleClick}}
            {{formReset this.reset}}
            {{on "change" this.handleChange}}
          />
          {{#if (has-block "decorator")}}
            <div class="cds--date-picker-input-inner-wrapper--decorator">
              {{~yield (component AILabel size="mini") to="decorator"~}}
            </div>
          {{/if}}
          {{#unless this.hideIcon}}
            <button
              type="button"
              class="cds--date-picker__icon"
              disabled={{or @disabled this.isReadOnly}}
              aria-label={{this.iconDescription}}
              tabindex="-1"
              {{on "click" this.handleIconClick}}
            ><Calendar /></button>
          {{/unless}}
        </span>
      </div>
      {{#if (this.showInvalidText (has-block "invalidText"))}}
        <div id="{{this.id}}-error" class="cds--form-requirement">{{unless
            (has-block "invalidText")
            @invalidText
          }}{{yield to="invalidText"}}</div>
      {{/if}}
      {{#if (this.showWarnText (has-block "warnText"))}}
        <div id="{{this.id}}-warn" class="cds--form-requirement">{{unless
            (has-block "warnText")
            @warnText
          }}{{yield to="warnText"}}</div>
      {{/if}}
      {{#if (this.showHelperText (has-block "helperText"))}}
        <div id="{{this.id}}-helper" class="cds--form__helper-text">{{unless
            (has-block "helperText")
            @helperText
          }}{{yield to="helperText"}}</div>
      {{/if}}
    </div>
  </template>
}
