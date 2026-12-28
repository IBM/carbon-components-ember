/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Select from './select.gts';
import Button from './button.gts';
import { modifier } from 'ember-modifier';
import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { renderSettled } from '@ember/renderer';
import { waitForPromise } from '@ember/test-waiters';
import { afterRender } from '../utils/after-render.ts';
import captureElement from '../modifiers/capture-element.ts';
import CaretLeft from './icons/caret-left.ts';
import CaretRight from './icons/caret-right.ts';
import { textDefaults } from '../utils/translator.ts';

type TooltipPosition = 'top' | 'right' | 'bottom' | 'left';

const DEFAULT_PAGE_SIZE = 10;

type PaginationText =
  | 'backward-text'
  | 'current-page-range-text'
  | 'forward-text'
  | 'item-range-text'
  | 'item-text'
  | 'items-per-page-text'
  | 'page-range-text'
  | 'page-select-label-text'
  | 'page-text';

interface PaginationTextValues {
  current?: number;
  max?: number;
  min?: number;
  page?: number;
  total?: number;
}

const pages = (total?: number) => `${total} ${total === 1 ? 'page' : 'pages'}`;

// Carbon React's English for the text arguments, and for the functions that
// make text from the numbers they're given.
const ENGLISH: Record<
  PaginationText,
  (values: PaginationTextValues) => string
> = {
  'backward-text': () => 'Previous page',
  'current-page-range-text': ({ current, total }) =>
    `${current} of ${pages(total)}`,
  'forward-text': () => 'Next page',
  'item-range-text': ({ min, max, total }) => `${min}–${max} of ${total} items`,
  'item-text': ({ min, max }) => `${min}–${max} items`,
  'items-per-page-text': () => 'Items per page:',
  'page-range-text': ({ total }) => `of ${pages(total)}`,
  'page-select-label-text': ({ total }) => `Page of ${pages(total)}`,
  'page-text': ({ page }) => `page ${page}`,
};

export interface PaginationPageSize {
  text: string;
  value: number;
}

export interface PaginationChange {
  page: number;
  pageSize: number;
}

export interface PaginationSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The description for the backward icon, also used as its tooltip.
     * @default 'Previous page'
     */
    backwardText?: string;
    /**
     * The tooltip position for the backward button.
     * @default 'top'
     */
    backwardTextTooltipPosition?: TooltipPosition;
    /**
     * `true` if the backward/forward buttons, as well as the page select
     * elements, should be disabled.
     * @default false
     */
    disabled?: boolean;
    /**
     * The description for the forward icon, also used as its tooltip.
     * @default 'Next page'
     */
    forwardText?: string;
    /**
     * The tooltip position for the forward button.
     * @default 'top'
     */
    forwardTextTooltipPosition?: TooltipPosition;
    /** The unique ID of this component instance. */
    id?: string | number;
    /**
     * `true` if the current page should be the last page.
     * @default false
     */
    isLastPage?: boolean;
    /**
     * Shows where the current page is, in a manner of the range of items.
     * Defaults to "1–10 of 100 items".
     */
    itemRangeText?: (min: number, max: number, total: number) => string;
    /**
     * A variant of `itemRangeText`, used if the total number of items is
     * unknown. Defaults to "1–10 items".
     */
    itemText?: (min: number, max: number) => string;
    /**
     * The text indicating the number of items per page.
     * @default 'Items per page:'
     */
    itemsPerPageText?: string;
    /**
     * Called with the new `{ page, pageSize }` when the user changes either.
     */
    onChange?: (data: PaginationChange) => void;
    /**
     * The current page. Follows this argument whenever it changes, and the
     * user's changes in between.
     * @default 1
     */
    page?: number;
    /** `true` if the select box to change the page should be disabled. */
    pageInputDisabled?: boolean;
    /** Accepted as in Carbon React, which doesn't use it. */
    pageNumberText?: string;
    /**
     * The text after the page select. Defaults to "of 10 pages".
     */
    pageRangeText?: (current: number, total: number) => string;
    /**
     * The label for the page select. Defaults to "Page of 10 pages".
     */
    pageSelectLabelText?: (total: number) => string;
    /**
     * The number of items on a page. Follows this argument whenever it
     * changes, and the user's changes in between. Defaults to the first of
     * `@pageSizes`, or `10`.
     */
    pageSize?: number;
    /** `true` if the select box to change the items per page should be disabled. */
    pageSizeInputDisabled?: boolean;
    /**
     * The choices for `@pageSize`. Without them, there is no select for the
     * page size.
     */
    pageSizes?: (number | PaginationPageSize)[];
    /**
     * The text showing the current page when the total is unknown. Defaults to "page 1".
     */
    pageText?: (page: number, pagesUnknown?: boolean) => string;
    /**
     * `true` when the total number of pages is unknown. Hides the page
     * select.
     * @default false
     */
    pagesUnknown?: boolean;
    /**
     * The height of the bar and its selects.
     * @default 'md'
     */
    size?: 'xs' | 'sm' | 'md' | 'lg';
    /** The total number of items. */
    totalItems?: number;
  };
  Blocks: {
    /**
     * Replaces the page select, as Carbon React's `renderPageSelect`. It
     * yields one hash, React's props. A block that renders nothing hides the
     * select, and the range then names the page ("1 of 11 pages"). Its
     * `onSetPage` takes the page to go to.
     */
    renderPageSelect: [
      {
        currentPage: number;
        totalPages: number;
        currentPageSize: number;
        pageSelectLabelText: string;
        onSetPage: (page: number | string) => void;
      },
    ];
  };
}

function resolvePageSize(
  pageSizes: PaginationPageSize[] | undefined,
  pageSize: number | undefined,
) {
  if (!pageSizes) {
    const resolved = pageSize ?? DEFAULT_PAGE_SIZE;

    return resolved > 0 ? resolved : DEFAULT_PAGE_SIZE;
  }

  return pageSize !== undefined &&
    pageSizes.some((size) => size.value === pageSize)
    ? pageSize
    : pageSizes[0]!.value;
}

export default class Pagination extends Component<PaginationSignature> {
  // The user's choice stands until the argument it was made against changes,
  // as React's state does when its effect syncs it to the prop.
  @tracked pageChoice?: number;
  @tracked pageSizeChoice?: number;

  seen?: {
    page: number | undefined;
    pageSize: number | undefined;
    sizes: PaginationPageSize[] | undefined;
    sizesKey: string;
  };

  @tracked customSelectEmpty = false;

  defaultText = textDefaults<PaginationText, PaginationTextValues | undefined>(
    this,
    'pagination',
    (id, values) => ENGLISH[id](values ?? {}),
  );

  get backwardText() {
    return this.args.backwardText || this.defaultText('backward-text');
  }

  get forwardText() {
    return this.args.forwardText || this.defaultText('forward-text');
  }

  get itemsPerPageText() {
    return (
      this.args.itemsPerPageText || this.defaultText('items-per-page-text')
    );
  }

  rangeElement?: HTMLElement;

  backwardButton?: HTMLElement;
  forwardButton?: HTMLElement;

  get guid() {
    return this.args.id !== undefined ? String(this.args.id) : guidFor(this);
  }

  @cached
  get pageSizes(): PaginationPageSize[] | undefined {
    const sizes = this.args.pageSizes;

    if (!sizes?.length) {
      return undefined;
    }

    return sizes.map((size) =>
      typeof size === 'object' ? size : { text: String(size), value: size },
    );
  }

  get page() {
    return this.pageChoice ?? this.args.page ?? 1;
  }

  get pageSize() {
    return resolvePageSize(
      this.pageSizes,
      this.pageSizeChoice ?? this.args.pageSize,
    );
  }

  get totalPages() {
    const { totalItems } = this.args;

    return totalItems ? Math.max(Math.ceil(totalItems / this.pageSize), 1) : 1;
  }

  get pageNumbers() {
    return Array.from({ length: this.totalPages }, (_, i) => i + 1);
  }

  get backDisabled() {
    return !!this.args.disabled || this.page === 1;
  }

  // React's class follows this, which leaves `isLastPage` out.
  get forwardNoIndex() {
    return (
      !!this.args.disabled ||
      (this.page === this.totalPages && !this.args.pagesUnknown)
    );
  }

  get forwardDisabled() {
    return this.forwardNoIndex || !!this.args.isLastPage;
  }

  get pageSelectLabelText() {
    const total = this.totalPages;

    return (
      this.args.pageSelectLabelText ??
      ((t: number) => this.defaultText('page-select-label-text', { total: t }))
    )(total);
  }

  get itemsText() {
    const { totalItems, pagesUnknown } = this.args;
    const { page, pageSize } = this;
    const itemText =
      this.args.itemText ??
      ((min, max) => this.defaultText('item-text', { min, max }));
    const itemRangeText =
      this.args.itemRangeText ??
      ((min, max, total) =>
        this.defaultText('item-range-text', { min, max, total }));

    if (pagesUnknown || !totalItems) {
      return totalItems === 0
        ? itemRangeText(0, 0, 0)
        : itemText(pageSize * (page - 1) + 1, page * pageSize);
    }

    return itemRangeText(
      Math.min(pageSize * (page - 1) + 1, totalItems),
      Math.min(page * pageSize, totalItems),
      totalItems,
    );
  }

  get pageText() {
    return (
      this.args.pageText ??
      ((page: number) => this.defaultText('page-text', { page }))
    )(this.page, this.args.pagesUnknown);
  }

  get pageRangeText() {
    const { page: current, totalPages: total } = this;
    // As in React, a custom page select that renders nothing leaves the
    // range to say which page it is.
    const withPage = this.customSelectEmpty;

    if (this.args.pageRangeText) {
      const text = this.args.pageRangeText(current, total);

      return withPage ? `${current} ${text}` : text;
    }

    return withPage
      ? this.defaultText('current-page-range-text', { current, total })
      : this.defaultText('page-range-text', { current, total });
  }

  setPage(page: number) {
    this.pageChoice = page;
  }

  setPageSize(pageSize: number) {
    this.pageSizeChoice = pageSize;
  }

  // With two pages, the button is disabled until the render.
  focusLater(button: 'backwardButton' | 'forwardButton') {
    void waitForPromise(
      renderSettled().then(() => {
        const element = this[button];

        if (element && !(element as HTMLButtonElement).disabled) {
          element.focus();
        }
      }),
    );
  }

  changePageSize = (event: Event) => {
    const pageSize = Number((event.target as HTMLSelectElement).value);

    this.setPage(1);
    this.setPageSize(pageSize);
    this.args.onChange?.({ page: 1, pageSize });
  };

  changePage = (event: Event) => {
    const page = Number((event.target as HTMLSelectElement).value);
    const { totalItems } = this.args;

    if (page > 0 && totalItems && page <= this.totalPages) {
      this.setPage(page);
      this.args.onChange?.({ page, pageSize: this.pageSize });
    }
  };

  setPageFromCustomSelect = (nextPage: number | string) => {
    if (this.args.disabled || this.args.pageInputDisabled) {
      return;
    }

    const numeric = Number(nextPage);

    if (!Number.isInteger(numeric)) {
      return;
    }

    const page = Math.min(Math.max(numeric, 1), this.totalPages);

    if (page === this.page) {
      return;
    }

    this.setPage(page);
    this.args.onChange?.({ page, pageSize: this.pageSize });
  };

  pageBack = () => {
    const page = this.page - 1;

    this.setPage(page);

    if (page === 1) {
      this.focusLater('forwardButton');
    }

    this.args.onChange?.({ page, pageSize: this.pageSize });
  };

  pageForward = () => {
    const page = this.page + 1;

    this.setPage(page);

    if (page === this.totalPages) {
      this.focusLater('backwardButton');
    }

    this.args.onChange?.({ page, pageSize: this.pageSize });
  };

  // Drops the user's choice once its argument changes, and, as React does,
  // goes back to page 1 and reports it when new `pageSizes` drop the current
  // page size.
  syncArgs = modifier(
    (
      _element: HTMLElement,
      [page, pageSize, sizes]: [
        number | undefined,
        number | undefined,
        PaginationPageSize[] | undefined,
      ],
    ) => {
      const seen = this.seen;
      const sizesKey = JSON.stringify(sizes ?? null);

      this.seen = { page, pageSize, sizes, sizesKey };

      if (!seen) {
        return;
      }

      afterRender(this, () => {
        const shown = resolvePageSize(
          seen.sizes,
          this.pageSizeChoice ?? seen.pageSize,
        );

        if (seen.page !== page) {
          this.pageChoice = undefined;
        }

        if (seen.pageSize !== pageSize) {
          this.pageSizeChoice = undefined;
        }

        if (seen.sizesKey !== sizesKey) {
          this.sizesChanged(shown, sizes);
        }
      });
    },
  );

  sizesChanged(before: number, sizes: PaginationPageSize[] | undefined) {
    // As in Carbon React, no sizes means `@pageSize` or 10 again.
    if (!sizes) {
      this.pageSizeChoice = undefined;

      return;
    }

    const { pageSize: argPageSize } = this.args;
    const page = this.page;
    const hadSize = sizes.some((size) => size.value === before);
    const nextPage = hadSize ? page : 1;
    const nextPageSize = resolvePageSize(sizes, argPageSize ?? before);

    if (!hadSize) {
      this.setPage(nextPage);
    }

    // One that stays is kept too, or the first of the new sizes would show.
    this.setPageSize(nextPageSize);

    const controlled =
      argPageSize !== undefined &&
      sizes.some((size) => size.value === argPageSize);

    if (!controlled && (nextPage !== page || nextPageSize !== before)) {
      this.args.onChange?.({ page: nextPage, pageSize: nextPageSize });
    }
  }

  // Whether the `renderPageSelect` block rendered nothing, which React knows
  // from its function returning null.
  watchCustomSelect = modifier(
    (
      container: HTMLElement,
      [custom, pagesUnknown, page, totalPages, pageSize, labelText]: [
        boolean,
        boolean | undefined,
        number,
        number,
        number,
        string,
      ],
    ) => {
      // Everything the custom select is given can change what it renders.
      void [page, totalPages, pageSize, labelText];
      afterRender(this, () => {
        const range = this.rangeElement;
        let empty = custom && !pagesUnknown && !!range;

        for (
          let node = container.firstChild;
          empty && node && node !== range;
          node = node.nextSibling
        ) {
          if (node.nodeType === Node.ELEMENT_NODE) {
            empty = false;
          } else if (
            node.nodeType === Node.TEXT_NODE &&
            node.textContent?.trim()
          ) {
            empty = false;
          }
        }

        this.customSelectEmpty = empty;
      });
    },
  );

  captureRange = (element: HTMLElement) => {
    this.rangeElement = element;
  };

  captureBackward = (element: HTMLElement) => {
    this.backwardButton = element;
  };

  captureForward = (element: HTMLElement) => {
    this.forwardButton = element;
  };

  <template>
    <div
      class="cds--pagination cds--pagination--{{or @size 'md'}}
        cds--layout--size-{{or @size 'md'}}"
      {{this.syncArgs @page @pageSize this.pageSizes}}
      ...attributes
    >
      <div
        class="cds--pagination__left
          {{unless this.pageSizes 'cds--pagination__left--no-sizer'}}"
      >
        {{#if this.pageSizes}}
          <label
            id="cds-pagination-select-{{this.guid}}-count-label"
            class="cds--pagination__text"
            for="cds-pagination-select-{{this.guid}}"
          >
            {{~this.itemsPerPageText~}}
          </label>
          <Select
            @id="cds-pagination-select-{{this.guid}}"
            @className="cds--select__item-count"
            @labelText=""
            @hideLabel={{true}}
            @noLabel={{true}}
            @inline={{true}}
            @disabled={{or @pageSizeInputDisabled @disabled}}
            @value={{this.pageSize}}
            {{on "change" this.changePageSize}}
            as |SelectItem|
          >
            {{#each this.pageSizes key="@identity" as |size|}}
              <SelectItem @value={{size.value}} @text={{size.text}} />
            {{/each}}
          </Select>
        {{/if}}
        <span class="cds--pagination__text cds--pagination__items-count">
          {{~this.itemsText~}}
        </span>
      </div>
      <div
        class="cds--pagination__right
          {{if
            (if @pagesUnknown false (has-block 'renderPageSelect'))
            'cds--pagination__right--no-content'
          }}"
        {{this.watchCustomSelect
          (has-block "renderPageSelect")
          @pagesUnknown
          this.page
          this.totalPages
          this.pageSize
          this.pageSelectLabelText
        }}
      >
        {{#if @pagesUnknown}}
          <span
            class="cds--pagination__text cds--pagination__page-text cds--pagination__unknown-pages-text"
          >
            {{~this.pageText~}}
          </span>
        {{else}}
          {{#if (has-block "renderPageSelect")}}
            {{yield
              (hash
                currentPage=this.page
                totalPages=this.totalPages
                currentPageSize=this.pageSize
                pageSelectLabelText=this.pageSelectLabelText
                onSetPage=this.setPageFromCustomSelect
              )
              to="renderPageSelect"
            }}
          {{else}}
            <Select
              @id="cds-pagination-select-{{this.guid}}-right"
              @className="cds--select__page-number"
              @labelText={{this.pageSelectLabelText}}
              @inline={{true}}
              @hideLabel={{true}}
              @disabled={{or @pageInputDisabled @disabled}}
              @value={{this.page}}
              {{on "change" this.changePage}}
              as |SelectItem|
            >
              {{#each this.pageNumbers key="@identity" as |number|}}
                <SelectItem @value={{number}} @text="{{number}}" />
              {{/each}}
            </Select>
          {{/if}}
          <span
            class="cds--pagination__text"
            {{captureElement this.captureRange}}
          >
            {{~this.pageRangeText~}}
          </span>
        {{/if}}
        <div class="cds--pagination__control-buttons">
          <Button
            @kind="ghost"
            @hasIconOnly={{true}}
            @iconDescription={{this.backwardText}}
            @tooltipPosition={{or @backwardTextTooltipPosition "top"}}
            @disabled={{this.backDisabled}}
            @renderIcon={{CaretLeft}}
            class="cds--pagination__button cds--pagination__button--backward
              {{if this.backDisabled 'cds--pagination__button--no-index'}}"
            aria-label={{this.backwardText}}
            {{captureElement this.captureBackward}}
            {{on "click" this.pageBack}}
          />
          <Button
            @kind="ghost"
            @hasIconOnly={{true}}
            @iconDescription={{this.forwardText}}
            @tooltipPosition={{or @forwardTextTooltipPosition "top"}}
            @disabled={{this.forwardDisabled}}
            @renderIcon={{CaretRight}}
            class="cds--pagination__button cds--pagination__button--forward
              {{if this.forwardNoIndex 'cds--pagination__button--no-index'}}"
            aria-label={{this.forwardText}}
            {{captureElement this.captureForward}}
            {{on "click" this.pageForward}}
          />
        </div>
      </div>
    </div>
  </template>
}
