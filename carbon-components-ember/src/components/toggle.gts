/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { followTextDirection } from './-private/text-direction.ts';
import captureElement from '../modifiers/capture-element.ts';
import { textDefaults } from '../utils/translator.ts';

export interface ToggleSignature {
  Element: HTMLButtonElement;
  Args: {
    /**
     * The id of the element that labels the toggle, in place of its own label
     * (`@labelText`), which then leaves out its `for`.
     */
    'aria-labelledby'?: string;
    /**
     * Classes for the wrapper, as Carbon React's `className`. `class` and the
     * other attributes go on the `<button>`.
     */
    className?: string;
    /**
     * Specify whether the toggle should be on by default
     * @default false
     */
    defaultToggled?: boolean;
    /**
     * Whether this control should be disabled
     * @default false
     */
    disabled?: boolean;
    /**
     * If true, the side labels (props.labelA and props.labelB) will be
     * replaced by props.labelText (if passed), so that the toggle doesn't
     * render a top label.
     * @default false
     */
    hideLabel?: boolean;
    /** Provide an id that unique represents the underlying `<button>` */
    id?: string;
    /**
     * Specify the label for the "off" position
     * @default 'Off'
     */
    labelA?: string;
    /**
     * Specify the label for the "on" position
     * @default 'On'
     */
    labelB?: string;
    /**
     * Provide the text that will be read by a screen reader when visiting
     * this control. This should be provided unless 'aria-labelledby' is set
     * instead or you use an external `<label>` element with its "for"
     * attribute set to the toggle's id.
     */
    labelText?: string;
    /**
     * Provide an event listener that is called when the control is toggled
     */
    onToggle?: (checked: boolean) => void;
    /** Whether the toggle should be read-only */
    readOnly?: boolean;
    /**
     * Specify the size of the Toggle. Currently only supports 'sm' or 'md' (default)
     * @default 'md'
     */
    size?: 'sm' | 'md';
    /**
     * Specify whether the control is toggled. When given, it wins over the
     * user's clicks; pair it with `@onToggle` to follow them.
     */
    toggled?: boolean;
  };
}

export default class Toggle extends Component<ToggleSignature> {
  // Read now: a tracked field's initializer only runs when it's first read.
  #initial = this.args.toggled ?? this.args.defaultToggled ?? false;

  // Its state while `@toggled` isn't given, which starts as Carbon React's
  // does.
  @tracked uncontrolled = this.#initial;

  guid = guidFor(this);

  defaultText = textDefaults(this, 'toggle', {
    'label-a': 'Off',
    'label-b': 'On',
  });

  button?: HTMLButtonElement;

  get id() {
    return this.args.id ?? `toggle-${this.guid}`;
  }

  get labelId() {
    return `${this.id}_label`;
  }

  // `??`, as in Carbon React: an empty `@aria-labelledby` stays as it is.
  get labelledBy() {
    return (
      this.args['aria-labelledby'] ??
      (this.args.labelText ? this.labelId : undefined)
    );
  }

  get checked() {
    return this.args.toggled ?? this.uncontrolled;
  }

  get isSm() {
    return this.args.size === 'sm';
  }

  get sideLabel() {
    if (this.args.hideLabel) {
      return this.args.labelText;
    }

    return this.checked
      ? (this.args.labelB ?? this.defaultText('label-b'))
      : (this.args.labelA ?? this.defaultText('label-a'));
  }

  get renderSideLabel() {
    return !(this.args.hideLabel && !this.args.labelText);
  }

  captureButton = (button: HTMLElement) => {
    this.button = button as HTMLButtonElement;
  };

  toggle = () => {
    if (this.args.readOnly) {
      return;
    }

    const checked = !this.checked;

    if (this.args.toggled === undefined) {
      this.uncontrolled = checked;
    }

    this.args.onToggle?.(checked);
  };

  // Unless its label forwards clicks to the button, a click anywhere on the
  // toggle clicks it, unless it's disabled. Carbon React does this only
  // without a label, so its toggle with a label and `aria-labelledby`, whose
  // label has no `for`, ignores the mouse. The button's own clicks, which only
  // the keyboard makes on the hidden button, need nothing more.
  handleWrapperClick = (event: MouseEvent) => {
    const button = this.button;
    const labelForwards = this.args.labelText && !this.args['aria-labelledby'];

    if (labelForwards || !button || event.target === button) {
      return;
    }

    button.click();
    button.focus();
  };

  <template>
    {{! eslint-disable-next-line ember/template-no-invalid-interactive -- without a label, the button is hidden and the toggle is clicked instead, as in Carbon React }}
    <div
      class="cds--toggle
        {{if @disabled 'cds--toggle--disabled'}}
        {{if @readOnly 'cds--toggle--readonly'}}
        {{@className}}"
      {{on "click" this.handleWrapperClick}}
    >
      <button
        aria-labelledby={{this.labelledBy}}
        disabled={{@disabled}}
        ...attributes
        id={{this.id}}
        class="cds--toggle__button"
        role="switch"
        type="button"
        aria-checked={{if this.checked "true" "false"}}
        {{on "click" this.toggle}}
        {{captureElement this.captureButton}}
      ></button>
      {{#let (element (if @labelText "label" "div")) as |Label|}}
        <Label
          id={{this.labelId}}
          for={{unless @aria-labelledby this.id}}
          class="cds--toggle__label"
        >
          {{~#if @labelText~}}
            <span
              class="cds--toggle__label-text
                {{if @hideLabel 'cds--visually-hidden'}}"
              dir="auto"
              {{followTextDirection}}
            >{{@labelText}}</span>
          {{~/if~}}
          <div
            class="cds--toggle__appearance
              {{if this.isSm 'cds--toggle__appearance--sm'}}"
          >
            <div
              class="cds--toggle__switch
                {{if this.checked 'cds--toggle__switch--checked'}}"
            >
              {{~#if (and this.isSm (not @readOnly))~}}
                <svg
                  aria-hidden="true"
                  focusable="false"
                  class="cds--toggle__check"
                  width="6px"
                  height="5px"
                  viewBox="0 0 6 5"
                ><path d="M2.2 2.7L5 0 6 1 2.2 5 0 2.7 1 1.5z" /></svg>
              {{~/if~}}
            </div>
            {{~#if this.renderSideLabel~}}
              <span
                class="cds--toggle__text"
                aria-hidden="true"
                dir="auto"
                {{followTextDirection}}
              >{{this.sideLabel}}</span>
            {{~/if~}}
          </div>
        </Label>
      {{/let}}
    </div>
  </template>
}
