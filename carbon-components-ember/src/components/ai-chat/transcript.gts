/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import ChevronDown from '../icons/chevron-down.ts';
import ChevronUp from '../icons/chevron-up.ts';
import Markdown from './markdown.gts';
import './transcript.scss';
import { textDefaults } from '../../utils/translator.ts';

export interface TranscriptSignature {
  Element: HTMLDivElement;
  Args: {
    /** The transcript, as markdown. */
    text?: string;
    /** Names the transcript, on its toggle and its region. Defaults to `'Transcript'`. */
    label?: string;
    /** The transcript's language code, shown after the label. */
    language?: string;
    /** Starts the toggle's name while the transcript is hidden. Defaults to `'Show'`. */
    showLabel?: string;
    /** Starts the toggle's name while the transcript shows. Defaults to `'Hide'`. */
    hideLabel?: string;
    /** Whether the transcript shows. Without `@onToggle`, whether it starts shown. */
    expanded?: boolean;
    /**
     * Called with the state a click on the toggle asks for. With it,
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

  #initialExpanded = this.args.expanded ?? false;
  @tracked internalExpanded = this.#initialExpanded;

  get expanded() {
    return this.args.onToggle
      ? Boolean(this.args.expanded)
      : this.internalExpanded;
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

    if (this.args.onToggle) {
      this.args.onToggle(next);
    } else {
      this.internalExpanded = next;
    }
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
