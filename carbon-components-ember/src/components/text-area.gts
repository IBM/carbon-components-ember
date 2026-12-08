import Component from '@glimmer/component';
import type Owner from '@ember/owner';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import AILabel from './ai-label.gts';
import { FieldMessage, fieldState } from './-private/field.gts';
import type { WithBoundArgs } from '@glint/template';
import './text-area.scss';
import type {
  FieldValidationArgs,
  FieldHelperArgs,
  FieldLabelArgs,
} from './-private/field.gts';

export interface TextAreaSignature {
  Args: FieldValidationArgs &
    FieldHelperArgs &
    FieldLabelArgs & {
      /**
       * Classes for the wrapper, as Carbon React's `className`. `class` and the
       * other attributes go on the `<textarea>`.
       */
      className?: string;
      id?: string;
      value?: string;
      defaultValue?: string;
      placeholder?: string;
      rows?: number;
      cols?: number;
      disabled?: boolean;
      enableCounter?: boolean;
      maxCount?: number;
      counterMode?: 'character' | 'word';
      light?: boolean;
      /**
       * Called with the `input` event on each change, as Carbon React's
       * `onChange`; the value is `event.target.value`.
       */
      onChange?: (event: Event & { target: HTMLTextAreaElement }) => void;
      onKeyDown?: (event: KeyboardEvent) => void;
    };
  Element: HTMLTextAreaElement;
  Blocks: {
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the field.
     * Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  };
}

export default class TextArea extends Component<TextAreaSignature> {
  @tracked internalValue: string;

  guid = guidFor(this);

  constructor(owner: Owner, args: TextAreaSignature['Args']) {
    super(owner, args);
    this.internalValue = args.defaultValue ?? '';
  }

  get value() {
    return this.args.value ?? this.internalValue;
  }

  get id() {
    return this.args.id ?? `text-area-${this.guid}`;
  }

  get rows() {
    return this.args.rows ?? 4;
  }

  // Carbon React's TextArea leaves disabled and read-only out of it.
  get field() {
    return fieldState(this.id, {
      invalid: this.args.invalid,
      warn: this.args.warn,
    });
  }

  get isInvalid() {
    return this.field.invalid;
  }

  get isWarn() {
    return this.field.warn;
  }

  get isReadOnly() {
    return !!this.args.readOnly && !this.args.disabled;
  }

  // As Carbon React's: the warning, else the helper text. The invalid text
  // is the textarea's error message instead.
  get describedBy() {
    if (this.isInvalid) return undefined;
    if (this.isWarn) return this.field.warnId;
    return this.args.helperText ? this.field.helperId : undefined;
  }

  get wordCount() {
    const trimmed = this.value.trim();
    return trimmed === '' ? 0 : trimmed.split(/\s+/).length;
  }

  get count() {
    return this.args.counterMode === 'word'
      ? this.wordCount
      : this.value.length;
  }

  get showCounter() {
    return !!this.args.enableCounter && this.args.maxCount !== undefined;
  }

  get isOverCountLimit() {
    return this.showCounter && this.count > (this.args.maxCount as number);
  }

  get maxLength() {
    return this.showCounter && this.args.counterMode !== 'word'
      ? this.args.maxCount
      : undefined;
  }

  updateValue = (event: Event) => {
    const value = (event.target as HTMLTextAreaElement).value;
    this.internalValue = value;
    this.args.onChange?.(event as Event & { target: HTMLTextAreaElement });
  };

  handleKeyDown = (event: KeyboardEvent) => {
    this.args.onKeyDown?.(event);
  };

  <template>
    <div class="cds--form-item {{@className}}">
      <div class="cds--text-area__label-wrapper">
        {{#if @labelText}}
          <label
            for={{this.id}}
            class="cds--label
              {{if @hideLabel 'cds--visually-hidden'}}
              {{if @disabled 'cds--label--disabled'}}"
            dir="auto"
          >
            {{~@labelText~}}
          </label>
        {{/if}}
        {{#if this.showCounter}}
          <label
            class="cds--label cds--text-area__label-counter"
            aria-live="polite"
            aria-atomic="true"
          >{{this.count}}/{{@maxCount}}</label>
        {{/if}}
      </div>
      <div
        class="cds--text-area__wrapper
          {{if @cols 'cds--text-area__wrapper--cols'}}
          {{if this.isReadOnly 'cds--text-area__wrapper--readonly'}}
          {{if this.isWarn 'cds--text-area__wrapper--warn'}}
          {{if (has-block 'decorator') 'cds--text-area__wrapper--decorator'}}"
        data-invalid={{if this.isInvalid "true"}}
      >
        {{#if this.isInvalid}}
          <WarningFilled @size="16" @svgClass="cds--text-area__invalid-icon" />
        {{else if this.isWarn}}
          <WarningAltFilled
            @size="16"
            @svgClass="cds--text-area__invalid-icon cds--text-area__invalid-icon--warning"
          />
        {{/if}}
        <textarea
          maxlength={{this.maxLength}}
          aria-describedby={{this.describedBy}}
          aria-errormessage={{if this.isInvalid this.field.invalidId}}
          placeholder={{@placeholder}}
          disabled={{@disabled}}
          cols={{@cols}}
          readonly={{this.isReadOnly}}
          ...attributes
          id={{this.id}}
          class="cds--text-area
            {{if @light 'cds--text-area--light'}}
            {{if this.isInvalid 'cds--text-area--invalid'}}
            {{if this.isWarn 'cds--text-area--warn'}}"
          rows={{this.rows}}
          aria-invalid={{if this.isInvalid "true" "false"}}
          aria-readonly={{if this.isReadOnly "true"}}
          data-invalid={{if this.isInvalid "true"}}
          {{on "input" this.updateValue}}
          {{on "keydown" this.handleKeyDown}}
        >{{this.value}}</textarea>
        {{#if (has-block "decorator")}}
          <div class="cds--text-area__inner-wrapper--decorator">
            {{~yield (component AILabel size="mini") to="decorator"~}}
          </div>
        {{/if}}
        <span
          class="cds--text-area__counter-alert"
          role="alert"
          aria-live="assertive"
          aria-atomic="true"
        >
          {{~#if this.isOverCountLimit}}{{this.count}}/{{@maxCount}}{{/if~}}
        </span>
      </div>
      <FieldMessage
        @field={{this.field}}
        @invalidText={{@invalidText}}
        @warnText={{@warnText}}
        @helperText={{@helperText}}
        @disabled={{@disabled}}
        @role="alert"
      />
    </div>
  </template>
}
