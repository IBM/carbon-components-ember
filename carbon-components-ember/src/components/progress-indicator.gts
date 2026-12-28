/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { followTextDirection } from './-private/text-direction.ts';
import { afterRender } from '../utils/after-render.ts';
import captureElement from '../modifiers/capture-element.ts';
import watchChildren from '../modifiers/watch-children.ts';
import { inDocumentOrder } from '../utils/roving-focus.ts';
import CheckmarkOutline from './icons/checkmark-outline.ts';
import Warning from './icons/warning.ts';
import CircleDash from './icons/circle-dash.ts';
import Incomplete from './icons/incomplete.ts';
import { translator } from '../utils/translator.ts';

import type Owner from '@ember/owner';
import type { WithBoundArgs } from '@glint/template';

/** The messages of a ProgressStep, as Carbon React's. */
export type ProgressStepTranslationId =
  | 'carbon.progress-step.complete'
  | 'carbon.progress-step.incomplete'
  | 'carbon.progress-step.current'
  | 'carbon.progress-step.invalid';

const defaultTranslations: Record<ProgressStepTranslationId, string> = {
  'carbon.progress-step.complete': 'Complete',
  'carbon.progress-step.incomplete': 'Incomplete',
  'carbon.progress-step.current': 'Current',
  'carbon.progress-step.invalid': 'Invalid',
};

export interface ProgressStepSignature {
  Args: {
    /**
     * Classes for the step's `<li>`, as Carbon React's `className`. `class`
     * and the other attributes go on its `<button>`.
     */
    className?: string;
    /**
     * Provide the label for the ProgressStep
     */
    label: string;
    /**
     * Provide a description for the ProgressStep
     */
    description?: string;
    /**
     * Provide an optional secondary label
     */
    secondaryLabel?: string;
    /**
     * Specify whether the step is invalid
     */
    invalid?: boolean;
    /**
     * Specify whether the step is disabled
     */
    disabled?: boolean;
    /**
     * Specify whether the step has been completed. Only relevant for steps
     * that are not before the current step, since earlier steps are always
     * considered complete.
     */
    complete?: boolean;
    /**
     * Returns the text for each message: the step's state for screen
     * readers, or `undefined` for the app's translation (`carbon.i18n`), else
     * Carbon's English.
     */
    translateWithId?: (id: ProgressStepTranslationId) => string | undefined;
    indicator: ProgressIndicator;
  };
  Element: HTMLButtonElement;
}

class ProgressStep extends Component<ProgressStepSignature> {
  element?: HTMLElement;

  t = translator(
    this,
    'progress-step',
    () => this.args.translateWithId,
    defaultTranslations,
  );

  constructor(owner: Owner, args: ProgressStep['args']) {
    super(owner, args);
    afterRender(this, () => {
      this.args.indicator.registerStep(this);
      registerDestructor(this, () => {
        this.args.indicator.unregisterStep(this);
      });
    });
  }

  get index() {
    return this.args.indicator.steps.indexOf(this);
  }

  setElement = (element: HTMLElement) => {
    this.element = element;
  };

  get isComplete() {
    if (this.index < this.args.indicator.currentIndex) {
      return true;
    }

    return this.args.complete ?? false;
  }

  get isCurrent() {
    return this.index === this.args.indicator.currentIndex && !this.isComplete;
  }

  get isIncomplete() {
    return !this.isComplete && !this.isCurrent;
  }

  get isUnclickable() {
    return !this.args.indicator.args.onChange || this.isCurrent;
  }

  /** Always a string — empty when no `@description` is set, matching @carbon/react's unconditional `<title>{description}</title>` children. */
  get iconTitle() {
    return this.args.description ?? '';
  }

  get message() {
    if (this.args.invalid) {
      return this.t('carbon.progress-step.invalid');
    }

    if (this.isCurrent) {
      return this.t('carbon.progress-step.current');
    }

    if (this.isComplete) {
      return this.t('carbon.progress-step.complete');
    }

    return this.t('carbon.progress-step.incomplete');
  }

  get liClasses() {
    const classes = ['cds--progress-step'];

    if (this.isCurrent) {
      classes.push('cds--progress-step--current');
    }

    if (this.isComplete) {
      classes.push('cds--progress-step--complete');
    }

    if (this.isIncomplete) {
      classes.push('cds--progress-step--incomplete');
    }

    if (this.args.disabled) {
      classes.push('cds--progress-step--disabled');
    }

    return classes.join(' ');
  }

  get buttonClasses() {
    const classes = ['cds--progress-step-button'];

    if (this.isUnclickable) {
      classes.push('cds--progress-step-button--unclickable');
    }

    return classes.join(' ');
  }

  handleClick = () => {
    if (this.args.disabled || this.isCurrent) {
      return;
    }

    this.args.indicator.args.onChange?.(this.index);
  };

  <template>
    <li
      class="{{this.liClasses}} {{@className}}"
      {{captureElement this.setElement}}
    >
      <button
        type="button"
        class={{this.buttonClasses}}
        disabled={{@disabled}}
        aria-disabled={{if @disabled "true"}}
        tabindex={{if @disabled "-1" "0"}}
        title={{@label}}
        {{on "click" this.handleClick}}
        ...attributes
      >
        {{#if @invalid}}
          <Warning
            @size={{16}}
            @svgClass="cds--progress__warning"
            @fill="currentColor"
            @title={{this.iconTitle}}
          />
        {{else if this.isCurrent}}
          <Incomplete
            @size={{16}}
            @fill="currentColor"
            @title={{this.iconTitle}}
          />
        {{else if this.isComplete}}
          <CheckmarkOutline
            @size={{16}}
            @fill="currentColor"
            @title={{this.iconTitle}}
          />
        {{else}}
          <CircleDash
            @size={{16}}
            @fill="currentColor"
            @title={{this.iconTitle}}
          />
        {{/if}}
        <div class="cds--progress-text">
          <span
            class="cds--progress-label"
            dir="auto"
            {{followTextDirection}}
          >{{@label}}</span>
          {{#if @secondaryLabel}}
            <span
              class="cds--progress-optional"
              dir="auto"
              {{followTextDirection}}
            >{{@secondaryLabel}}</span>
          {{/if}}
        </div>
        <span class="cds--assistive-text">{{this.message}}</span>
        <span class="cds--progress-line"></span>
      </button>
    </li>
  </template>
}

export interface ProgressIndicatorSignature {
  Args: {
    /**
     * Optionally specify the current step array index
     * @default 0
     */
    currentIndex?: number;
    /**
     * Optional callback called if a ProgressStep is clicked on. Returns the index of the step.
     */
    onChange?: (index: number) => void;
    /**
     * Specify whether the progress steps should be split equally in size in the div
     */
    spaceEqually?: boolean;
    /**
     * Determines whether or not the ProgressIndicator should be rendered vertically.
     */
    vertical?: boolean;
  };
  Element: HTMLUListElement;
  Blocks: {
    default: [ProgressStep: WithBoundArgs<typeof ProgressStep, 'indicator'>];
  };
}

export default class ProgressIndicator extends Component<ProgressIndicatorSignature> {
  @tracked steps: ProgressStep[] = [];

  get currentIndex() {
    return this.args.currentIndex ?? 0;
  }

  get classes() {
    const classes = ['cds--progress'];

    if (this.args.vertical) {
      classes.push('cds--progress--vertical');
    }

    if (this.args.spaceEqually && !this.args.vertical) {
      classes.push('cds--progress--space-equal');
    }

    return classes.join(' ');
  }

  registerStep(step: ProgressStep) {
    this.steps = inDocumentOrder([...this.steps, step]);
  }

  unregisterStep(step: ProgressStep) {
    this.steps = this.steps.filter((s) => s !== step);
  }

  reorder = () => {
    const steps = inDocumentOrder(this.steps);

    if (steps !== this.steps) {
      this.steps = steps;
    }
  };

  <template>
    <ul class={{this.classes}} {{watchChildren this.reorder}} ...attributes>
      {{~yield (component ProgressStep indicator=this)~}}
    </ul>
  </template>
}
