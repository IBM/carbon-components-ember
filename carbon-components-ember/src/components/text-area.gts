import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { followTextDirection } from './-private/text-direction.ts';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import AILabel from './ai-label.gts';
import { FieldMessage, fieldState } from './-private/field.gts';
import CounterAlert, {
  counterAnnouncement,
} from './-private/counter-alert.gts';
import describedBy from '../modifiers/described-by.ts';
import controlledValue from '../modifiers/controlled-value.ts';
import formReset from '../modifiers/form-reset.ts';
import { translator } from '../utils/translator.ts';
import './text-area.scss';

import type { WithBoundArgs } from '@glint/template';
import type {
  FieldHelperArgs,
  FieldHelperBlocks,
  FieldLabelArgs,
  FieldLabelBlocks,
  FieldValidationArgs,
  FieldValidationBlocks,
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

// Carbon React's idea of a word: a run of letters.
const WORD = /\p{L}+/gu;

function countWords(text: string): number {
  return text.match(WORD)?.length ?? 0;
}

// `text`, which has more words, cut after `count` of them, or before the next
// one when a word follows it, so the two don't join.
function firstWords(text: string, count: number, after: string): string {
  const words = [...text.matchAll(WORD)];
  const last = words[count - 1]!;

  return text.slice(
    0,
    /^\p{L}/u.test(after) ? words[count]!.index : last.index + last[0].length,
  );
}

export interface TextAreaSignature {
  Args: FieldValidationArgs &
    FieldHelperArgs &
    FieldLabelArgs & {
      /**
       * Classes for the wrapper, as Carbon React's `className`. `class` and the
       * other attributes go on the `<textarea>`.
       */
      className?: string;
      /** The `id` of the `<textarea>`. Defaults to a generated one. */
      id?: string;
      /** The value. The field goes back to it unless your `input` listener updates it. */
      value?: string;
      /** The initial value, when it isn't controlled by `@value`. */
      defaultValue?: string;
      /**
       * The number of visible columns, as the `<textarea>`'s `cols` attribute.
       */
      cols?: number;
      /**
       * `true` to disable the `<textarea>`.
       * @default false
       */
      disabled?: boolean;
      /**
       * Shows the count against `@maxCount`.
       * @default false
       */
      enableCounter?: boolean;
      /** The most characters or words, announced as the value nears it. */
      maxCount?: number;
      /**
       * What the counter counts against `@maxCount`: `'character'` or `'word'`,
       * a run of letters. Typing stops at the limit, and a paste is cut to it,
       * or with `'word'` and `@value`, ignored.
       * @default 'character'
       */
      counterMode?: 'character' | 'word';
      /**
       * `true` to use the light version.
       * @deprecated Use `Layer` to place it on a different background.
       */
      light?: boolean;
      /**
       * Returns the text for each message: what the counter says and announces,
       * or `undefined` for the app's translation (`carbon.i18n`), else Carbon's
       * English.
       */
      translateWithId?: (
        id: TextAreaTranslationId,
        args?: CounterTranslationArgs,
      ) => string | undefined;
      /**
       * Set by FluidTextArea, as Carbon React's `FormContext`: the fluid style,
       * with the invalid or warning text inside the field.
       * @internal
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
  } & FieldLabelBlocks &
    FieldValidationBlocks &
    FieldHelperBlocks;
}

export default class TextArea extends Component<TextAreaSignature> {
  #defaultValue = this.args.defaultValue ?? '';

  @tracked internalValue = this.#defaultValue;

  guid = guidFor(this);

  get value() {
    return this.args.value ?? this.internalValue;
  }

  get id() {
    return this.args.id ?? `text-area-${this.guid}`;
  }

  get field() {
    return fieldState(this.id, {
      disabled: this.args.disabled,
      readOnly: this.args.readOnly,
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
    return this.field.readOnly;
  }

  // As Carbon React's: the warning, else the helper text and the counter's
  // limit. The invalid text is the textarea's error message instead.
  describedBy = (hasHelperBlock: boolean) => {
    if (this.isInvalid) {
      return undefined;
    }

    if (this.isWarn && !this.args.isFluid) {
      return this.field.warnId;
    }

    const ids = [
      (hasHelperBlock || this.args.helperText) && !this.args.isFluid
        ? this.field.helperId
        : undefined,
      this.counterDescriptionId,
    ].filter(Boolean);

    return ids.length > 0 ? ids.join(' ') : undefined;
  };

  get count() {
    return this.args.counterMode === 'word'
      ? countWords(this.value)
      : this.value.length;
  }

  get showCounter() {
    return !!this.args.enableCounter && this.args.maxCount !== undefined;
  }

  get counterDescriptionId() {
    return this.showCounter ? `${this.id}-counter-desc` : undefined;
  }

  t = translator<TextAreaTranslationId, CounterTranslationArgs>(
    this,
    'text-area',
    () => this.args.translateWithId,
    defaultTranslateWithId,
  );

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

  // `maxlength` limits characters, and nothing in the browser limits words.
  get maxWords() {
    return this.showCounter && this.args.counterMode === 'word'
      ? this.args.maxCount
      : undefined;
  }

  updateValue = (event: Event) => {
    this.internalValue = (event.target as HTMLTextAreaElement).value;
  };

  reset = () => {
    this.internalValue = this.#defaultValue;

    return this.value;
  };

  stopAtLastWord = (event: KeyboardEvent) => {
    if (
      this.maxWords &&
      this.count >= this.maxWords &&
      (event.key === ' ' || event.key === 'Enter') &&
      !event.isComposing
    ) {
      event.preventDefault();
    }
  };

  cutPaste = (event: ClipboardEvent) => {
    const textarea = event.currentTarget as HTMLTextAreaElement;
    const { value, selectionStart, selectionEnd } = textarea;
    const before = value.slice(0, selectionStart);
    const after = value.slice(selectionEnd);
    const pasted = event.clipboardData?.getData('text') ?? '';

    if (
      this.maxWords === undefined ||
      this.isReadOnly ||
      event.defaultPrevented ||
      countWords(before + pasted + after) <= this.maxWords
    ) {
      return;
    }

    event.preventDefault();

    // A paste right after a letter adds to that word.
    const joined = /\p{L}$/u.test(before) && /^\p{L}/u.test(pasted) ? 1 : 0;
    const room =
      this.maxWords - countWords(before) - countWords(after) + joined;

    // As Carbon React's, a paste over the limit doesn't change a `@value`.
    if (this.args.value !== undefined || room <= 0) {
      return;
    }

    // Deprecated, but the only way to insert text as the user does: undo works,
    // and the browser sends `input`, and `change` on blur.
    document.execCommand('insertText', false, firstWords(pasted, room, after));
  };

  <template>
    <div class="cds--form-item {{@className}}">
      <div class="cds--text-area__label-wrapper">
        {{#if (or (has-block "labelText") @labelText)}}
          <label
            for={{this.id}}
            class="cds--label
              {{if (if @isFluid false @hideLabel) 'cds--visually-hidden'}}
              {{if @disabled 'cds--label--disabled'}}"
            dir="auto"
            {{followTextDirection}}
          >
            {{~unless (has-block "labelText") @labelText~}}
            {{~yield to="labelText"~}}
          </label>
        {{/if}}
        {{#if this.showCounter}}
          <div
            class="cds--label
              {{if @disabled 'cds--label--disabled'}}
              cds--text-area__label-counter"
            dir="auto"
            {{followTextDirection}}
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
          aria-describedby={{this.describedBy (has-block "helperText")}}
          aria-errormessage={{if this.isInvalid this.field.invalidId}}
          rows="4"
          disabled={{@disabled}}
          cols={{@cols}}
          readonly={{this.isReadOnly}}
          placeholder=""
          ...attributes
          {{describedBy (this.describedBy (has-block "helperText"))}}
          id={{this.id}}
          class="cds--text-area
            {{if @light 'cds--text-area--light'}}
            {{if this.isInvalid 'cds--text-area--invalid'}}
            {{if this.isWarn 'cds--text-area--warn'}}"
          aria-invalid={{if this.isInvalid "true" "false"}}
          aria-readonly={{if this.isReadOnly "true"}}
          value={{this.value}}
          {{controlledValue @value}}
          {{formReset this.reset}}
          {{on "input" this.updateValue}}
          {{on "keydown" this.stopAtLastWord}}
          {{on "paste" this.cutPaste}}
        ></textarea>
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
              {{followTextDirection}}
            >{{unless (has-block "invalidText") @invalidText}}{{yield
                to="invalidText"
              }}<WarningFilled
                @size="16"
                @svgClass="cds--text-area__invalid-icon"
              /></div>
          {{else if this.isWarn}}
            <div
              class="cds--form-requirement"
              id={{this.field.warnId}}
              role="alert"
              dir="auto"
              {{followTextDirection}}
            >{{unless (has-block "warnText") @warnText}}{{yield
                to="warnText"
              }}<WarningAltFilled
                @size="16"
                @svgClass="cds--text-area__invalid-icon cds--text-area__invalid-icon--warning"
              /></div>
          {{/if}}
        {{/if}}
      </div>
      {{#unless @isFluid}}
        <FieldMessage
          @field={{this.field}}
          @hasHelper={{or (has-block "helperText") @helperText}}
          @disabled={{@disabled}}
          @role="alert"
        >
          <:invalidText>
            {{~unless (has-block "invalidText") @invalidText~}}
            {{~yield to="invalidText"~}}
          </:invalidText>
          <:warnText>
            {{~unless (has-block "warnText") @warnText~}}
            {{~yield to="warnText"~}}
          </:warnText>
          <:helperText>
            {{~unless (has-block "helperText") @helperText~}}
            {{~yield to="helperText"~}}
          </:helperText>
        </FieldMessage>
      {{/unless}}
    </div>
  </template>
}
