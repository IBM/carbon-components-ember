/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import IconButton from './icon-button.gts';
import CaretLeft from './icons/caret-left.ts';
import CaretRight from './icons/caret-right.ts';
import OverflowMenuHorizontal from './icons/overflow-menu-horizontal.ts';
import { maxWidth, mediaQuery } from '../utils/media-query.ts';
import { translator } from '../utils/translator.ts';

import type { TOC } from '@ember/component/template-only';
import type { ButtonSignature } from './button.gts';
import type { IconButtonSignature } from './icon-button.gts';

/** The messages of a PaginationNav, as Carbon React's. */
export type PaginationNavTranslationId =
  | 'carbon.pagination-nav.next'
  | 'carbon.pagination-nav.previous'
  | 'carbon.pagination-nav.item'
  | 'carbon.pagination-nav.active'
  | 'carbon.pagination-nav.of';

const defaultTranslations: Record<PaginationNavTranslationId, string> = {
  'carbon.pagination-nav.next': 'Next',
  'carbon.pagination-nav.previous': 'Previous',
  'carbon.pagination-nav.item': 'Page',
  'carbon.pagination-nav.active': 'Active',
  'carbon.pagination-nav.of': 'of',
};

interface Cuts {
  front: number;
  back: number;
}

function calculateCuts(
  page: number,
  totalItems: number,
  itemsDisplayedOnPage: number,
  splitPoint: number | null = null,
): Cuts {
  if (itemsDisplayedOnPage >= totalItems) {
    return { front: 0, back: 0 };
  }

  const split = splitPoint || Math.ceil(itemsDisplayedOnPage / 2) - 1;
  let frontHidden = page + 1 - split;
  let backHidden = totalItems - page - (itemsDisplayedOnPage - split) + 1;

  if (frontHidden <= 1) {
    backHidden -= frontHidden <= 0 ? Math.abs(frontHidden) + 1 : 0;
    frontHidden = 0;
  }

  if (backHidden <= 1) {
    frontHidden -= backHidden <= 0 ? Math.abs(backHidden) + 1 : 0;
    backHidden = 0;
  }

  return { front: frontHidden, back: backHidden };
}

type Translate = (id: PaginationNavTranslationId) => string;

interface DirectionButtonSignature {
  Element: HTMLLIElement;
  Args: {
    direction: 'forward' | 'backward';
    disabled: boolean;
    label: string;
    onClick: () => void;
    tooltipAlignment: NonNullable<
      PaginationNavSignature['Args']['tooltipAlignment']
    >;
    tooltipPosition: NonNullable<
      PaginationNavSignature['Args']['tooltipPosition']
    >;
  };
}

const DirectionButton: TOC<DirectionButtonSignature> = <template>
  <li class="cds--pagination-nav__list-item" ...attributes>
    <IconButton
      @align={{alignment @tooltipPosition @tooltipAlignment}}
      @disabled={{@disabled}}
      @kind="ghost"
      @label={{@label}}
      {{on "click" @onClick}}
    >
      {{~#if (eq @direction "forward")~}}
        <CaretRight />
      {{~else~}}
        <CaretLeft />
      {{~/if~}}
    </IconButton>
  </li>
</template>;

function alignment(
  position: DirectionButtonSignature['Args']['tooltipPosition'],
  align: DirectionButtonSignature['Args']['tooltipAlignment'],
) {
  return (
    align === 'center' ? position : `${position}-${align}`
  ) as IconButtonSignature['Args']['align'];
}

interface PaginationItemSignature {
  Element: HTMLLIElement;
  Args: {
    page: number;
    isActive?: boolean;
    onClick: () => void;
    translate: Translate;
  };
}

function itemLabel(translate: Translate, isActive?: boolean) {
  const item = translate('carbon.pagination-nav.item');

  return isActive
    ? `${translate('carbon.pagination-nav.active')}, ${item}`
    : item;
}

const PaginationItem: TOC<PaginationItemSignature> = <template>
  <li class="cds--pagination-nav__list-item" ...attributes>
    <button
      type="button"
      class="cds--pagination-nav__page
        {{if @isActive 'cds--pagination-nav__page--active'}}"
      data-page={{@page}}
      aria-current={{if @isActive "page"}}
      {{on "click" @onClick}}
    >
      <span class="cds--pagination-nav__accessibility-label">
        {{~itemLabel @translate @isActive~}}
      </span>
      {{~@page~}}
    </button>
  </li>
</template>;

interface PaginationOverflowSignature {
  Element: HTMLLIElement;
  Args: {
    fromIndex: number;
    count: number;
    onSelect: (index: number) => void;
    disableOverflow?: boolean;
    translate: Translate;
  };
}

// The select has no value of its own, so nothing is bound to it: choosing a
// page jumps to it, and the select is rendered again for the new range.
class PaginationOverflow extends Component<PaginationOverflowSignature> {
  get indexes() {
    const { fromIndex, count } = this.args;

    return Array.from({ length: count }, (_, i) => fromIndex + i);
  }

  get selectLabel() {
    return `Select ${this.args.translate('carbon.pagination-nav.item')} number`;
  }

  handleChange = (event: Event) => {
    this.args.onSelect(Number((event.target as HTMLSelectElement).value));
  };

  jumpToOnly = () => this.args.onSelect(this.args.fromIndex);

  <template>
    {{#if (and @disableOverflow (gt @count 1))}}
      <li class="cds--pagination-nav__list-item" ...attributes>
        <div class="cds--pagination-nav__select">
          <select
            class="cds--pagination-nav__page cds--pagination-nav__page--select"
            aria-label={{this.selectLabel}}
            disabled
          ></select>
          <div class="cds--pagination-nav__select-icon-wrapper">
            <OverflowMenuHorizontal
              @svgClass="cds--pagination-nav__select-icon"
            />
          </div>
        </div>
      </li>
    {{else if (gt @count 1)}}
      <li class="cds--pagination-nav__list-item" ...attributes>
        <div class="cds--pagination-nav__select">
          <select
            class="cds--pagination-nav__page cds--pagination-nav__page--select"
            aria-label={{this.selectLabel}}
            {{on "change" this.handleChange}}
          >
            <option value="" hidden></option>
            {{#each this.indexes key="@identity" as |index|}}
              <option value={{index}} data-page={{plus index 1}}>
                {{~plus index 1~}}
              </option>
            {{/each}}
          </select>
          <div class="cds--pagination-nav__select-icon-wrapper">
            <OverflowMenuHorizontal
              @svgClass="cds--pagination-nav__select-icon"
            />
          </div>
        </div>
      </li>
    {{else if (eq @count 1)}}
      <PaginationItem
        @page={{plus @fromIndex 1}}
        @translate={{@translate}}
        @onClick={{this.jumpToOnly}}
      />
    {{/if}}
  </template>
}

function plus(a: number, b: number) {
  return a + b;
}

export interface PaginationNavSignature {
  Element: HTMLElement;
  Args: {
    /**
     * If true, the '...' pagination overflow will not render page links
     * between the first and last rendered buttons. Set this to true if you
     * are having performance problems with large data sets.
     */
    disableOverflow?: boolean;
    /**
     * The number of items to be shown (minimum of 4 unless `@totalItems` < 4).
     * @default 10
     */
    itemsShown?: number;
    /**
     * Whether the user can loop through the items when reaching the first or last.
     * @default false
     */
    loop?: boolean;
    /**
     * Called with the index of the page the user moves to, as Carbon React's
     * `onChange`.
     */
    onChange?: (page: number) => void;
    /**
     * The index of the current page. The nav follows the user from there, and
     * goes to the new index whenever this changes.
     * @default 0
     */
    page?: number;
    /**
     * The size of the PaginationNav.
     * @default 'lg'
     */
    size?: 'sm' | 'md' | 'lg';
    /**
     * The alignment of the tooltip for the icon-only previous and next
     * buttons.
     * @default 'center'
     */
    tooltipAlignment?: ButtonSignature['Args']['tooltipAlignment'];
    /**
     * The position of the tooltip for the icon-only previous and next
     * buttons.
     * @default 'bottom'
     */
    tooltipPosition?: ButtonSignature['Args']['tooltipPosition'];
    /** The total number of items. */
    totalItems?: number;
    /**
     * Translates the component's strings: it gets Carbon React's message ids,
     * and `undefined` falls back to the app's translations (`carbon.i18n`),
     * else its English defaults.
     */
    translateWithId?: (id: PaginationNavTranslationId) => string | undefined;
  };
}

/**
 * Page links with previous and next buttons, and a select for the pages
 * between them.
 */
export default class PaginationNav extends Component<PaginationNavSignature> {
  #sm = mediaQuery(this, maxWidth('sm'));

  // What the user picked, until `@page` next changes: React keeps `page` in
  // state and takes each new `@page` over it.
  @tracked picked?: { index: number; generation: number };

  // `@page` as last rendered, and how many times it has changed.
  #page: { value?: number; generation: number } = { generation: 0 };

  // The hidden ranges depend on how the page moved, so they're kept between
  // renders instead of derived: they're recalculated when what's shown
  // changes, and moved only when the page would be hidden.
  #memo: {
    key?: string;
    page: number;
    cuts: Cuts;
    picked?: PaginationNav['picked'];
  } = {
    page: 0,
    cuts: { front: 0, back: 0 },
  };

  get totalItems() {
    return this.args.totalItems ?? 0;
  }

  get size() {
    return this.args.size ?? 'lg';
  }

  get loop() {
    return this.args.loop ?? false;
  }

  get currentPage() {
    const page = this.args.page ?? 0;
    const seen = this.#page;

    if (seen.value !== page) {
      seen.value = page;
      seen.generation++;
    }

    const { picked } = this;

    return picked?.generation === seen.generation ? picked.index : page;
  }

  get numberOfPages() {
    const itemsShown = this.args.itemsShown ?? 10;

    switch (this.size) {
      case 'md':
        return itemsShown === 4 ? itemsShown : 5;
      case 'sm':
        return Math.min(Math.max(itemsShown, 4), 7);
      default:
        return 4;
    }
  }

  get itemsDisplayedOnPage() {
    const itemsShown = this.args.itemsShown ?? 10;
    const itemsToBeShown =
      itemsShown >= 4 && !this.#sm.matches ? itemsShown : this.numberOfPages;

    return Math.max(itemsToBeShown, 4);
  }

  pageWouldBeHidden(page: number, cuts: Cuts) {
    const wouldBeHiddenInFront =
      (page >= (this.itemsDisplayedOnPage <= 4 && page > 1 ? 0 : 1) &&
        page <= cuts.front) ||
      page === 0;
    const wouldBeHiddenInBack =
      page >= this.totalItems - cuts.back - 1 && page <= this.totalItems - 2;

    return wouldBeHiddenInFront || wouldBeHiddenInBack;
  }

  get cuts(): Cuts {
    const page = this.currentPage;
    const items = this.itemsDisplayedOnPage;
    const total = this.totalItems;
    const key = `${total}:${this.args.itemsShown ?? 10}:${this.#sm.matches}:${this.size}`;
    const state = this.#memo;
    const { picked } = this;

    if (state.key === undefined) {
      state.key = key;
      state.picked = picked;
      state.cuts = calculateCuts(page, total, items);

      return this.#move(state, page, 0);
    }

    // React renders a pick with whatever its `onChange` changed, before any
    // new `@page`, so the cuts move to it first.
    const fresh = picked === state.picked ? undefined : picked;

    state.picked = picked;

    if (fresh && fresh.index !== state.page) {
      if (state.key === key) {
        this.#move(state, fresh.index, state.page);
      } else {
        state.key = key;
        const shown = state.cuts;

        state.cuts = calculateCuts(fresh.index, total, items);
        this.#move(state, fresh.index, state.page, shown);
      }
    }

    // As React's effects: recalculated around the page last shown, then
    // moved to a new one.
    if (state.key !== key) {
      state.key = key;
      state.cuts = calculateCuts(state.page, total, items);
    }

    if (state.page !== page) {
      return this.#move(state, page, state.page);
    }

    return state.cuts;
  }

  #move(
    state: { page: number; cuts: Cuts },
    page: number,
    previous: number,
    shown = state.cuts,
  ) {
    const items = this.itemsDisplayedOnPage;

    state.page = page;

    if (this.pageWouldBeHidden(page, shown)) {
      state.cuts =
        page - previous > 0
          ? calculateCuts(page, this.totalItems, items, items - 3)
          : calculateCuts(page, this.totalItems, items, items > 4 ? 2 : 1);
    }

    return state.cuts;
  }

  get startOffset() {
    return this.itemsDisplayedOnPage <= 4 && this.currentPage > 1 ? 0 : 1;
  }

  get showFirstPage() {
    return (
      this.itemsDisplayedOnPage >= 5 ||
      (this.itemsDisplayedOnPage <= 4 && this.currentPage <= 1)
    );
  }

  // React slices every page index; only the shown ones are built here.
  get middlePages() {
    const { front, back } = this.cuts;
    const total = this.totalItems;
    const bound = (i: number) =>
      i < 0 ? Math.max(total + i, 0) : Math.min(i, total);
    const start = bound(this.startOffset + front);
    const end = bound(-(1 + back));

    return Array.from(
      { length: Math.max(end - start, 0) },
      (_, i) => start + i,
    );
  }

  get frontOverflow() {
    return { fromIndex: this.startOffset, count: this.cuts.front };
  }

  get backOverflow() {
    const { back } = this.cuts;

    return { fromIndex: this.totalItems - back - 1, count: back };
  }

  get lastIndex() {
    return this.totalItems - 1;
  }

  get backwardDisabled() {
    return !this.loop && this.currentPage === 0;
  }

  get forwardDisabled() {
    return !this.loop && this.currentPage === this.lastIndex;
  }

  get status() {
    return `${this.t('carbon.pagination-nav.item')} ${this.currentPage + 1} ${this.t('carbon.pagination-nav.of')} ${this.totalItems}`;
  }

  t: Translate = translator(
    this,
    'pagination-nav',
    () => this.args.translateWithId,
    defaultTranslations,
  );

  jumpToItem = (index: number) => {
    if (index >= 0 && index < this.totalItems) {
      this.picked = { index, generation: this.#page.generation };
      this.args.onChange?.(index);
    }
  };

  jumpToNext = () => {
    const next = this.currentPage + 1;

    if (next >= this.totalItems) {
      if (this.loop) {
        this.jumpToItem(0);
      }
    } else {
      this.jumpToItem(next);
    }
  };

  jumpToPrevious = () => {
    const previous = this.currentPage - 1;

    if (previous < 0) {
      if (this.loop) {
        this.jumpToItem(this.lastIndex);
      }
    } else {
      this.jumpToItem(previous);
    }
  };

  <template>
    <nav
      class="cds--pagination-nav cds--layout--size-{{this.size}}"
      ...attributes
    >
      <ul class="cds--pagination-nav__list">
        <DirectionButton
          @direction="backward"
          @label={{this.t "carbon.pagination-nav.previous"}}
          @disabled={{this.backwardDisabled}}
          @onClick={{this.jumpToPrevious}}
          @tooltipAlignment={{or @tooltipAlignment "center"}}
          @tooltipPosition={{or @tooltipPosition "bottom"}}
        />
        {{~#if this.showFirstPage~}}
          <PaginationItem
            @page={{1}}
            @translate={{this.t}}
            @isActive={{eq this.currentPage 0}}
            @onClick={{fn this.jumpToItem 0}}
          />
        {{~/if~}}
        <PaginationOverflow
          @fromIndex={{this.frontOverflow.fromIndex}}
          @count={{this.frontOverflow.count}}
          @onSelect={{this.jumpToItem}}
          @disableOverflow={{@disableOverflow}}
          @translate={{this.t}}
        />
        {{~#each this.middlePages key="@identity" as |item|~}}
          <PaginationItem
            @page={{plus item 1}}
            @translate={{this.t}}
            @isActive={{eq this.currentPage item}}
            @onClick={{fn this.jumpToItem item}}
          />
        {{~/each~}}
        <PaginationOverflow
          @fromIndex={{this.backOverflow.fromIndex}}
          @count={{this.backOverflow.count}}
          @onSelect={{this.jumpToItem}}
          @disableOverflow={{@disableOverflow}}
          @translate={{this.t}}
        />
        {{~#if (gt this.totalItems 1)~}}
          <PaginationItem
            @page={{this.totalItems}}
            @translate={{this.t}}
            @isActive={{eq this.currentPage this.lastIndex}}
            @onClick={{fn this.jumpToItem this.lastIndex}}
          />
        {{~/if~}}
        <DirectionButton
          @direction="forward"
          @label={{this.t "carbon.pagination-nav.next"}}
          @disabled={{this.forwardDisabled}}
          @onClick={{this.jumpToNext}}
          @tooltipAlignment={{or @tooltipAlignment "center"}}
          @tooltipPosition={{or @tooltipPosition "bottom"}}
        />
      </ul>
      <div
        aria-live="polite"
        aria-atomic="true"
        class="cds--pagination-nav__accessibility-label"
      >{{this.status}}</div>
    </nav>
  </template>
}
