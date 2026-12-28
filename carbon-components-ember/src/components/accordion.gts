import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { tracked } from '@glimmer/tracking';
import { concat } from '@ember/helper';
import { modifier } from 'ember-modifier';
import { followTextDirection } from './-private/text-direction.ts';
import { afterRender } from '../utils/after-render.ts';
import { textDefaults } from '../utils/translator.ts';

import type { WithBoundArgs } from '@glint/template';

export interface AccordionSignature {
  Element: HTMLUListElement | HTMLOListElement;
  Args: {
    /**
     * Disables every item, unless its own `@disabled` says otherwise.
     * @default false
     */
    disabled?: boolean;
    /**
     * Which side the heading's chevron is on, `'start'` or `'end'`.
     * @default 'end'
     */
    align?: 'start' | 'end';
    /**
     * Whether the accordion's text is flush. It does nothing with
     * `@align="start"`.
     * @default false
     */
    isFlush?: boolean;
    /**
     * Whether the accordion is an ordered list (`<ol>`).
     * @default false
     */
    ordered?: boolean;
    /** The accordion's size. Without it, no size class is applied, as in Carbon React. */
    size?: 'sm' | 'md' | 'lg';
  };
  Blocks: {
    default: [AccordionItem: WithBoundArgs<typeof AccordionItem, 'accordion'>];
  };
}

export interface AccordionItemSignature {
  Element: HTMLLIElement;
  Args: {
    accordion: Accordion;
    /** Names the heading's button, as Carbon React's `aria-label`. */
    'aria-label'?: string;
    /**
     * Whether the item is open. Its heading still opens and closes it, until
     * `@open` changes, as in Carbon React.
     */
    open?: boolean;
    /**
     * Called when the heading is clicked, with whether the item is now open
     * and the click, as Carbon React's `onHeadingClick`.
     */
    onHeadingClick?: (state: { isOpen: boolean; event: MouseEvent }) => void;
    /** Disables the item, over the accordion's `@disabled`. */
    disabled?: boolean;
    /**
     * The item's title, as text. Markup goes in the `<:title>` block.
     * @default 'title'
     */
    title?: string;
  };
  Blocks: {
    /** The item's content. */
    default: [];
    /**
     * The title, in place of `@title`, for one with markup such as a tag:
     * Carbon React's `title` takes a node. The content then goes in
     * `<:default>`.
     */
    title: [];
  };
}

class AccordionItem extends Component<AccordionItemSignature> {
  defaultText = textDefaults(this, 'accordion-item', { title: 'title' });

  // What the heading made it, and the `@open` it had then.
  @tracked toggled?: { isOpen: boolean; open: boolean };
  #lastOpen = this.open;

  get itemId() {
    return guidFor(this);
  }

  /**
   * A per-item `@disabled` overrides the accordion-level `@disabled`,
   * matching @carbon/react's `AccordionItem`, whose own `disabled` prop wins
   * over the `Accordion`'s whenever it's a boolean.
   */
  get disabled() {
    return this.args.disabled ?? this.args.accordion.args.disabled ?? false;
  }

  // Unset is closed, as React's default `open = false`.
  get open() {
    return Boolean(this.args.open);
  }

  get title() {
    return this.args.title ?? this.defaultText('title');
  }

  // As Carbon React's state: `@open`, or what the heading made it since
  // `@open` last changed.
  get isOpen() {
    const { open, toggled } = this;

    return toggled && toggled.open === open ? toggled.isOpen : open;
  }

  get isActive() {
    return this.isOpen && !this.disabled;
  }

  toggle = (event: MouseEvent) => {
    const isOpen = !this.isOpen;

    this.toggled = { isOpen, open: this.open };
    this.args.onHeadingClick?.({ isOpen, event });
  };

  // Forgets the heading's state once `@open` changes, as React's effect does,
  // so it can't come back when `@open` changes back.
  syncOpen = modifier((_item: HTMLLIElement, [open]: [open: boolean]) => {
    if (open === this.#lastOpen) {
      return;
    }

    this.#lastOpen = open;
    afterRender(this, () => {
      if (this.toggled && this.toggled.open !== open) {
        this.toggled = undefined;
      }
    });
  });

  <template>
    <li
      class="cds--accordion__item
        {{if this.isActive 'cds--accordion__item--active'}}
        {{if this.disabled 'cds--accordion__item--disabled'}}"
      ...attributes
      {{this.syncOpen this.open}}
    >
      <button
        type="button"
        aria-controls="accordion-item-{{this.itemId}}"
        aria-expanded={{if this.isOpen "true" "false"}}
        aria-label={{@aria-label}}
        class="cds--accordion__heading"
        {{on "click" this.toggle}}
        disabled={{this.disabled}}
      >
        <svg
          focusable="false"
          preserveAspectRatio="xMidYMid meet"
          xmlns="http://www.w3.org/2000/svg"
          fill="currentColor"
          width="16"
          height="16"
          viewBox="0 0 16 16"
          aria-hidden="true"
          class="cds--accordion__arrow"
        >
          <path d="M11 8 6 13 5.3 12.3 9.6 8 5.3 3.7 6 3z"></path>
        </svg>
        <div class="cds--accordion__title" dir="auto" {{followTextDirection}}>
          {{~#if (has-block "title")~}}
            {{yield to="title"}}
          {{~else~}}
            {{this.title}}
          {{~/if~}}
        </div>
      </button>
      <div class="cds--accordion__wrapper">
        <div
          id="accordion-item-{{this.itemId}}"
          class="cds--accordion__content"
        >
          {{~yield~}}
        </div>
      </div>
    </li>
  </template>
}

export default class Accordion extends Component<AccordionSignature> {
  get isFlush() {
    return Boolean(this.args.isFlush) && this.args.align !== 'start';
  }

  <template>
    {{#let (element (if @ordered "ol" "ul")) as |List|~}}
      <List
        class="cds--accordion cds--accordion--{{or @align 'end'}}
          {{if
            @size
            (concat 'cds--accordion--' @size ' cds--layout--size-' @size)
          }}
          {{if this.isFlush 'cds--accordion--flush'}}"
        ...attributes
      >
        {{~yield (component AccordionItem accordion=this)~}}
      </List>
    {{~/let}}
  </template>
}
