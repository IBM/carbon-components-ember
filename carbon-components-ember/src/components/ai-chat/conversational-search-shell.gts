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
import { textDefaults } from '../../utils/translator.ts';
import Carousel from './carousel.gts';
import CitationCard from './citation-card.gts';
import './conversational-search-shell.scss';

import type { CarouselResponse } from '@carbon/utilities/carousel';
import type { WithBoundArgs } from '@glint/template';
import type { CitationCardHost } from './citation-card.gts';

export {
  insertHighlightMarkdown,
  sortCitations,
} from './-conversational-search/citation-utils.ts';
export type {
  CitationRange,
  CitationWithRanges,
} from './-conversational-search/citation-utils.ts';

/** The citation state requested by a toggle activation. */
export interface CitationToggleEventDetail {
  /** Whether the host should show the citations region. */
  open: boolean;
}

/** The citation a host should select. */
export interface CitationsSelectEventDetail {
  /** The citation's index, which the host passes back as `@selectedCitationIndex`. */
  index: number;
}

export interface ConversationalSearchShellSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Host-controlled visibility of the citations region.
     * @default false
     */
    citationsOpen?: boolean;
    /**
     * Show the citation toggle when citations are available.
     * @default false
     */
    showCitationsToggle?: boolean;
    /**
     * Visible text on the citation toggle.
     * @default 'Citations'
     */
    citationsLabel?: string;
    /**
     * Accessible name of the citation toggle.
     * @default 'Toggle citations'
     */
    toggleLabel?: string;
    /**
     * Host-controlled index of the selected citation. The `CitationCard` with
     * this `@index` is marked selected, and the yielded `Carousel` shows its
     * slide. Leave it unset to leave cards and the carousel alone.
     */
    selectedCitationIndex?: number;
    /** Requests a citation state change; set `@citationsOpen` from `open`. */
    onCitationsToggle?: (detail: CitationToggleEventDetail) => void;
    /**
     * Requests a new selected citation when a card is focused or clicked, or
     * the carousel changes slides; set `@selectedCitationIndex` from `index`.
     */
    onCitationsSelect?: (detail: CitationsSelectEventDetail) => void;
  };
  Blocks: {
    /** The answer content, such as Markdown. */
    default: [];
    /** An optional answer error, after the toggle. */
    answerError: [];
    /**
     * Citation content, including loading or error states. Yields a
     * `CitationCard` that reads the selection from the shell and reports its
     * own, and a `Carousel` that shows the selected citation and requests a
     * selection when the slide changes. Each direct child of the carousel is
     * a slide.
     */
    citations: [
      CitationCard: WithBoundArgs<typeof CitationCard, 'shell'>,
      Carousel: WithBoundArgs<typeof Carousel, 'currentIndex' | 'onChange'>,
    ];
  };
}

/**
 * Lays out an answer, a citations toggle, and host-supplied citations.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-conversational-search-shell`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/conversational-search).
 * Upstream's slots are blocks, and its events are `@onCitationsToggle` and
 * `@onCitationsSelect`. The host controls both states: set `@citationsOpen`
 * and `@selectedCitationIndex` from the callbacks.
 *
 * Named blocks can't sit beside other content, so with `:answerError` or
 * `:citations` the answer goes in `:default`.
 *
 * Upstream's citation helpers come from this component's module,
 * `carbon-components-ember/components/ai-chat/conversational-search-shell`:
 * `insertHighlightMarkdown` marks a citation's ranges in the answer's
 * Markdown, and `sortCitations` puts citations without ranges last.
 *
 * ```gjs
 * <ConversationalSearchShell
 *   @citationsOpen={{this.open}}
 *   @showCitationsToggle={{true}}
 *   @onCitationsToggle={{this.setOpen}}
 * >
 *   <Markdown @markdown={{this.answer}} />
 * </ConversationalSearchShell>
 * ```
 */
export default class ConversationalSearchShell
  extends Component<ConversationalSearchShellSignature>
  implements CitationCardHost
{
  citationsId = `cds-aichat-citations-${guidFor(this)}`;

  defaultText = textDefaults(this, 'ai-chat.conversational-search-shell', {
    'citations-label': 'Citations',
    'toggle-label': 'Toggle citations',
  });

  get selectedCitationIndex() {
    return this.args.selectedCitationIndex;
  }

  get citationsLabel() {
    return this.args.citationsLabel ?? this.defaultText('citations-label');
  }

  get toggleLabel() {
    return this.args.toggleLabel ?? this.defaultText('toggle-label');
  }

  get toggleIcon() {
    return this.args.citationsOpen ? ChevronUp : ChevronDown;
  }

  // Asks only for a citation that isn't selected already.
  requestCitationSelect = (index: number) => {
    if (index !== this.args.selectedCitationIndex) {
      this.args.onCitationsSelect?.({ index });
    }
  };

  handleSlideChange = (data: CarouselResponse) => {
    this.requestCitationSelect(data.currentIndex);
  };

  handleToggle = () => {
    this.args.onCitationsToggle?.({ open: !this.args.citationsOpen });
  };

  <template>
    <div class="cds-aichat-conversational-search-shell" ...attributes>
      <div class="cds-aichat-conversational-search-shell__answer">
        {{~yield~}}
        {{~#if @showCitationsToggle~}}
          <div class="cds-aichat-conversational-search-shell__toggle-container">
            <button
              type="button"
              class="cds-aichat-conversational-search-shell__toggle"
              aria-label={{this.toggleLabel}}
              aria-expanded={{if @citationsOpen "true" "false"}}
              aria-controls={{this.citationsId}}
              {{on "click" this.handleToggle}}
            >
              {{! Tag's markup, not Tag: a button takes no div or tooltip button. }}
              <span
                class="cds--tag cds--tag--gray cds--tag--md cds--layout--size-md"
              ><span
                  class="cds--tag__custom-icon"
                  aria-hidden="true"
                ><this.toggleIcon /></span><span
                  class="cds--tag__label"
                >{{this.citationsLabel}}</span></span>
            </button>
          </div>
        {{~/if~}}
      </div>
      {{~yield to="answerError"~}}
      <div
        id={{this.citationsId}}
        class="cds-aichat-conversational-search-shell__citations"
        hidden={{unless @citationsOpen true}}
      >
        {{~yield
          (component CitationCard shell=this)
          (component
            Carousel
            currentIndex=@selectedCitationIndex
            onChange=this.handleSlideChange
          )
          to="citations"
        ~}}
      </div>
    </div>
  </template>
}
