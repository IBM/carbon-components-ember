/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { task, timeout } from 'ember-concurrency';
import { initCarousel } from '@carbon/utilities/carousel';
import Button from '../button.gts';
import ChevronLeft from '../icons/chevron-left.ts';
import ChevronRight from '../icons/chevron-right.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import './carousel.scss';

import type {
  CarouselResponse,
  InitCarousel,
} from '@carbon/utilities/carousel';

export interface CarouselSignature {
  Element: HTMLDivElement;
  Args: {
    /** Tooltip/assistive text for the "next" button. */
    nextBtnText?: string;
    /** Tooltip/assistive text for the "previous" button. */
    previousBtnText?: string;
    /**
     * The view to show, moved to without reporting it through `@onChange`.
     * Leave it out for a carousel the user alone steps through.
     */
    currentIndex?: number;
    /**
     * Called whenever the active view finishes transitioning, and once for the
     * first view when the carousel starts (when it shows, if it mounts hidden),
     * unless `@currentIndex` is set.
     */
    onChange?: (data: CarouselResponse) => void;
  };
  Blocks: {
    /**
     * Each direct child rendered here becomes one carousel view (upstream's
     * unnamed/"body" slot - its own JSDoc calls it `body`, but the actual
     * implementation never names the slot, an upstream doc/code mismatch
     * this port doesn't "fix", matching this addon's own precedent for
     * upstream inconsistencies).
     */
    default: [];
  };
}

/**
 * View-stack carousel for Carbon AI Chat.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-carousel`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/carousel).
 *
 * Unlike the rest of this port, `next()`/`prev()`/the change event/the index
 * readout aren't reimplemented here - they delegate directly to
 * `@carbon/utilities`'s `initCarousel`, the same view-stack engine upstream
 * itself uses (imported via its `@carbon/utilities/carousel` subpath, not
 * the package root, to avoid pulling in the root barrel's unrelated
 * `@internationalized/number`/`temporal-polyfill` re-exports).
 *
 * `initCarousel` wraps the container's children into its own
 * `.carousel__itemsWrapper` on first call (`wrapAllItems()`) - the wrapper
 * is rendered up front here (`class='carousel__itemsWrapper'`, matching the
 * exact class its own no-op guard checks for) so `initCarousel` never
 * reparents a Glimmer-owned node itself; only genuinely upstream-owned
 * elements (the wrapper, the live region) move around after that.
 *
 * Matches upstream's own deliberate 100ms delay before calling
 * `initCarousel` ("temp solution to account for image load time", per its
 * source comment) so multi-line/image-bearing views get an accurate initial
 * height measurement. Unlike upstream, a carousel mounted hidden then waits
 * until it shows, which is also when it reports its first view: hidden
 * views measure 0. Also matches upstream in having no bounds-disabled
 * state for the prev/next buttons - `initCarousel`'s own index clamping
 * makes clicking past either end a no-op.
 *
 * ```gjs
 * import { Carousel } from 'carbon-components-ember/ai-chat';
 *
 * <template>
 *   <Carousel @previousBtnText='Previous' @nextBtnText='Next'>
 *     <div>View 1</div>
 *     <div>View 2</div>
 *   </Carousel>
 * </template>
 * ```
 */
export default class Carousel extends Component<CarouselSignature> {
  @tracked currentIndex = 0;
  @tracked lastIndex = 0;

  carousel?: InitCarousel;

  // Plain fields, read only when the user or a `@currentIndex` change moves
  // the carousel. While a programmatic move steps through slides, their ends
  // fire no `@onChange`; `pendingIndex` holds the end still due for the move.
  private stepping = false;
  private pendingIndex: number | undefined;
  private reducedMotion = false;
  private starting = false;

  // Upstream's own indicator ("N / M") is 1-based; `currentIndex`/
  // `lastIndex` above stay 0-based, matching `CarouselResponse`'s own
  // shape, so the +1 lives only in these display getters.
  get displayCurrentIndex() {
    return this.currentIndex + 1;
  }

  get displayLastIndex() {
    return this.lastIndex + 1;
  }

  handleViewChangeEnd = (data: CarouselResponse) => {
    if (this.stepping) {
      return;
    }

    const pending = this.pendingIndex;

    this.pendingIndex = undefined;

    // Any other end comes from the user, including a swipe while the move's
    // transitionend is still due or never comes.
    if (data.currentIndex === pending) {
      return;
    }

    this.currentIndex = data.currentIndex;

    // initCarousel reports the first slide synchronously.
    if (this.starting && this.args.currentIndex !== undefined) {
      return;
    }

    this.args.onChange?.(data);
  };

  prev = () => {
    // The user's step may land on a pending move's own slide; report it.
    this.pendingIndex = undefined;
    this.carousel?.prev();
  };

  next = () => {
    this.pendingIndex = undefined;
    this.carousel?.next();
  };

  // Steps one slide at a time: prev pops the library's history, so jumping
  // straight to a slide would send a later prev back to where the jump began.
  moveTo(target: number) {
    const carousel = this.carousel;

    if (!carousel) {
      return;
    }

    const index = Math.max(0, Math.min(target, this.lastIndex));
    let current = carousel.getActiveItem().index;

    if (index === current) {
      return;
    }

    this.currentIndex = index;
    this.stepping = true;

    try {
      for (; current < index; current++) {
        carousel.next();
      }

      for (; current > index; current--) {
        carousel.prev();
      }
    } finally {
      this.stepping = false;
    }

    this.pendingIndex = this.reducedMotion ? undefined : index;
  }

  // Moves to `@currentIndex` whenever it changes, once the carousel exists.
  syncIndex = modifier((_element: Element, [index]: [number | undefined]) => {
    if (index !== undefined) {
      this.moveTo(index);
    }
  });

  mountCarousel = task(async (element: HTMLDivElement) => {
    await timeout(100);

    // initCarousel sizes itself from its views once, and hidden ones (in
    // closed citations, say) measure 0, so it waits until they show.
    if (element.getClientRects().length === 0) {
      let stop: (() => void) | undefined;

      try {
        await new Promise<void>((resolve) => {
          stop = observeResize(element, () => {
            if (element.getClientRects().length > 0) {
              resolve();
            }
          });
        });
      } finally {
        stop?.();
      }
    }

    this.reducedMotion = window.matchMedia(
      '(prefers-reduced-motion: reduce)',
    ).matches;
    this.starting = true;
    this.carousel = initCarousel(element, {
      onViewChangeEnd: (data) => this.handleViewChangeEnd(data),
    });
    this.starting = false;
    this.lastIndex = Object.keys(this.carousel.allViews).length - 1;

    if (this.args.currentIndex !== undefined) {
      this.moveTo(this.args.currentIndex);
    }
  });

  // Deliberately takes no named args: `initCarousel` fully owns the DOM it's
  // given once constructed, so re-running this on every arg-identity change
  // (e.g. a fresh `@onChange` closure) would tear down and rebuild the
  // carousel, silently resetting the active view back to index 0.
  // `@onChange` is read from `this.args` inside the closure instead.
  attachCarousel = modifier<{ Element: HTMLDivElement }>((element) => {
    void this.mountCarousel.perform(element);

    return () => {
      void this.mountCarousel.cancelAll();
      this.carousel?.destroyEvents?.();
      this.carousel = undefined;
    };
  });

  <template>
    <div class="cds-aichat-carousel" ...attributes>
      <div {{this.attachCarousel}} {{this.syncIndex @currentIndex}}>
        <div class="carousel__itemsWrapper">{{yield}}</div>
      </div>
      <div class="cds-aichat-carousel__controls">
        <Button
          @kind="ghost"
          @hasIconOnly={{true}}
          @iconDescription={{@previousBtnText}}
          @size="sm"
          @tooltipPosition="bottom"
          @tooltipAlignment="start"
          class="cds-aichat-carousel__previous-btn"
          {{on "click" this.prev}}
        >
          <ChevronLeft @size={{16}} @fill="currentColor" />
        </Button>
        <span class="cds-aichat-carousel__indicator">
          {{~this.displayCurrentIndex}}
          /
          {{this.displayLastIndex~}}
        </span>
        <Button
          @kind="ghost"
          @hasIconOnly={{true}}
          @iconDescription={{@nextBtnText}}
          @size="sm"
          @tooltipPosition="bottom"
          @tooltipAlignment="start"
          class="cds-aichat-carousel__next-btn"
          {{on "click" this.next}}
        >
          <ChevronRight @size={{16}} @fill="currentColor" />
        </Button>
      </div>
    </div>
  </template>
}
