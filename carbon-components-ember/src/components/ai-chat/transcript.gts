/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import ChevronDown from '../icons/chevron-down.ts';
import ChevronUp from '../icons/chevron-up.ts';
import Markdown from './markdown.gts';
import './transcript.scss';
import { textDefaults } from '../../utils/translator.ts';
import { ArgState } from '../../utils/arg-state.ts';

export interface TranscriptSignature {
  Element: HTMLDivElement;
  Args: {
    /** The transcript, as markdown. */
    text?: string;
    /**
     * Names the transcript, on its toggle and its region.
     * @default 'Transcript'
     */
    label?: string;
    /** The transcript's language code, shown after the label. */
    language?: string;
    /**
     * Starts the toggle's name while the transcript is hidden.
     * @default 'Show'
     */
    showLabel?: string;
    /**
     * Starts the toggle's name while the transcript shows.
     * @default 'Hide'
     */
    hideLabel?: string;
    /**
     * Whether the transcript shows. Without `@onToggle`, the toggle changes it too.
     * @default false
     */
    expanded?: boolean;
    /**
     * Called with the state a click on the toggle asks for. With it, a passed
     * `@expanded` is the only source of truth, as upstream's always is.
     */
    onToggle?: (expanded: boolean) => void;
  };
}

/**
 * A transcript for audio or video content, shown and hidden by a toggle.
 *
 * Ember port of `@carbon/ai-chat-components`' `cds-aichat-transcript`.
 * Upstream's is always controlled; without `@onToggle`, this one toggles
 * itself.
 */
export default class Transcript extends Component<TranscriptSignature> {
  defaultText = textDefaults(this, 'ai-chat.transcript', {
    label: 'Transcript',
    'show-label': 'Show',
    'hide-label': 'Hide',
  });

  contentId = `${guidFor(this)}-content`;

  #own = new ArgState(() => this.args.expanded ?? false);

  get isControlled() {
    return Boolean(this.args.onToggle) && this.args.expanded !== undefined;
  }

  get expanded() {
    const own = this.#own.value;

    return this.isControlled ? Boolean(this.args.expanded) : own;
  }

  get label() {
    return this.args.label ?? this.defaultText('label');
  }

  get toggleLabel() {
    const action = this.expanded
      ? (this.args.hideLabel ?? this.defaultText('hide-label'))
      : (this.args.showLabel ?? this.defaultText('show-label'));

    return `${action} ${this.label}`;
  }

  toggle = () => {
    const next = !this.expanded;

    if (!this.isControlled) {
      this.#own.value = next;
    }

    this.args.onToggle?.(next);
  };

  <template>
    <div class="cds-aichat-transcript" ...attributes>
      <button
        class="cds-aichat-transcript__toggle"
        type="button"
        aria-expanded={{if this.expanded "true" "false"}}
        aria-controls={{this.contentId}}
        aria-label={{this.toggleLabel}}
        {{on "click" this.toggle}}
      >
        <span class="cds-aichat-transcript__toggle-label" aria-hidden="true">
          {{this.label}}
          {{#if @language}}
            <span class="cds-aichat-transcript__language">({{@language}})</span>
          {{/if}}
        </span>
        {{#if this.expanded}}<ChevronUp />{{else}}<ChevronDown />{{/if}}
      </button>
      {{#if this.expanded}}
        <div
          id={{this.contentId}}
          class="cds-aichat-transcript__content"
          role="region"
          aria-label={{this.label}}
        >
          <Markdown @markdown={{@text}} />
        </div>
      {{/if}}
    </div>
  </template>
}
