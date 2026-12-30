import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { registerDestructor } from '@ember/destroyable';
import { concat } from '@ember/helper';
import { modifier } from 'ember-modifier';
import style from 'ember-style-modifier';
import { followTextDirection } from './-private/text-direction.ts';
import captureElement from '../modifiers/capture-element.ts';
import rightToLeft from '../modifiers/right-to-left.ts';
import SliderThumb from './slider/-thumb.gts';
import SliderTextInput from './slider/-text-input.gts';
import { fieldState } from './-private/field.gts';
import { afterBlur } from '../utils/after-blur.ts';
import { afterRender } from '../utils/after-render.ts';
import { translator } from '../utils/translator.ts';

import type Owner from '@ember/owner';
import type {
  FieldHelperArgs,
  FieldLabelArgs,
  FieldLabelBlocks,
  FieldValidationArgs,
  FieldValidationBlocks,
} from './-private/field.gts';

export type HandlePosition = 'lower' | 'upper';

type Typed = { text: string; invalid?: boolean };

// Since the values or the range last changed: the text typed in each input
// (Carbon React's inputValue), and without @onChange, the values it moved to.
class Edits {
  @tracked lower?: Typed;
  @tracked upper?: Typed;
  @tracked value?: number;
  @tracked valueUpper?: number;
}

/** The messages of a Slider, as Carbon React's. */
export type SliderTranslationId = 'carbon.slider.auto-correct-announcement';

const defaultTranslateWithId = (
  _id: SliderTranslationId,
  { correctedValue = '' }: { correctedValue?: string } = {},
) =>
  `The inputted value "${correctedValue}" was corrected to the nearest allowed digit.`;

export interface SliderSignature {
  Args: FieldValidationArgs &
    Pick<FieldHelperArgs, 'readOnly'> &
    FieldLabelArgs & {
      /**
       * Classes for the wrapper, as Carbon React's `className`. `class` and the
       * other attributes go on the `.cds--slider` track, and the labels and
       * inputs beside it follow a `dir` there.
       */
      className?: string;
      /** Names the text input and, with two handles, the lower handle. */
      ariaLabelInput?: string;
      /** Names the upper text input and handle, with two handles. */
      unstable_ariaLabelInputUpper?: string;
      /**
       * Disables the slider.
       * @default false
       */
      disabled?: boolean;
      /**
       * Formats the minimum and maximum labels, given the value and the label
       * text, and the handle's `aria-valuetext` and tooltip, given the value
       * alone.
       */
      formatLabel?: (value: number, label?: string) => string;
      /**
       * `true` to hide the text inputs. A tooltip on each handle shows its value
       * instead.
       * @default false
       */
      hideTextInput?: boolean;
      /**
       * The `id` that the slider's label and parts derive from. Auto-generated
       * when omitted.
       */
      id?: string;
      /**
       * The text inputs' `type`. `@hideTextInput` hides them whatever it is.
       * @default 'number'
       */
      inputType?: string;
      /** The highest value the slider takes. */
      max: number;
      /** The label beside the maximum value. */
      maxLabel?: string;
      /** The lowest value the slider takes. */
      min: number;
      /** The label beside the minimum value. */
      minLabel?: string;
      /** The `name` of the text input; with two handles, of the lower one. */
      name?: string;
      /** The `name` of the upper text input, with two handles. */
      unstable_nameUpper?: string;
      /**
       * Called when a text input loses focus, with its text and, with two
       * handles, which handle it is for.
       */
      onBlur?: (data: {
        value: string;
        handlePosition?: HandlePosition;
      }) => void;
      /**
       * Called when the value changes, with `value` and, with two handles,
       * `valueUpper`.
       */
      onChange?: (data: { value: number; valueUpper?: number }) => void;
      /**
       * Called with the `keyup` event when a key is released in a text input.
       */
      onInputKeyUp?: (event: KeyboardEvent) => void;
      /**
       * Called when a handle is released, with `value` and, with two handles,
       * `valueUpper`.
       */
      onRelease?: (data: { value: number; valueUpper?: number }) => void;
      /** Whether the text input is required. */
      required?: boolean;
      /**
       * How much the value moves by a step, by dragging or the arrow keys.
       * @default 1
       */
      step?: number;
      /**
       * How many steps Shift plus an arrow key moves the value.
       * @default 4
       */
      stepMultiplier?: number;
      /**
       * Returns the text for each message, what it says when it corrects a
       * value typed in its input, or `undefined` for the app's translation
       * (`carbon.i18n`), else Carbon's English.
       */
      translateWithId?: (
        id: SliderTranslationId,
        args?: { correctedValue?: string },
      ) => string | undefined;
      /** The slider's value; with two handles, the lower one's. */
      value: number;
      /**
       * The upper value. Setting it gives the slider two handles, with `@value`
       * as the lower.
       */
      unstable_valueUpper?: number;
    };
  Element: HTMLDivElement;
  Blocks: FieldLabelBlocks & FieldValidationBlocks;
}

export default class Slider extends Component<SliderSignature> {
  @tracked activeHandle: HandlePosition = 'lower';
  // A value typed in an input that it corrected, and with two handles, which.
  @tracked correctedValue: string | null = null;
  @tracked correctedPosition: HandlePosition | null = null;
  @tracked isRtl = false;
  @tracked containerDirection?: string;

  trackElement?: HTMLElement;
  lowerThumbElement?: HTMLElement;
  upperThumbElement?: HTMLElement;

  constructor(owner: Owner, args: SliderSignature['Args']) {
    super(owner, args);
    registerDestructor(this, () => this.removeDragListeners());
  }

  get guid() {
    return guidFor(this);
  }

  get id() {
    return this.args.id ?? `slider-${this.guid}`;
  }

  get step() {
    return this.args.step ?? 1;
  }

  get stepMultiplier() {
    return this.args.stepMultiplier ?? 4;
  }

  get inputType() {
    return this.args.inputType ?? 'number';
  }

  get twoHandles() {
    return typeof this.args.unstable_valueUpper === 'number';
  }

  // Disabled wins over read-only, as in Carbon React.
  get isReadOnly() {
    return !!this.args.readOnly && !this.args.disabled;
  }

  // Of the values the steps from `@min` reach.
  get decimals() {
    return Math.max(
      ...[this.step, this.args.min].map(
        (value) => (value.toString().split('.')[1] ?? '').length,
      ),
    );
  }

  formatLabel = (value?: number, label?: string) => {
    if (typeof value === 'undefined') {
      return '';
    }

    if (this.args.formatLabel) {
      return this.args.formatLabel(value, label);
    }

    return `${value}${label ?? ''}`;
  };

  roundToStep(value: number) {
    return Number(value.toFixed(this.decimals));
  }

  clampValue(value: number) {
    return Math.min(this.args.max, Math.max(this.args.min, value));
  }

  clamp01(value: number) {
    return Math.min(1, Math.max(0, value));
  }

  percentFor(value?: number) {
    if (typeof value === 'undefined') {
      return 0;
    }

    const range = this.args.max - this.args.min;

    if (range === 0) {
      return 0;
    }

    return this.clamp01((value - this.args.min) / range) * 100;
  }

  get lowerPercent() {
    return this.percentFor(this.value);
  }

  get upperPercent() {
    return this.twoHandles ? this.percentFor(this.valueUpper) : 0;
  }

  get filledTrackTransform() {
    const { isRtl, lowerPercent, upperPercent } = this;

    if (this.twoHandles) {
      const start = isRtl ? 100 - upperPercent : lowerPercent;
      const scale = (upperPercent - lowerPercent) / 100;

      return `translate(${start}%, -50%) scaleX(${scale})`;
    }

    return isRtl
      ? `translate(100%, -50%) scaleX(-${lowerPercent / 100})`
      : `translate(0%, -50%) scaleX(${lowerPercent / 100})`;
  }

  #edits?: { key: string; edits: Edits };

  // As Carbon React, each change of @value, @unstable_valueUpper or the range
  // drops the edits, even back to earlier ones; @onChange coming or going too.
  get edits() {
    const { value, unstable_valueUpper, min, max, onChange } = this.args;
    const key = `${value} ${unstable_valueUpper} ${min} ${max} ${!onChange}`;

    if (this.#edits?.key !== key) {
      // A plain field no template reads, so a render may set it.
      // eslint-disable-next-line ember/no-side-effects
      this.#edits = { key, edits: new Edits() };
    }

    return this.#edits.edits;
  }

  // Without @onChange, @value and @unstable_valueUpper only seed the values
  // (AGENTS.md's Case B), so it still moves, as Carbon React's does.
  get value() {
    return this.args.onChange
      ? this.args.value
      : (this.edits.value ?? this.args.value);
  }

  get valueUpper() {
    return this.args.onChange
      ? this.args.unstable_valueUpper
      : (this.edits.valueUpper ?? this.args.unstable_valueUpper);
  }

  setTyped(handle: HandlePosition, typed?: Typed) {
    if (!typed && !this.edits[handle]) {
      return;
    }

    this.edits[handle] = typed;
  }

  // Disabled or read-only, it's neither invalid nor warning, as in Carbon
  // React. @invalid wins over text left in an input that isn't a number.
  fieldFor(handle: HandlePosition) {
    return fieldState(this.id, {
      disabled: this.args.disabled,
      readOnly: this.args.readOnly,
      invalid: this.args.invalid ?? Boolean(this.edits[handle]?.invalid),
      warn: this.args.warn,
    });
  }

  get lowerField() {
    return this.fieldFor('lower');
  }

  get upperField() {
    return this.fieldFor(this.twoHandles ? 'upper' : 'lower');
  }

  get invalid() {
    return this.lowerField.invalid || this.upperField.invalid;
  }

  get warn() {
    return this.lowerField.warn || this.upperField.warn;
  }

  // An input whose value it corrected warns too, unless it's invalid.
  warnFor(handle: HandlePosition) {
    const field = handle === 'lower' ? this.lowerField : this.upperField;

    return (
      field.warn ||
      (this.correctedPosition === handle &&
        !(this.args.invalid ?? this.edits[handle]?.invalid))
    );
  }

  get lowerWarn() {
    return this.warnFor('lower');
  }

  get upperWarn() {
    return this.warnFor(this.twoHandles ? 'upper' : 'lower');
  }

  get lowerDisplayValue() {
    return this.edits.lower?.text ?? String(this.value ?? '');
  }

  get upperDisplayValue() {
    if (this.twoHandles) {
      return this.edits.upper?.text ?? String(this.valueUpper ?? '');
    }

    return this.lowerDisplayValue;
  }

  get upperInputAriaLabelledby() {
    if (this.args.ariaLabelInput || this.twoHandles) {
      return undefined;
    }

    return `${this.id}-label`;
  }

  // The step nearest to a value, counted from `@min`, or `@max` if that's
  // nearer. Carbon React skips some when the range isn't a multiple of a step.
  nearestStep(value: number) {
    const { min, max } = this.args;
    const step = min + Math.round((value - min) / this.step) * this.step;

    return max - value < Math.abs(value - step)
      ? max
      : this.clampValue(this.roundToStep(step));
  }

  calcValueFromClientX(clientX: number) {
    const { min, max } = this.args;

    if (!this.trackElement) {
      return min;
    }

    const rect = this.trackElement.getBoundingClientRect();
    let width = rect.right - rect.left;

    if (width <= 0) {
      width = 1;
    }

    const offset = this.isRtl ? rect.right - clientX : clientX - rect.left;
    const percent = this.clamp01(offset / width);

    return this.nearestStep(min + percent * (max - min));
  }

  clientXFromEvent(event: MouseEvent | TouchEvent): number | undefined {
    if ('clientX' in event) {
      return event.clientX;
    }

    if ('touches' in event && event.touches[0]) {
      return event.touches[0].clientX;
    }

    if ('changedTouches' in event && event.changedTouches[0]) {
      return event.changedTouches[0].clientX;
    }

    return undefined;
  }

  distanceToHandle(element: HTMLElement | undefined, clientX?: number) {
    if (!element || typeof clientX === 'undefined') {
      return Infinity;
    }

    const rect = element.getBoundingClientRect();

    return Math.abs(rect.left + rect.width / 2 - clientX);
  }

  emitChange(value: number, valueUpper?: number) {
    if (value === this.value && valueUpper === this.valueUpper) {
      return;
    }

    if (this.args.onChange) {
      this.args.onChange({ value, valueUpper });
    } else {
      this.edits.value = value;
      this.edits.valueUpper = valueUpper;
    }
  }

  updateValueForHandle(handle: HandlePosition, value: number) {
    if (this.twoHandles) {
      if (handle === 'lower') {
        const upper = this.valueUpper;
        const next = typeof upper === 'number' && value > upper ? upper : value;

        this.emitChange(next, upper);
      } else {
        const lower = this.value;
        const next = typeof lower === 'number' && value < lower ? lower : value;

        this.emitChange(lower, next);
      }
    } else {
      this.emitChange(value, undefined);
    }
  }

  isValidForHandle(handle: HandlePosition, value: number) {
    const { min, max } = this.args;

    if (value < min || value > max) {
      return false;
    }

    if (this.twoHandles) {
      if (handle === 'lower') {
        return typeof this.valueUpper !== 'number' || value <= this.valueUpper;
      }

      return value >= this.value;
    }

    return true;
  }

  registerTrack = (element: HTMLElement) => {
    this.trackElement = element;
  };

  setRtl = () => {
    this.isRtl = true;
  };

  // A `dir` on the Slider goes on its track; the labels and inputs beside it
  // follow it.
  followTrack = modifier((track: HTMLElement) =>
    afterRender(this, () => {
      const { direction } = getComputedStyle(track);
      const container = track.parentElement;

      if (container && getComputedStyle(container).direction !== direction) {
        this.containerDirection = direction;
      }
    }),
  );

  registerLowerThumb = (element: HTMLElement) => {
    this.lowerThumbElement = element;
  };

  registerUpperThumb = (element: HTMLElement) => {
    this.upperThumbElement = element;
  };

  removeDragListeners() {
    document.removeEventListener('mousemove', this.onDrag);
    document.removeEventListener('touchmove', this.onDrag);
    document.removeEventListener('mouseup', this.onDragStop);
    document.removeEventListener('touchend', this.onDragStop);
    document.removeEventListener('touchcancel', this.onDragStop);
  }

  onDragStart = (event: MouseEvent | TouchEvent) => {
    if (this.args.disabled || this.args.readOnly) {
      return;
    }

    event.preventDefault();

    let handle: HandlePosition = 'lower';

    if (this.twoHandles) {
      if (event.target === this.lowerThumbElement) {
        handle = 'lower';
      } else if (event.target === this.upperThumbElement) {
        handle = 'upper';
      } else {
        const clientX = this.clientXFromEvent(event);
        const distanceLower = this.distanceToHandle(
          this.lowerThumbElement,
          clientX,
        );
        const distanceUpper = this.distanceToHandle(
          this.upperThumbElement,
          clientX,
        );

        handle = distanceLower <= distanceUpper ? 'lower' : 'upper';
      }
    }

    this.activeHandle = handle;
    (handle === 'lower'
      ? this.lowerThumbElement
      : this.upperThumbElement
    )?.focus({ preventScroll: true });

    document.addEventListener('mousemove', this.onDrag);
    document.addEventListener('touchmove', this.onDrag);
    document.addEventListener('mouseup', this.onDragStop);
    document.addEventListener('touchend', this.onDragStop);
    document.addEventListener('touchcancel', this.onDragStop);

    this.onDrag(event);
  };

  onDrag = (event: MouseEvent | TouchEvent) => {
    if (this.args.disabled || this.args.readOnly) {
      return;
    }

    const clientX = this.clientXFromEvent(event);

    if (typeof clientX === 'undefined') {
      return;
    }

    const value = this.calcValueFromClientX(clientX);

    this.setTyped(this.activeHandle);
    this.updateValueForHandle(this.activeHandle, value);
    this.clearCorrection();
  };

  onDragStop = () => {
    this.removeDragListeners();

    if (this.args.disabled || this.args.readOnly) {
      return;
    }

    this.args.onRelease?.({ value: this.value, valueUpper: this.valueUpper });
  };

  t = translator<SliderTranslationId, { correctedValue?: string }>(
    this,
    'slider',
    () => this.args.translateWithId,
    defaultTranslateWithId,
  );

  get correctionMessage() {
    return this.t('carbon.slider.auto-correct-announcement', {
      correctedValue: this.correctedValue ?? '',
    });
  }

  clearCorrection() {
    this.correctedValue = null;
    this.correctedPosition = null;
  }

  onKeyDown = (event: KeyboardEvent) => {
    if (this.args.disabled || this.args.readOnly) {
      return;
    }

    let delta: number;

    if (event.key === 'ArrowDown' || event.key === 'ArrowLeft') {
      delta = -this.step;
    } else if (event.key === 'ArrowUp' || event.key === 'ArrowRight') {
      delta = this.step;
    } else {
      return;
    }

    event.preventDefault();

    if (event.shiftKey) {
      delta *= this.stepMultiplier;
    }

    const handle: HandlePosition = this.twoHandles
      ? this.activeHandle
      : 'lower';
    const current =
      handle === 'upper' ? (this.valueUpper ?? this.args.min) : this.value;
    // As Carbon React, a value between two steps goes to one: up, the one
    // after the nearest, and down, the nearest once it has moved.
    const newValue = this.nearestStep(
      (delta > 0 ? this.nearestStep(current) : current) + delta,
    );

    this.setTyped(handle);
    this.updateValueForHandle(handle, newValue);
    this.clearCorrection();
  };

  onLowerFocus = () => {
    this.activeHandle = 'lower';
  };

  onUpperFocus = () => {
    this.activeHandle = 'upper';
  };

  onInputChange = (handle: HandlePosition, event: Event) => {
    if (this.args.disabled || this.args.readOnly) {
      return;
    }

    const raw = (event.target as HTMLInputElement).value;
    const num = Number.parseFloat(raw);

    // Text that isn't a value for this handle waits as typed until it leaves
    // the input.
    if (Number.isNaN(num) || !this.isValidForHandle(handle, num)) {
      this.setTyped(handle, { text: raw });

      return;
    }

    this.setTyped(handle);
    this.clearCorrection();
    this.updateValueForHandle(handle, this.typedValue(handle, num));
  };

  // As Carbon React, one handle takes any value typed, and two go to a step.
  // One that isn't changed stays, where React's two handles go to a step too.
  typedValue(handle: HandlePosition, value: number) {
    const current = handle === 'upper' ? this.valueUpper : this.value;

    return this.twoHandles && value !== current
      ? this.roundToStep(value)
      : value;
  }

  commitInputValue(handle: HandlePosition, raw: string) {
    const num = Number.parseFloat(raw);

    this.clearCorrection();

    // As Carbon React, text that isn't a number stays, and is invalid. While
    // @invalid is set, React records no validity.
    if (Number.isNaN(num)) {
      this.setTyped(handle, {
        text: raw,
        invalid: this.args.invalid === undefined,
      });

      return;
    }

    this.setTyped(handle);

    let adjusted = this.clampValue(num);

    if (this.twoHandles) {
      if (handle === 'lower' && typeof this.valueUpper === 'number') {
        adjusted = Math.min(adjusted, this.valueUpper);
      }

      if (handle === 'upper') {
        adjusted = Math.max(adjusted, this.value);
      }
    }

    // As Carbon React, which says so when the value is out of bounds, not
    // when it only rounds it to a step.
    if (adjusted !== num) {
      this.correctedValue = String(num);
      this.correctedPosition = this.twoHandles ? handle : null;
    }

    this.updateValueForHandle(handle, this.typedValue(handle, adjusted));
  }

  onInputBlur = (handle: HandlePosition, event: FocusEvent) => {
    const raw = (event.target as HTMLInputElement).value;

    const commit = () => {
      if (!this.args.disabled && !this.args.readOnly) {
        this.commitInputValue(handle, raw);
      }

      this.args.onBlur?.({
        value: raw,
        handlePosition: this.twoHandles ? handle : undefined,
      });
    };

    // A press on the track focuses its handle, then moves it from there.
    if (this.trackElement?.contains(event.relatedTarget as Node | null)) {
      commit();
    } else {
      afterBlur(this, event, commit);
    }
  };

  onInputKeyUp = (event: KeyboardEvent) => this.args.onInputKeyUp?.(event);

  onInputKeyDown = (handle: HandlePosition, event: KeyboardEvent) => {
    if (this.args.disabled || this.args.readOnly) {
      return;
    }

    if (event.key === 'Enter') {
      this.commitInputValue(handle, (event.target as HTMLInputElement).value);
    }
  };

  <template>
    <div class="cds--form-item {{@className}}">
      <label
        for={{unless this.twoHandles this.id}}
        class="cds--label
          {{if @hideLabel 'cds--visually-hidden'}}
          {{if @disabled 'cds--label--disabled'}}"
        id="{{this.id}}-label"
        dir="auto"
        {{followTextDirection}}
      >
        {{~unless (has-block "labelText") @labelText~}}
        {{~yield to="labelText"~}}
      </label>
      <div
        class="cds--slider-container
          {{if this.twoHandles 'cds--slider-container--two-handles'}}
          {{if @disabled 'cds--slider-container--disabled'}}
          {{if this.isReadOnly 'cds--slider-container--readonly'}}
          {{if this.isRtl 'cds--slider-container--rtl'}}"
        dir={{this.containerDirection}}
      >
        {{#if this.twoHandles}}
          <SliderTextInput
            @handle="lower"
            @suffix="lower"
            @dataHandlePosition="lower"
            @id="{{this.id}}-lower-input-for-slider"
            @name={{@name}}
            @value={{this.lowerDisplayValue}}
            @ariaLabel={{@ariaLabelInput}}
            @disabled={{@disabled}}
            @required={{@required}}
            @min={{@min}}
            @max={{@max}}
            @step={{this.step}}
            @readOnly={{this.isReadOnly}}
            @invalid={{this.lowerField.invalid}}
            @warn={{this.lowerWarn}}
            @hideTextInput={{@hideTextInput}}
            @inputType={{this.inputType}}
            @onChange={{this.onInputChange}}
            @onBlur={{this.onInputBlur}}
            @onKeyDown={{this.onInputKeyDown}}
            @onKeyUp={{this.onInputKeyUp}}
          />
        {{/if}}

        <span
          class="cds--slider__range-label"
          dir="auto"
          {{followTextDirection}}
        >{{this.formatLabel @min @minLabel}}</span>

        <div
          class="cds--slider
            {{if @disabled 'cds--slider--disabled'}}
            {{if this.isReadOnly 'cds--slider--readonly'}}"
          role="presentation"
          tabindex="-1"
          data-invalid={{if this.invalid "true"}}
          ...attributes
          {{captureElement this.registerTrack}}
          {{rightToLeft this.setRtl}}
          {{this.followTrack}}
          {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding }}
          {{on "mousedown" this.onDragStart}}
          {{on "touchstart" this.onDragStart}}
          {{on "keydown" this.onKeyDown}}
        >
          <SliderThumb
            @position="lower"
            @twoHandles={{this.twoHandles}}
            @percent={{this.lowerPercent}}
            @id={{unless this.twoHandles this.id}}
            @disabled={{@disabled}}
            @readOnly={{this.isReadOnly}}
            @ariaValueText={{this.formatLabel this.value}}
            @ariaValueMax={{if this.twoHandles this.valueUpper @max}}
            @ariaValueMin={{@min}}
            @ariaValueNow={{this.value}}
            @ariaLabelledby={{unless this.twoHandles (concat this.id "-label")}}
            @ariaLabel={{if this.twoHandles @ariaLabelInput}}
            @icon={{if this.isRtl "upper" "lower"}}
            @iconLabel={{if
              this.isRtl
              @unstable_ariaLabelInputUpper
              @ariaLabelInput
            }}
            @hasTooltip={{@hideTextInput}}
            @tooltip={{this.formatLabel this.value}}
            @onFocus={{this.onLowerFocus}}
            @registerElement={{this.registerLowerThumb}}
          />

          {{#if this.twoHandles}}
            <SliderThumb
              @position="upper"
              @twoHandles={{this.twoHandles}}
              @percent={{this.upperPercent}}
              @disabled={{@disabled}}
              @readOnly={{this.isReadOnly}}
              @ariaValueMax={{@max}}
              @ariaValueMin={{this.value}}
              @ariaValueNow={{this.valueUpper}}
              @ariaLabel={{@unstable_ariaLabelInputUpper}}
              @icon={{if this.isRtl "lower" "upper"}}
              @iconLabel={{if
                this.isRtl
                @ariaLabelInput
                @unstable_ariaLabelInputUpper
              }}
              @hasTooltip={{@hideTextInput}}
              @tooltip={{this.formatLabel this.valueUpper}}
              @onFocus={{this.onUpperFocus}}
              @registerElement={{this.registerUpperThumb}}
            />
          {{/if}}

          <div class="cds--slider__track"></div>
          <div
            class="cds--slider__filled-track"
            {{style transform=this.filledTrackTransform}}
          ></div>
        </div>

        <span
          class="cds--slider__range-label"
          dir="auto"
          {{followTextDirection}}
        >{{this.formatLabel @max @maxLabel}}</span>

        <SliderTextInput
          @handle={{if this.twoHandles "upper" "lower"}}
          @suffix="upper"
          @dataHandlePosition={{if this.twoHandles "upper"}}
          @id="{{this.id}}-{{if this.twoHandles 'upper-'}}input-for-slider"
          @name={{if this.twoHandles @unstable_nameUpper @name}}
          @value={{this.upperDisplayValue}}
          @ariaLabel={{if
            this.twoHandles
            @unstable_ariaLabelInputUpper
            @ariaLabelInput
          }}
          @ariaLabelledby={{this.upperInputAriaLabelledby}}
          @disabled={{@disabled}}
          @required={{@required}}
          @min={{@min}}
          @max={{@max}}
          @step={{this.step}}
          @readOnly={{this.isReadOnly}}
          @invalid={{this.upperField.invalid}}
          @warn={{this.upperWarn}}
          @hideTextInput={{@hideTextInput}}
          @inputType={{this.inputType}}
          @onChange={{this.onInputChange}}
          @onBlur={{this.onInputBlur}}
          @onKeyDown={{this.onInputKeyDown}}
          @onKeyUp={{this.onInputKeyUp}}
        />
      </div>
      {{#if this.invalid}}
        <div
          class="cds--slider__validation-msg cds--slider__validation-msg--invalid cds--form-requirement"
          dir="auto"
          {{followTextDirection}}
        >
          {{~unless (has-block "invalidText") @invalidText~}}
          {{~yield to="invalidText"~}}
        </div>
      {{/if}}
      {{#if this.warn}}
        <div
          class="cds--slider__validation-msg cds--form-requirement"
          dir="auto"
          {{followTextDirection}}
        >
          {{~unless (has-block "warnText") @warnText~}}
          {{~yield to="warnText"~}}
        </div>
      {{/if}}
      {{#if this.correctedValue}}
        <div
          class="cds--slider__status-msg cds--form-requirement"
          role="alert"
          dir="auto"
          {{followTextDirection}}
        >
          {{~this.correctionMessage~}}
        </div>
      {{/if}}
    </div>
  </template>
}
