/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import LinkIcon from '../icons/link.ts';
import MaximizeIcon from '../icons/maximize.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import { hidesLines, observeContent } from '../../utils/truncation.ts';
import Card from './card.gts';
import { citationHostname } from './-conversational-search/citation-utils.ts';
import './citation-card.scss';

/** The citation a card callback refers to. */
export interface CitationCardEventDetail {
  /** The card's `index`. */
  index: number;
}

/** What a card asks of the `ConversationalSearchShell` that yields it. */
export interface CitationCardHost {
  selectedCitationIndex?: number;
  requestCitationSelect(index: number): void;
}

export interface CitationCardSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The card's position in the host's list of citations. Callbacks report it.
     * @default 0
     */
    index?: number;
    /** The source URL. With it, the card opens the URL in a new tab. Pass only URLs you've validated. */
    url?: string;
    /**
     * Makes the card a button even when its text fits. Set it when the host has more of the source to show.
     * @default false
     */
    expandable?: boolean;
    /** Footer text. A link card defaults to the URL's hostname. An expandable card shows no text without it. */
    sourceLabel?: string;
    /**
     * Whether this is the selected citation. Set by the shell's `selectedCitationIndex`
     * unless you pass it.
     * @default false
     */
    selected?: boolean;
    /** Called when the link or button gets focus or is clicked. */
    onSelect?: (detail: CitationCardEventDetail) => void;
    /** Called when an expandable card is clicked, before `@onSelect`. */
    onExpand?: (detail: CitationCardEventDetail) => void;
    /** The shell that yielded the card; it marks the selected card and hears its selection. */
    shell?: CitationCardHost;
  };
  Blocks: {
    /** The source title. Use a block element, such as a `div`. */
    title: [];
    /**
     * The cited text, clamped to five lines. Use a block element, such as a
     * `div`. Keep links and buttons out of it, because the card's click target
     * covers it.
     */
    body: [];
  };
}

/**
 * Shows one source for a conversational search answer. With a `@url`, the
 * card is a link. When it's `@expandable`, or its text doesn't fit, it's a
 * button that asks the host to show the full source. Otherwise it's static.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-citation-card`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/conversational-search).
 * Upstream's `title` and `body` slots are blocks, and its events are
 * `@onSelect` and `@onExpand`. Take the card from the shell's `citations`
 * block, which binds the selection.
 *
 * ```gjs
 * <ConversationalSearchShell @citationsOpen={{true}}>
 *   <:citations as |CitationCard|>
 *     <CitationCard @index={{0}} @url="https://carbondesignsystem.com">
 *       <:title>Carbon</:title>
 *       <:body><div>Reusable components.</div></:body>
 *     </CitationCard>
 *   </:citations>
 * </ConversationalSearchShell>
 * ```
 */
export default class CitationCard extends Component<CitationCardSignature> {
  @tracked overflowing = false;

  get index() {
    return this.args.index ?? 0;
  }

  get isSelected() {
    if (this.args.selected !== undefined) {
      return this.args.selected;
    }

    const selected = this.args.shell?.selectedCitationIndex;

    return selected !== undefined && selected === this.index;
  }

  get isExpandable() {
    return !this.args.url && Boolean(this.args.expandable || this.overflowing);
  }

  get isInteractive() {
    return Boolean(this.args.url) || this.isExpandable;
  }

  get linkLabel() {
    const { url, sourceLabel } = this.args;

    return sourceLabel ?? (url ? citationHostname(url) : undefined);
  }

  select = () => {
    const detail = { index: this.index };

    this.args.onSelect?.(detail);
    this.args.shell?.requestCitationSelect(this.index);
  };

  expand = () => {
    this.args.onExpand?.({ index: this.index });
    this.select();
  };

  // The clamped text overflows when its content is taller than its box. The
  // box stops resizing once clamped, so this watches what's in it too, and
  // each check observes the elements in it then, as upstream re-observes its
  // slot's: an image can load in one.
  measure = modifier((text: HTMLElement) => {
    const stops = new Map<Element, () => void>();

    const check = () => {
      for (const [element, stop] of stops) {
        if (element.parentElement !== text) {
          stop();
          stops.delete(element);
        }
      }

      for (const element of text.children) {
        if (!stops.has(element)) {
          stops.set(element, observeResize(element, check));
        }
      }

      const overflowing = hidesLines(text);

      if (overflowing !== this.overflowing) {
        this.overflowing = overflowing;
      }
    };

    const stopText = observeResize(text, check);
    const stopContent = observeContent(text, check);

    return () => {
      stopText();
      stopContent();

      for (const stop of stops.values()) {
        stop();
      }
    };
  });

  // Toggled, not bound: rewriting the class would drop the carousel's.
  stateClasses = modifier(
    (frame: HTMLElement, [interactive, selected]: [boolean, boolean]) => {
      frame.classList.toggle(
        'cds-aichat-citation-card__frame--interactive',
        interactive,
      );
      frame.classList.toggle('cds-aichat-citation-card--selected', selected);
    },
  );

  <template>
    <div
      class="cds-aichat-citation-card__frame"
      {{this.stateClasses this.isInteractive this.isSelected}}
      ...attributes
    >
      <Card class="cds-aichat-citation-card__card">
        <:body>
          <div class="cds-aichat-citation-card__header">
            <div class="cds-aichat-citation-card__title">
              {{~#if @url~}}
                <a
                  class="cds-aichat-citation-card__action"
                  href={{@url}}
                  target="_blank"
                  rel="noopener noreferrer"
                  {{on "focus" this.select}}
                  {{on "click" this.select}}
                >{{yield to="title"}}</a>
              {{~else if this.isExpandable~}}
                <button
                  type="button"
                  class="cds-aichat-citation-card__action"
                  {{on "focus" this.select}}
                  {{on "click" this.expand}}
                >{{yield to="title"}}</button>
              {{~else~}}
                {{yield to="title"}}
              {{~/if~}}
            </div>
            <div class="cds-aichat-citation-card__text" {{this.measure}}>
              {{~yield to="body"~}}
            </div>
          </div>
          <div class="cds-aichat-citation-card__footer">
            {{~#if @url~}}
              <span
                class="cds-aichat-citation-card__label"
              >{{this.linkLabel}}</span>
              <span class="cds-aichat-citation-card__icon"><LinkIcon /></span>
            {{~else if this.isExpandable~}}
              <span
                class="cds-aichat-citation-card__label"
              >{{@sourceLabel}}</span>
              <span class="cds-aichat-citation-card__icon"><MaximizeIcon
                /></span>
            {{~/if~}}
          </div>
        </:body>
      </Card>
    </div>
  </template>
}
