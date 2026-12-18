import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { service } from '@ember/service';
import CheckmarkFilled from '../components/icons/checkmark-filled.ts';
import ErrorFilled from '../components/icons/error-filled.ts';
import { concat } from '@ember/helper';
import style from 'ember-style-modifier';
import { textDefaults } from '../utils/translator.ts';

import type FeatureFlagsService from '../services/feature-flags.ts';

export interface ProgressBarSignature {
  Element: HTMLDivElement;
  Args: {
    /** Defaults to `'active'`. */
    status?: 'active' | 'finished' | 'error' | 'indeterminate';
    /** Defaults to `'big'`. */
    size?: 'small' | 'big';
    /** Defaults to `'default'`. */
    type?: 'default' | 'inline' | 'indented';
    value?: number;
    /** Defaults to `100`. */
    max?: number;
    label?: string;
    helperText?: string;
    /**
     * Whether the label should be visually hidden.
     */
    hideLabel?: boolean;
  };
}

export default class ProgressBar extends Component<ProgressBarSignature> {
  @service('carbon.feature-flags') declare featureFlags: FeatureFlagsService;

  defaultText = textDefaults(this, 'progress-bar', {
    done: 'Done',
    error: 'Error',
    loading: 'Loading',
  });

  get statusText() {
    if (this.isFinished) {
      return this.defaultText('done');
    }

    return this.defaultText(this.isError ? 'error' : 'loading');
  }

  get guid() {
    return guidFor(this);
  }

  get max() {
    return this.args.max ?? 100;
  }

  get isFinished() {
    return this.args.status === 'finished';
  }

  get isError() {
    return this.args.status === 'error';
  }

  /**
   * Matches `@carbon/react`: a bar is indeterminate whenever it has no value
   * and isn't finished/errored. The explicit `'indeterminate'` status is
   * this addon's own way of asking for the same thing.
   */
  get indeterminate() {
    if (this.isFinished || this.isError) {
      return false;
    }

    return (
      this.args.status === 'indeterminate' ||
      this.args.value === undefined ||
      this.args.value === null
    );
  }

  /**
   * The value clamped to `[0, max]`, forced to `0` on error and to `max` once
   * finished - the value reported via `aria-valuenow`.
   */
  get cappedValue() {
    const { max } = this;

    if (this.isError) {
      return 0;
    }

    if (this.isFinished) {
      return max;
    }

    const value = this.args.value;

    if (value === undefined || value === null) {
      return undefined;
    }

    return Math.min(Math.max(value, 0), max);
  }

  get classes() {
    const classes = [
      'cds--progress-bar',
      `cds--progress-bar--${this.args.size ?? 'big'}`,
      `cds--progress-bar--${this.args.type ?? 'default'}`,
    ];

    if (this.indeterminate) {
      classes.push('cds--progress-bar--indeterminate');
    }

    if (this.isFinished) {
      classes.push('cds--progress-bar--finished');
    }

    if (this.isError) {
      classes.push('cds--progress-bar--error');
    }

    return classes.join(' ');
  }

  get barStyle() {
    // An indeterminate bar is driven purely by its CSS animation - an
    // explicit @status='indeterminate' alongside a @value must not also
    // paint a partial fill underneath it.
    if (
      this.isFinished ||
      this.isError ||
      this.indeterminate ||
      this.cappedValue === undefined
    ) {
      return undefined;
    }

    const fraction = this.cappedValue / this.max;

    // v12 sizes the bar instead of scaling it, as Carbon React does.
    return this.featureFlags.enabled('enable-v12-release')
      ? { 'inline-size': `${fraction * 100}%` }
      : { transform: `scaleX(${fraction})` };
  }

  <template>
    <div class={{this.classes}} ...attributes>
      <div
        class="cds--progress-bar__label
          {{if @hideLabel 'cds--visually-hidden'}}"
        id="progress-bar-{{this.guid}}"
      >
        <span class="cds--progress-bar__label-text">
          {{~@label~}}
        </span>
        {{#if this.isFinished}}
          <CheckmarkFilled
            @size={{16}}
            @fill="currentColor"
            @svgClass="cds--progress-bar__status-icon"
          />
        {{/if}}
        {{#if this.isError}}
          <ErrorFilled
            @size={{16}}
            @fill="currentColor"
            @svgClass="cds--progress-bar__status-icon"
          />
        {{/if}}
      </div>
      {{! @carbon/react sets aria-invalid on the progressbar itself, even though ARIA doesn't list it for this role }}
      {{! eslint-disable-next-line ember/template-no-unsupported-role-attributes }}
      <div
        class="cds--progress-bar__track"
        role="progressbar"
        aria-busy={{if (or this.isFinished this.isError) "false" "true"}}
        aria-invalid={{if this.isError "true" "false"}}
        aria-labelledby="progress-bar-{{this.guid}}"
        aria-describedby={{if
          @helperText
          (concat "progress-bar-helper-text-" this.guid)
        }}
        aria-valuemin={{unless this.indeterminate "0"}}
        aria-valuemax={{unless this.indeterminate this.max}}
        aria-valuenow={{unless this.indeterminate this.cappedValue}}
      >
        <div class="cds--progress-bar__bar" {{style this.barStyle}}></div>
      </div>
      {{#if @helperText}}
        <div
          class="cds--progress-bar__helper-text"
          id="progress-bar-helper-text-{{this.guid}}"
        >
          {{~@helperText~}}
          <div
            class="cds--visually-hidden"
            aria-live="polite"
            id="progress-bar-helper-{{this.guid}}"
          >
            {{~this.statusText~}}
          </div>
        </div>
      {{/if}}
    </div>
  </template>
}
