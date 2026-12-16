import Component from '@glimmer/component';
import type Owner from '@ember/owner';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import AILabel from './ai-label.gts';
import { FieldMessage, fieldState } from './-private/field.gts';
import CounterAlert, {
  counterAnnouncement,
} from './-private/counter-alert.gts';
import './text-area.scss';

import type { WithBoundArgs } from '@glint/template';
import type {
  FieldValidationArgs,
  FieldHelperArgs,
  FieldLabelArgs,
} from './-private/field.gts';
import type { CounterTranslationArgs } from './-private/counter-alert.gts';

/** The messages of a TextArea's counter, as Carbon React's. */
export type TextAreaTranslationId =
  | 'carbon.text-area.counter.characters.remaining'
  | 'carbon.text-area.counter.words.remaining'
  | 'carbon.text-area.counter.characters.max-reached'
  | 'carbon.text-area.counter.words.max-reached'
  | 'carbon.text-area.counter.characters.limit'
  | 'carbon.text-area.counter.words.limit';

const defaultTranslateWithId = (
  id: TextAreaTranslationId,
  { count = 0, maxCount = 0 }: Partial<CounterTranslationArgs> = {},
) => {
  switch (id) {
    case 'carbon.text-area.counter.characters.remaining':
      return `${count} ${count === 1 ? 'character' : 'characters'} left.`;
    case 'carbon.text-area.counter.words.remaining':
      return `${count} ${count === 1 ? 'word' : 'words'} left.`;
    case 'carbon.text-area.counter.characters.max-reached':
      return 'Maximum characters reached.';
    case 'carbon.text-area.counter.words.max-reached':
      return 'Maximum words reached.';
    case 'carbon.text-area.counter.characters.limit':
      return `Character limit ${maxCount}`;
    case 'carbon.text-area.counter.words.limit':
      return `Word limit ${maxCount}`;
  }
};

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
      /** Shows the count against `@maxCount`. */
      enableCounter?: boolean;
      /** The most characters or words, announced as the value nears it. */
      maxCount?: number;
      counterMode?: 'character' | 'word';
      light?: boolean;
      /** Returns the text for each message: what the counter says and announces. */
      translateWithId?: (
        id: TextAreaTranslationId,
        args?: CounterTranslationArgs,
      ) => string;
      /**
       * Called with the `input` event on each change, as Carbon React's
       * `onChange`; the value is `event.target.value`.
       */
      onChange?: (event: Event & { target: HTMLTextAreaElement }) => void;
      onKeyDown?: (event: KeyboardEvent) => void;
      /**
       * @internal Set by FluidTextArea, as Carbon React's `FormContext`: the
       * fluid style, with the invalid or warning text inside the field.
       */
      isFluid?: boolean;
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

  // As Carbon React's: the warning, else the helper text and the counter's
  // limit. The invalid text is the textarea's error message instead.
  get describedBy() {
    if (this.isInvalid) return undefined;
    if (this.isWarn && !this.args.isFluid) return this.field.warnId;
    const ids = [
      this.args.helperText && !this.args.isFluid
        ? this.field.helperId
        : undefined,
      this.counterDescriptionId,
    ].filter(Boolean);
    return ids.length > 0 ? ids.join(' ') : undefined;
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

  get counterDescriptionId() {
    return this.showCounter ? `${this.id}-counter-desc` : undefined;
  }

  t(id: TextAreaTranslationId, args: CounterTranslationArgs) {
    return (this.args.translateWithId ?? defaultTranslateWithId)(id, args);
  }

  get counterDescription() {
    const maxCount = this.args.maxCount ?? 0;
    return this.t(
      this.args.counterMode === 'word'
        ? 'carbon.text-area.counter.words.limit'
        : 'carbon.text-area.counter.characters.limit',
      { count: maxCount, maxCount },
    );
  }

  get announcement() {
    return counterAnnouncement(
      this.count,
      this.args.maxCount,
      this.args.counterMode === 'word'
        ? {
            remaining: 'carbon.text-area.counter.words.remaining',
            maxReached: 'carbon.text-area.counter.words.max-reached',
          }
        : {
            remaining: 'carbon.text-area.counter.characters.remaining',
            maxReached: 'carbon.text-area.counter.characters.max-reached',
          },
      (id, args) => this.t(id, args),
    );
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
              {{if (if @isFluid false @hideLabel) 'cds--visually-hidden'}}
              {{if @disabled 'cds--label--disabled'}}"
            dir="auto"
          >
            {{~@labelText~}}
          </label>
        {{/if}}
        {{#if this.showCounter}}
          <div
            class="cds--label
              {{if @disabled 'cds--label--disabled'}}
              cds--text-area__label-counter"
            dir="auto"
            aria-hidden="true"
          >{{this.count}}/{{@maxCount}}</div>
        {{/if}}
      </div>
      {{#if this.showCounter}}
        <span
          id={{this.counterDescriptionId}}
          class="cds--visually-hidden"
        >{{this.counterDescription}}</span>
      {{/if}}
      <div
        class="cds--text-area__wrapper
          {{if @cols 'cds--text-area__wrapper--cols'}}
          {{if this.isReadOnly 'cds--text-area__wrapper--readonly'}}
          {{if this.isWarn 'cds--text-area__wrapper--warn'}}
          {{if (has-block 'decorator') 'cds--text-area__wrapper--decorator'}}"
        data-invalid={{if this.isInvalid "true"}}
      >
        {{#unless @isFluid}}
          {{#if this.isInvalid}}
            <WarningFilled
              @size="16"
              @svgClass="cds--text-area__invalid-icon"
            />
          {{else if this.isWarn}}
            <WarningAltFilled
              @size="16"
              @svgClass="cds--text-area__invalid-icon cds--text-area__invalid-icon--warning"
            />
          {{/if}}
        {{/unless}}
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
        <CounterAlert
          class="cds--text-area__counter-alert"
          @message={{this.announcement}}
          @delay={{if (eq @counterMode "word") 2000 1000}}
        />
        {{#if @isFluid}}
          <hr class="cds--text-area__divider" />
          {{! Fluid, the icon follows the text inside it. }}
          {{#if this.isInvalid}}
            <div
              class="cds--form-requirement"
              id={{this.field.invalidId}}
              role="alert"
              dir="auto"
            >{{@invalidText}}<WarningFilled
                @size="16"
                @svgClass="cds--text-area__invalid-icon"
              /></div>
          {{else if this.isWarn}}
            <div
              class="cds--form-requirement"
              id={{this.field.warnId}}
              role="alert"
              dir="auto"
            >{{@warnText}}<WarningAltFilled
                @size="16"
                @svgClass="cds--text-area__invalid-icon cds--text-area__invalid-icon--warning"
              /></div>
          {{/if}}
        {{/if}}
      </div>
      {{#unless @isFluid}}
        <FieldMessage
          @field={{this.field}}
          @invalidText={{@invalidText}}
          @warnText={{@warnText}}
          @helperText={{@helperText}}
          @disabled={{@disabled}}
          @role="alert"
        />
      {{/unless}}
    </div>
  </template>
}
