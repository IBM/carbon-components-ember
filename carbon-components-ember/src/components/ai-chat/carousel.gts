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
import watchChildren from '../../modifiers/watch-children.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import { textDefaults } from '../../utils/translator.ts';
import './carousel.scss';

import type {
  CarouselResponse,
  InitCarousel,
} from '@carbon/utilities/carousel';

export interface CarouselSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Names the next button.
     * @default 'Go to next slide.'
     */
    nextBtnText?: string;
    /**
     * Names the previous button.
     * @default 'Go to previous slide.'
     */
    previousBtnText?: string;
    /**
     * The view to show, moved to without reporting it through `@onChange`. It
     * can be one that renders later.
     * Leave it out for a carousel the user alone steps through.
     */
    currentIndex?: number;
    /**
     * Called whenever the active view finishes transitioning, and once for the
     * first view when the carousel starts (when it shows, if it mounts hidden),
     * unless `@currentIndex` is set. Also called once if views being added,
     * removed or moved change the index shown, or cut a move short.
     */
    onChange?: (data: CarouselResponse) => void;
  };
  Blocks: {
    /** Each direct child is one view of the carousel. */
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
 * makes clicking past either end a no-op. And unlike upstream, it follows
 * views that are added, removed or moved after it starts, keeping the one
 * shown.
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

  // What upstream's chat names them.
  defaultText = textDefaults(this, 'ai-chat.carousel', {
    'next-btn-text': 'Go to next slide.',
    'previous-btn-text': 'Go to previous slide.',
  });

  // Plain fields, read only when the user or a `@currentIndex` change moves
  // the carousel. While a programmatic move steps through slides, their ends
  // fire no `@onChange`; `pendingIndex` holds the end still due for the move.
  private stepping = false;
  private pendingIndex: number | undefined;
  private reducedMotion = false;
  private element: HTMLDivElement | undefined;
  private swipe: AbortController | undefined;
  // The `@currentIndex` last acted on.
  private seenIndex: number | undefined;
  // A view asked for before it rendered.
  private wantedIndex: number | undefined;
  // The index the caller last heard of, or asked for.
  private knownIndex: number | undefined;

  // Upstream's own indicator ("N / M") is 1-based; `currentIndex`/
  // `lastIndex` above stay 0-based, matching `CarouselResponse`'s own
  // shape, so the +1 lives only in these display getters.
  get displayCurrentIndex() {
    return this.currentIndex + 1;
  }

  get displayLastIndex() {
    return this.lastIndex + 1;
  }

  get nextBtnText() {
    return this.args.nextBtnText ?? this.defaultText('next-btn-text');
  }

  get previousBtnText() {
    return this.args.previousBtnText ?? this.defaultText('previous-btn-text');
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

    this.wantedIndex = undefined;
    this.currentIndex = data.currentIndex;
    this.report(data);
  };

  private report(data: CarouselResponse) {
    this.knownIndex = data.currentIndex;
    this.args.onChange?.(data);
  }

  prev = () => {
    // The user's step may land on a pending move's own slide; report it.
    this.pendingIndex = undefined;
    this.wantedIndex = undefined;
    this.carousel?.prev();
  };

  next = () => {
    this.pendingIndex = undefined;
    this.wantedIndex = undefined;
    this.carousel?.next();
  };

  // Steps one slide at a time: prev pops the library's history, so jumping
  // straight to a slide would send a later prev back to where the jump began.
  moveTo(target: number) {
    const carousel = this.carousel;

    if (!carousel) {
      return;
    }

    // Views still to be counted can move the one asked for.
    this.wantedIndex =
      target > this.lastIndex || this.viewsChanged() ? target : undefined;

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
    if (index === this.seenIndex) {
      return;
    }

    this.seenIndex = index;

    if (index === undefined) {
      this.wantedIndex = undefined;
    } else {
      this.knownIndex = index;
      this.moveTo(index);
    }
  });

  // As initCarousel reads them.
  private viewsIn(element: HTMLDivElement) {
    const wrapper = element.querySelector(':scope > .carousel__itemsWrapper');

    return Array.from(wrapper?.children ?? []).filter(
      (view) => view instanceof HTMLElement,
    );
  }

  private viewsChanged() {
    const element = this.element;

    if (!element || !this.carousel) {
      return false;
    }

    const known = Object.values(this.carousel.allViews);
    const views = this.viewsIn(element);

    return (
      views.length !== known.length ||
      views.some((view, index) => view !== known[index])
    );
  }

  // initCarousel reads the views once, so it starts again when they change.
  // One yet to start counts them when it does.
  refresh = () => {
    const { element } = this;

    if (!element || !this.viewsChanged()) {
      return;
    }

    // New ones don't show until they're placed, which waits while it's hidden.
    for (const view of this.viewsIn(element)) {
      view.classList.add('carousel__view');
    }

    void this.mountCarousel.perform(element);
  };

  // destroyEvents() leaves initCarousel's swipe listeners on the element, and
  // adds them again, so they're tied to a signal that removes them.
  private withSwipeSignal<T>(element: HTMLDivElement, run: () => T): T {
    const signal = this.swipe?.signal;
    const listen = element.addEventListener.bind(element);

    element.addEventListener = (
      type: string,
      listener: EventListenerOrEventListenerObject,
      options?: boolean | AddEventListenerOptions,
    ) =>
      listen(type, listener, {
        ...(typeof options === 'boolean' ? { capture: options } : options),
        signal,
      });

    try {
      return run();
    } finally {
      Reflect.deleteProperty(element, 'addEventListener');
    }
  }

  private stopCarousel(element: HTMLDivElement) {
    const carousel = this.carousel;

    if (!carousel) {
      return;
    }

    this.swipe?.abort();
    this.withSwipeSignal(element, () => carousel.destroyEvents?.());
    this.carousel = undefined;
  }

  // initCarousel would size and stack new views a frame late, painting them in
  // a column until then, so a restart does it first: like it, to the smallest
  // view's height and at least 4rem. With views from before, it measures them in
  // place, which keeps the one shown scrolled where it was, and doesn't shrink,
  // as a view can arrive before its content.
  private placeViews(views: HTMLElement[], known: (HTMLElement | null)[]) {
    const wrapper = views[0]?.parentElement;

    if (!wrapper) {
      return;
    }

    if (!views.some((view) => known.includes(view))) {
      wrapper.style.blockSize = '';
    }

    const least = wrapper.style.blockSize
      ? wrapper.offsetHeight
      : 4 * parseFloat(getComputedStyle(document.documentElement).fontSize);
    const heights = views.map(
      (view) => view.scrollHeight + view.offsetHeight - view.clientHeight,
    );

    wrapper.style.blockSize = `${Math.max(least, Math.min(...heights))}px`;

    for (const view of views) {
      view.style.position = 'absolute';
    }
  }

  private startCarousel(element: HTMLDivElement) {
    const previous = this.carousel?.getActiveItem();
    const views = this.viewsIn(element);

    if (this.carousel) {
      this.placeViews(views, Object.values(this.carousel.allViews));
      this.stopCarousel(element);
    }

    let target = this.wantedIndex ?? this.args.currentIndex;

    if (previous?.item) {
      const shown = views.indexOf(previous.item);

      target =
        this.wantedIndex ??
        (shown === -1 ? Math.min(previous.index, views.length - 1) : shown);
    }

    // While the same view stays shown, the new engine writes its announcement
    // into a hidden stand-in, so it isn't read out again.
    const region = element.querySelector(':scope > .carousel__live-region');
    let standIn: HTMLElement | undefined;

    const next = Math.max(0, Math.min(target ?? 0, views.length - 1));

    if (region && views[next] === previous?.item) {
      standIn = document.createElement('div');
      standIn.className = 'carousel__live-region';
      standIn.hidden = true;
      element.prepend(standIn);
    } else {
      region?.remove();
    }

    this.reducedMotion = window.matchMedia(
      '(prefers-reduced-motion: reduce)',
    ).matches;
    // What the engine reports as it starts is dealt with below.
    this.stepping = true;
    this.swipe = new AbortController();
    this.carousel = this.withSwipeSignal(element, () =>
      initCarousel(element, {
        onViewChangeEnd: (data) => this.handleViewChangeEnd(data),
      }),
    );
    this.stepping = false;
    this.currentIndex = 0;
    this.lastIndex = views.length - 1;

    if (target !== undefined) {
      this.moveTo(target);
    }

    standIn?.remove();

    // Stepping back to the view shown marks those passed to animate.
    for (const view of views) {
      view.classList.remove(
        'carousel__view-recycle-in',
        'carousel__view-recycle-out',
      );
    }

    const { index } = this.carousel.getActiveItem();

    // This start moved there, so a transition ending on it isn't news.
    this.pendingIndex = this.reducedMotion ? undefined : index;

    if (
      views.length &&
      this.wantedIndex === undefined &&
      index !== this.knownIndex
    ) {
      // As the engine would, having stepped there from the first view.
      this.report({
        currentIndex: index,
        lastIndex: this.lastIndex,
        totalViews: views.length,
        historyStack: views
          .slice(0, index + 1)
          .map((elem, id) => ({ id, elem }))
          .reverse(),
      });
    }
  }

  mountCarousel = task(
    { restartable: true },
    async (element: HTMLDivElement) => {
      if (!this.carousel) {
        await timeout(100);
      }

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

      this.startCarousel(element);
    },
  );

  // Deliberately takes no named args: re-running it on every arg-identity
  // change (e.g. a fresh `@onChange` closure) would rebuild the carousel.
  // `@onChange` is read from `this.args` inside the closure instead.
  attachCarousel = modifier<{ Element: HTMLDivElement }>((element) => {
    this.element = element;
    void this.mountCarousel.perform(element);

    return () => {
      void this.mountCarousel.cancelAll();
      this.stopCarousel(element);
      this.element = undefined;
    };
  });

  <template>
    <div class="cds-aichat-carousel" ...attributes>
      <div {{this.attachCarousel}} {{this.syncIndex @currentIndex}}>
        <div
          class="carousel__itemsWrapper"
          {{watchChildren this.refresh}}
        >{{yield}}</div>
      </div>
      <div class="cds-aichat-carousel__controls">
        <Button
          @kind="ghost"
          @hasIconOnly={{true}}
          @iconDescription={{this.previousBtnText}}
          @autoAlign={{true}}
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
          @iconDescription={{this.nextBtnText}}
          @autoAlign={{true}}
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
