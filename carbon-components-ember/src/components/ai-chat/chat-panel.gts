/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import {
  isDestroyed,
  isDestroying,
  registerDestructor,
} from '@ember/destroyable';
import { waitForPromise } from '@ember/test-waiters';
import { modifier } from 'ember-modifier';
import { layoutLength } from './-chat-shell-layout.ts';
import { ChatShellPanelsContext } from './-chat-shell-panels.ts';
import './chat-panel.scss';
import { afterRender } from '../../utils/after-render.ts';
import { ContextConsumer } from '../../utils/context.ts';
import { RenderedValue } from '../../utils/rendered-value.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import { textDefaults } from '../../utils/translator.ts';

import type Owner from '@ember/owner';

export type ChatPanelAnimationOnOpen =
  | 'fade-in'
  | 'slide-in-from-bottom'
  | 'slide-in-from-end'
  | 'slide-in-from-start';

export type ChatPanelAnimationOnClose =
  | 'fade-out'
  | 'slide-out-to-bottom'
  | 'slide-out-to-end'
  | 'slide-out-to-start'
  | 'slide-out-to-top';

export type ChatPanelAnimationState = 'closed' | 'closing' | 'opening' | 'open';

export interface ChatPanelBodyScroll {
  scrollTop: number;
  scrollHeight: number;
  clientHeight: number;
  scrollBottom: number;
  isAtBottom: boolean;
  isScrollable: boolean;
}

export interface ChatPanelSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Opens the panel.
     * @default false
     */
    open?: boolean;
    /**
     * Among open panels of a `ChatShell`, only the one with the highest
     * priority shows; between equals, the last in the page.
     * @default 0
     */
    priority?: number;
    /**
     * Spans the whole width of its container.
     * @default false
     */
    fullWidth?: boolean;
    /**
     * Leaves scrolling in the body to its content.
     * @default false
     */
    noScroll?: boolean;
    /**
     * Leaves the chat shell's header showing above the panel.
     * @default false
     */
    showChatHeader?: boolean;
    /**
     * Draws a frame around the content.
     * @default false
     */
    showFrame?: boolean;
    /**
     * Shows the AI gradient background.
     * @default false
     */
    aiEnabled?: boolean;
    /**
     * Removes the body's padding.
     * @default false
     */
    bodyNoPadding?: boolean;
    /** The animation that opens it. */
    animationOnOpen?: ChatPanelAnimationOnOpen;
    /** The animation that closes it. */
    animationOnClose?: ChatPanelAnimationOnClose;
    /**
     * Closes the panel while set, keeping `@open`, and makes it inert.
     * @default false
     */
    inert?: boolean;
    /**
     * The dialog's accessible name.
     * @default 'Panel'
     */
    panelAriaLabel?: string;
    /** The id of the element that names the dialog, over `@panelAriaLabel`. */
    panelAriaLabelledby?: string;
    /** Called when it starts to open. */
    onOpenStart?: () => void;
    /**
     * Called once it has opened. `isReactivation` is `true` when an open
     * panel shows again after another covered it: skip initial focus then.
     */
    onOpenEnd?: (detail: { isReactivation: boolean }) => void;
    /** Called when it starts to close. */
    onCloseStart?: () => void;
    /** Called once it has closed. */
    onCloseEnd?: () => void;
    /** Called as the body scrolls. */
    onBodyScroll?: (detail: ChatPanelBodyScroll) => void;
  };
  Blocks: {
    header: [];
    body: [];
    footer: [];
  };
}

type ChatPanelState = Pick<
  ChatPanelSignature['Args'],
  'open' | 'inert' | 'priority' | 'showChatHeader'
>;

/**
 * A panel that lies over an AI Chat window, with a header, a body and a
 * footer. In `ChatShell`'s `panels` block, the shell shows the open panel
 * with the highest `@priority`, makes what it covers inert and restores focus
 * when it closes. It doesn't trap Tab, and Escape is the app's to handle.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-panel`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-shell).
 *
 * ```gjs
 * import { ChatPanel, ChatShell } from 'carbon-components-ember/ai-chat';
 *
 * <template>
 *   <ChatShell>
 *     <:panels>
 *       <ChatPanel @open={{true}} @showChatHeader={{true}}>
 *         <:body>...</:body>
 *       </ChatPanel>
 *     </:panels>
 *   </ChatShell>
 * </template>
 * ```
 */
export default class ChatPanel extends Component<ChatPanelSignature> {
  @tracked animationState: ChatPanelAnimationState;
  @tracked isNarrow = false;

  element?: HTMLElement;
  // What the shell picks the active panel by.
  state = new RenderedValue<ChatPanelState>();
  shellContext = new ContextConsumer(ChatShellPanelsContext);

  defaultText = textDefaults(this, 'ai-chat.chat-panel', {
    'panel-aria-label': 'Panel',
  });

  #hasOpened: boolean;
  #isReactivation = false;

  constructor(owner: Owner, args: ChatPanelSignature['Args']) {
    super(owner, args);

    const open = Boolean(args.open) && !args.inert;

    this.animationState = open ? 'open' : 'closed';
    this.#hasOpened = open;
  }

  get shell() {
    return this.shellContext.value;
  }

  get isInert(): boolean {
    return Boolean(this.args.inert || this.shell?.covers(this));
  }

  get currentState(): ChatPanelState {
    const { open, inert, priority, showChatHeader } = this.args;

    return { open, inert, priority, showChatHeader };
  }

  // Opens only once the shell knows, which then says what covers it: of two
  // that open in one render, just one does.
  get shouldBeOpen() {
    const known = this.state.value ?? this.args;

    return (
      Boolean(this.args.open && known.open && !known.inert) && !this.isInert
    );
  }

  get isAnimating() {
    return (
      this.animationState === 'opening' || this.animationState === 'closing'
    );
  }

  get ariaLabel() {
    return (
      (this.args.panelAriaLabel ?? this.defaultText('panel-aria-label')) ||
      undefined
    );
  }

  get classes() {
    const {
      showChatHeader,
      showFrame,
      fullWidth,
      noScroll,
      aiEnabled,
      bodyNoPadding,
      animationOnOpen,
      animationOnClose,
    } = this.args;
    const state = this.animationState;

    return [
      'cds-aichat-panel',
      state === 'open' && 'cds-aichat-panel--open',
      state === 'closed' && 'cds-aichat-panel--closed',
      this.isAnimating && 'cds-aichat-panel--animating',
      state === 'opening' &&
        animationOnOpen &&
        `cds-aichat-panel--opening-${animationOnOpen}`,
      state === 'closing' &&
        animationOnClose &&
        `cds-aichat-panel--closing-${animationOnClose}`,
      showChatHeader && 'cds-aichat-panel--with-chat-header',
      showFrame && 'cds-aichat-panel--with-frame',
      fullWidth && 'cds-aichat-panel--full-width',
      noScroll && 'cds-aichat-panel--no-scroll',
      aiEnabled && 'cds-aichat-panel--ai-theme',
      bodyNoPadding && 'cds-aichat-panel--body-no-padding',
      this.isNarrow && 'cds-aichat-panel--narrow',
    ]
      .filter(Boolean)
      .join(' ');
  }

  register = modifier((element: HTMLElement) => {
    this.element = element;

    return afterRender(this, () => {
      const shell = this.shell;

      if (shell) {
        shell.register(this);
        registerDestructor(this, () => shell.unregister(this));
      }
    });
  });

  sync = modifier(
    (
      _element: HTMLElement,
      [shouldBeOpen, open]: [shouldBeOpen: boolean, open: boolean | undefined],
    ) => {
      if (!open) {
        this.#hasOpened = false;
      }

      return afterRender(this, () => this.#update(shouldBeOpen));
    },
  );

  #update(shouldBeOpen: boolean) {
    const state = this.animationState;

    if (shouldBeOpen && state !== 'open' && state !== 'opening') {
      this.#isReactivation = this.#hasOpened;
      this.#hasOpened = true;
      this.args.onOpenStart?.();
      this.animationState = 'opening';
    } else if (!shouldBeOpen && state !== 'closed' && state !== 'closing') {
      this.args.onCloseStart?.();
      this.animationState = 'closing';
    }
  }

  // Ends opening or closing when the element's own animations do, which is at
  // once without any: no animation asked for, or reduced motion.
  animate = modifier(
    (element: HTMLElement, [state]: [state: ChatPanelAnimationState]) => {
      if (state !== 'opening' && state !== 'closing') {
        return;
      }

      let cancelled = false;
      const animations = element
        .getAnimations()
        .filter((animation) => animation instanceof CSSAnimation);

      // `finished` rejects when an animation is cancelled, which ends it too.
      void waitForPromise(
        Promise.allSettled(animations.map((animation) => animation.finished)),
      ).then(() => {
        if (
          !cancelled &&
          this.animationState === state &&
          !isDestroying(this) &&
          !isDestroyed(this)
        ) {
          this.#complete(state);
        }
      });

      return () => {
        cancelled = true;
      };
    },
  );

  #complete(state: 'opening' | 'closing') {
    if (state === 'opening') {
      this.animationState = 'open';
      this.args.onOpenEnd?.({ isReactivation: this.#isReactivation });
      this.shell?.opened(this);
    } else {
      this.animationState = 'closed';
      this.args.onCloseEnd?.();
      this.shell?.closed(this);
    }
  }

  observeWidth = modifier((element: HTMLElement) =>
    observeResize(element, () => {
      // Not the client rect, which a transform around it would scale.
      this.isNarrow =
        element.offsetWidth <= layoutLength(element, 'messages-max-width');
    }),
  );

  handleScroll = (event: Event) => {
    const { scrollTop, scrollHeight, clientHeight } =
      event.target as HTMLElement;

    this.args.onBodyScroll?.({
      scrollTop,
      scrollHeight,
      clientHeight,
      scrollBottom: scrollTop + clientHeight,
      isAtBottom: scrollTop + clientHeight >= scrollHeight - 1,
      isScrollable: scrollHeight > clientHeight,
    });
  };

  <template>
    {{~this.shellContext.marker~}}
    <div
      class={{this.classes}}
      ...attributes
      inert={{this.isInert}}
      {{this.register}}
      {{this.state.follow this.currentState}}
      {{this.sync this.shouldBeOpen @open}}
      {{this.animate this.animationState}}
      {{this.observeWidth}}
    >
      <div
        class="cds-aichat-panel__content"
        role="dialog"
        aria-hidden={{if @open "false" "true"}}
        aria-label={{this.ariaLabel}}
        aria-labelledby={{@panelAriaLabelledby}}
      >
        <div
          class="cds-aichat-panel__header
            {{if (has-block 'header') 'has-content'}}"
        >
          {{~yield to="header"~}}
        </div>
        <div
          class="cds-aichat-panel__body {{if (has-block 'body') 'has-content'}}"
          {{on "scroll" this.handleScroll passive=true}}
        >
          {{~yield to="body"~}}
        </div>
        <div
          class="cds-aichat-panel__footer
            {{if (has-block 'footer') 'has-content'}}"
        >
          {{~yield to="footer"~}}
        </div>
      </div>
    </div>
  </template>
}
