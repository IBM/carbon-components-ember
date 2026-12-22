/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { MessagesScrollController } from './-messages-shell/messages-scroll-controller.ts';
import { Throttle } from '../../utils/throttle.ts';
import { afterRender } from '../../utils/after-render.ts';
import { stopKey } from '../../utils/keyboard.ts';
import './messages-shell.scss';

import type { ModifierLike } from '@glint/template';
import type {
  PortableMessage,
  ScrollHost,
  ScrollOptions,
} from './-messages-shell/messages-scroll-controller.ts';

export type { PortableMessage, ScrollOptions };

const BLOCK = 'cds-aichat-messages-shell';
const FOCUS_CLASS = `${BLOCK}__scroller--handle-focused`;

// A trailing throttle, as the 200 ms one in Carbon React's MessagesComponent.
const SCROLL_DOWN_BUTTON_THROTTLE_MS = 200;

// Rows are usually siblings, which is quick to check; others are compared
// through the tree. A row removed before the rebuild counts as in order.
function precedes(a?: Element | null, b?: Element | null): boolean {
  return (
    !a?.isConnected ||
    !b?.isConnected ||
    a.nextElementSibling === b ||
    Boolean(a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING)
  );
}

/**
 * What a row tells the shell about itself, through the `row` modifier the
 * shell yields. Upstream reads them from the row's `data-message-id`,
 * `data-aichat-pinnable`, `data-aichat-streaming` and `data-aichat-response`
 * attributes.
 */
export interface MessagesShellRowArgs {
  /**
   * The full message the row belongs to, when a message has several rows.
   * Defaults to the row's `id`.
   */
  messageId?: string;
  /** Whether the row can be pinned to the top of the list as a request. */
  pinnable?: boolean;
  /** Whether the row's content is still streaming in. */
  streaming?: boolean;
  /** Whether the row is a response. */
  response?: boolean;
}

/** Details sent to `@onScroll` with each scroll of the message list. */
export interface MessagesShellScrollDetail {
  /** How far the list is scrolled from the top, in pixels. */
  scrollTop: number;
  /** The full height of the content, in pixels. */
  scrollHeight: number;
  /** The visible height of the list, in pixels. */
  clientHeight: number;
  /** Whether the content is taller than the visible area. */
  isScrollable: boolean;
  /** Whether the list is scrolled to the bottom (within 1px). */
  isAtBottom: boolean;
}

/**
 * The shell's imperative scroll API, handed to `@onReady` once after mount.
 * Upstream has these on the element: its public methods, and the
 * `getMessages` and `hasMessage` its scroll engine reads. Each does nothing,
 * or returns a safe default, once the shell is gone.
 */
export interface MessagesShellApi {
  /**
   * Triggers an auto-scroll. Pass `scrollToBottom: 0` to jump to the bottom,
   * or omit the options to let the engine re-pin the latest message.
   */
  doAutoScroll(options?: ScrollOptions): void;
  /**
   * Scrolls `element` into view if it isn't already fully visible. The
   * paddings default to 8 pixels, `animate` to `false`.
   */
  scrollElementIntoView(
    element: HTMLElement,
    paddingTop?: number,
    paddingBottom?: number,
    animate?: boolean,
  ): void;
  /** Scrolls the list so `messageElement` appears at the top of the visible area. */
  doScrollToMessageElement(
    messageElement: HTMLElement | null,
    animate?: boolean,
  ): void;
  /** How many pixels the list is scrolled from the bottom. */
  getContainerScrollBottom(): number;
  /**
   * Whether the user has scrolled far enough from the bottom that the
   * scroll-to-bottom button should be shown.
   */
  isScrolledAwayFromBottom(): boolean;
  /** The rows the engine currently knows, in document order. */
  getMessages(): PortableMessage[];
  /** Whether a row of the message with this id is in the list. */
  hasMessage(messageId: string): boolean;
}

export interface MessagesShellSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Visible and accessible label for the top scroll handle, translated for
     * the app's locale. The handle is left out without one.
     */
    topHandleLabel?: string;
    /**
     * Visible and accessible label for the bottom scroll handle, translated
     * for the app's locale. The handle is left out without one.
     */
    bottomHandleLabel?: string;
    /**
     * Accessible label for the built-in scroll-to-bottom button, which
     * appears once the list is scrolled more than 60 pixels from the
     * bottom, translated for the app's locale. The button is left out
     * without one.
     */
    scrollDownButtonLabel?: string;
    /**
     * Called with each scroll of the message list, as upstream's
     * `cds-aichat-messages-shell-scroll` event.
     */
    onScroll?: (detail: MessagesShellScrollDetail) => void;
    /**
     * Called once, right after mount, with the shell's scroll API. Upstream
     * has these as methods on the element.
     */
    onReady?: (api: MessagesShellApi) => void;
  };
  Blocks: {
    /**
     * The message rows, inside the scroll container. Put `row` on each, with
     * what the autoscroll engine needs to know about it, and give it an `id`.
     */
    default: [
      row: ModifierLike<{
        Element: HTMLElement;
        Args: { Named: MessagesShellRowArgs };
      }>,
    ];
    /** Sticky notices above the scroller, such as human-agent banners. */
    notifications: [];
    /** The typing or processing indicator, inside the scroll container. */
    processing: [];
    /** Extra scroll-to-bottom content, sticky inside the scroller. */
    scrollDown: [];
    /** Footer errors anchored below the scroller. */
    error: [];
  };
}

/**
 * Layout container for the chat message list. It has blocks for the rows and
 * the controls around them, reports scroll position, and owns the autoscroll
 * engine: a new request stays near the top of the list while its response
 * fills the space below, until the user scrolls away.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-messages-shell`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/messages-shell).
 * The `scroll-down` slot is the `<:scrollDown>` block.
 */
export default class MessagesShell extends Component<MessagesShellSignature> {
  @tracked showScrollDownButton = false;

  #scroll: MessagesScrollController | null = null;
  #scroller: HTMLElement | null = null;
  #spacer: HTMLElement | null = null;
  #content: HTMLElement | null = null;
  #rows = new Map<HTMLElement, MessagesShellRowArgs>();
  #rebuildScheduled = false;
  #portableMessages: PortableMessage[] = [];
  #handleHasFocus = false;

  get hideScrollDownButton() {
    return !this.showScrollDownButton;
  }

  api: MessagesShellApi = {
    doAutoScroll: (options = {}) => this.#scroll?.doAutoScroll(options),
    scrollElementIntoView: (
      element,
      paddingTop = 8,
      paddingBottom = 8,
      animate = false,
    ) =>
      this.#scroll?.scrollElementIntoView(
        element,
        paddingTop,
        paddingBottom,
        animate,
      ),
    doScrollToMessageElement: (messageElement, animate = false) =>
      this.#scroll?.doScrollToMessageElement(messageElement, animate),
    getContainerScrollBottom: () =>
      this.#scroll?.getContainerScrollBottom() ?? 0,
    isScrolledAwayFromBottom: () =>
      this.#scroll?.isScrolledAwayFromBottom() ?? false,
    getMessages: () => this.#messagesInOrder(),
    hasMessage: (messageId) =>
      this.#portableMessages.some((message) => message.messageId === messageId),
  };

  // What the scroll engine reads and writes of the DOM.
  #host: ScrollHost = {
    getScrollContainer: () => this.#scroller,
    getSpacer: () => this.#spacer,
    // CSSOM writes, which a strict `style-src-attr` CSP allows, and
    // synchronous: the engine measures right after.
    setSpacerHeight: (px) => setMinBlockSize(this.#spacer, px),
    // Keeps the scroll range reachable through a transient content collapse
    // (a reasoning step that collapses and regrows before ResizeObserver fires).
    setScrollHeightFloor: (px) => setMinBlockSize(this.#content, px),
    getMessages: () => this.#messagesInOrder(),
    hasMessage: (messageId) => this.api.hasMessage(messageId),
    onScrollGeometryChanged: () => this.#updateScrollDownButton.run(),
  };

  // The button is suppressed while a scroll handle has focus, whose expanded
  // layout measures as scrolled away.
  #updateScrollDownButton = new Throttle(
    () => {
      const shouldShow =
        !this.#handleHasFocus &&
        Boolean(this.#scroll?.isScrolledAwayFromBottom());

      if (shouldShow !== this.showScrollDownButton) {
        this.showScrollDownButton = shouldShow;
      }
    },
    SCROLL_DOWN_BUTTON_THROTTLE_MS,
    { leading: false },
  );

  // Each row registers, as upstream reads its rows from its default slot,
  // and registers again when its arguments change, as upstream watches its
  // rows' attributes. Rows render before the shell connects, so the first
  // ones need no rebuild.
  row = modifier(
    (
      element: HTMLElement,
      _: [],
      { messageId, pinnable, streaming, response }: MessagesShellRowArgs,
    ) => {
      this.#rows.set(element, { messageId, pinnable, streaming, response });
      this.#scheduleRebuild();

      return () => {
        this.#rows.delete(element);
        this.#scheduleRebuild();
      };
    },
  );

  #scheduleRebuild() {
    if (!this.#scroll || this.#rebuildScheduled) {
      return;
    }

    this.#rebuildScheduled = true;
    afterRender(this, () => {
      this.#rebuildScheduled = false;
      this.#onRowsChanged();
    });
  }

  #onRowsChanged() {
    // The engine takes scrollTop from before the rebuild as its snapshot to
    // restore after Safari's scroll anchoring.
    const lastScrollTop = this.#scroller?.scrollTop ?? null;

    this.#portableMessages = this.#buildPortableMessages();
    this.#scroll?.onHostUpdated(lastScrollTop);
  }

  // A keyed `{{#each}}` moves rows without running their modifiers again,
  // where upstream's slot would tell it, so a read puts them back in order.
  #messagesInOrder(): PortableMessage[] {
    const messages = this.#portableMessages;

    for (let i = 1; i < messages.length; i++) {
      if (!precedes(messages[i - 1]?.element, messages[i]?.element)) {
        this.#portableMessages = [...messages].sort((a, b) =>
          precedes(a.element, b.element) ? -1 : 1,
        );
        break;
      }
    }

    return this.#portableMessages;
  }

  // In document order, as upstream's slot assigns them.
  #buildPortableMessages(): PortableMessage[] {
    return [...this.#rows]
      .sort(([a], [b]) => (precedes(a, b) ? -1 : 1))
      .map(([element, { messageId, pinnable, streaming, response }]) => ({
        id: element.id,
        messageId: messageId || element.id,
        element,
        isPinnable: Boolean(pinnable),
        isStreaming: Boolean(streaming),
        isResponse: Boolean(response),
      }));
  }

  connect = modifier((root: HTMLElement) => {
    const scroller = root.querySelector<HTMLElement>(`.${BLOCK}__scroller`);

    this.#scroller = scroller;
    this.#spacer = root.querySelector(`.${BLOCK}__spacer`);
    this.#content = root.querySelector(`.${BLOCK}__content`);
    this.#portableMessages = this.#buildPortableMessages();

    const scroll = new MessagesScrollController(this.#host);

    this.#scroll = scroll;
    scroll.connect();
    // After the render, so this doesn't track what the app's callback reads.
    const cancelReady = afterRender(this, () => this.args.onReady?.(this.api));

    return () => {
      cancelReady();
      scroll.disconnect();
      this.#scroll = null;
      this.#updateScrollDownButton.cancel();
      this.#portableMessages = [];
      this.#scroller = this.#spacer = this.#content = null;
    };
  });

  handleScroll = (event: Event) => {
    const { scrollTop, scrollHeight, clientHeight } =
      event.currentTarget as HTMLElement;

    this.args.onScroll?.({
      scrollTop,
      scrollHeight,
      clientHeight,
      isScrollable: scrollHeight > clientHeight,
      // Allow 1px of slack, because scroll positions can be fractional.
      isAtBottom: scrollHeight - scrollTop - clientHeight <= 1,
    });
    this.#updateScrollDownButton.run();
  };

  // The focus ring is switched on and off through the class, not tracked
  // state: a re-render while the handle has focus can make the browser drop it.
  onHandleFocus = () => {
    this.#scroller?.classList.add(FOCUS_CLASS);
    this.#handleHasFocus = true;
    this.#updateScrollDownButton.run();
  };

  onHandleBlur = () => {
    this.#scroller?.classList.remove(FOCUS_CLASS);
    this.#handleHasFocus = false;
    this.#updateScrollDownButton.run();
  };

  onHandleKeyDown = (event: KeyboardEvent) => {
    if (event.key === 'Escape') {
      stopKey(event);
      (event.currentTarget as HTMLElement).blur();
    }
  };

  // Bypasses the public API's spacer reconciliation, as the scroll-to-bottom
  // button of Carbon React's MessagesComponent does.
  onScrollDownClick = () => {
    this.#scroll?.doAutoScrollInternal({
      scrollToBottom: 0,
      preferAnimate: true,
    });
  };

  <template>
    <div class="cds-aichat-messages-shell" ...attributes {{this.connect}}>
      <div class="cds-aichat-messages-shell__notifications">
        {{~yield to="notifications"~}}
      </div>
      {{#if @topHandleLabel}}
        <button
          type="button"
          class="cds-aichat-messages-shell__scroll-handle"
          aria-label={{@topHandleLabel}}
          {{on "focus" this.onHandleFocus}}
          {{on "blur" this.onHandleBlur}}
          {{on "keydown" this.onHandleKeyDown}}
        >{{@topHandleLabel}}</button>
      {{/if}}
      <div
        class="cds-aichat-messages-shell__scroller"
        {{on "scroll" this.handleScroll}}
      >
        <div class="cds-aichat-messages-shell__content">
          {{~yield this.row~}}
          <div class="cds-aichat-messages-shell__processing">
            {{~yield to="processing"~}}
          </div>
          <div class="cds-aichat-messages-shell__spacer"></div>
          {{#if @scrollDownButtonLabel}}
            <button
              type="button"
              class="cds-aichat-messages-shell__scroll-down-button"
              hidden={{this.hideScrollDownButton}}
              {{on "click" this.onScrollDownClick}}
            >{{@scrollDownButtonLabel}}</button>
          {{/if}}
          <div class="cds-aichat-messages-shell__scroll-down">
            {{~yield to="scrollDown"~}}
          </div>
        </div>
      </div>
      {{#if @bottomHandleLabel}}
        <button
          type="button"
          class="cds-aichat-messages-shell__scroll-handle"
          aria-label={{@bottomHandleLabel}}
          {{on "focus" this.onHandleFocus}}
          {{on "blur" this.onHandleBlur}}
          {{on "keydown" this.onHandleKeyDown}}
        >{{@bottomHandleLabel}}</button>
      {{/if}}
      <div class="cds-aichat-messages-shell__error">
        {{~yield to="error"~}}
      </div>
    </div>
  </template>
}

function setMinBlockSize(element: HTMLElement | null, px: number) {
  if (!element) {
    return;
  }

  if (px === 0) {
    element.style.removeProperty('min-block-size');
  } else {
    element.style.setProperty('min-block-size', `${px}px`);
  }
}
