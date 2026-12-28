/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

// ChatShell's side of its panels, as upstream's PanelManager: which one is
// active, and where focus goes when it closes.

import { tracked } from '@glimmer/tracking';
import { isDestroyed, isDestroying } from '@ember/destroyable';
import { waitForPromise } from '@ember/test-waiters';
import { modifier } from 'ember-modifier';
import { Context } from '../../utils/context.ts';
import { tabbables } from '../../utils/tabbable.ts';

import type ChatPanel from './chat-panel.gts';

export const ChatShellPanelsContext = new Context<ChatShellPanels>(
  'ChatShellPanels',
);

export interface ChatShellPanelsCallbacks {
  opened: () => void;
  closed: () => void;
  focusFallback: () => void;
}

function deepActiveElement(): Element | null {
  let element = document.activeElement;

  while (element?.shadowRoot?.activeElement) {
    element = element.shadowRoot.activeElement;
  }

  return element;
}

function composedContains(
  container: Element | undefined,
  element: Element | null,
): boolean {
  for (let node = element; node;) {
    if (node === container) {
      return true;
    }

    node = node.parentElement ?? (node.getRootNode() as ShadowRoot).host;
  }

  return false;
}

function isInternal(panel: ChatPanel) {
  return Boolean(panel.element?.hasAttribute('data-internal-panel'));
}

export default class ChatShellPanels {
  @tracked panels: ChatPanel[] = [];

  readonly #owner: object;
  readonly #callbacks: ChatShellPanelsCallbacks;

  // Where focus goes back to when each open panel closes.
  #returnTargets = new Map<ChatPanel, Element | null>();
  #previous?: ChatPanel;
  #focusedPanel?: ChatPanel;
  #focusPath: EventTarget[] = [];
  #shell?: Element;
  #pending?: { panel: ChatPanel; target: Element | null | undefined };

  constructor(owner: object, callbacks: ChatShellPanelsCallbacks) {
    this.#owner = owner;
    this.#callbacks = callbacks;
  }

  register(panel: ChatPanel) {
    this.panels = [...this.panels, panel];
  }

  unregister(panel: ChatPanel) {
    this.panels = this.panels.filter((other) => other !== panel);
  }

  /**
   * The open panel with the highest priority, the last in the page among
   * equals: moving panels in the page alone doesn't update that. One the
   * caller made inert isn't shown, so it isn't it.
   */
  get active(): ChatPanel | undefined {
    return this.panels
      .filter((panel) => panel.state.value?.open && !panel.state.value.inert)
      .sort((a, b) => {
        const byPriority =
          (b.state.value?.priority ?? 0) - (a.state.value?.priority ?? 0);

        if (byPriority !== 0) {
          return byPriority;
        }

        const follows =
          a.element!.compareDocumentPosition(b.element!) &
          Node.DOCUMENT_POSITION_FOLLOWING;

        return follows ? 1 : -1;
      })[0];
  }

  /**
   * Whether another panel is over this open one. One that hasn't registered
   * yet may turn out to be the one on top.
   */
  covers(panel: ChatPanel): boolean {
    const active = this.active;

    return Boolean(
      active &&
      active !== panel &&
      panel.args.open &&
      this.panels.includes(panel),
    );
  }

  get isAnimating() {
    return this.panels.some((panel) => panel.isAnimating);
  }

  // The shell announces its own panel, the workspace's, in its own words. An
  // app doesn't know whether the workspace opened in one, which covers what had
  // the focus, so it goes into the workspace.
  opened(panel: ChatPanel) {
    if (!isInternal(panel)) {
      this.#callbacks.opened();
    } else if (this.#coveredFocus(deepActiveElement())) {
      this.#focusInside(panel);
    }
  }

  closed(panel: ChatPanel) {
    if (!isInternal(panel)) {
      this.#callbacks.closed();
    }
  }

  /** Follows which element has focus. Put it on the shell. */
  trackFocus = modifier((shell: Element) => {
    this.#shell = shell;

    const onFocusIn = (event: FocusEvent) => {
      this.#focusPath = event.composedPath();
      this.#focusedPanel = this.panels.find((panel) =>
        this.#focusPath.includes(panel.element!),
      );
    };

    document.addEventListener('focusin', onFocusIn);

    return () => document.removeEventListener('focusin', onFocusIn);
  });

  /**
   * Runs as the active or open panels change, before a closing panel has
   * moved: notes what to focus later, and restores focus when the active
   * panel closed with focus in it.
   */
  manageFocus = modifier(() => {
    const active = this.active;
    const open = this.panels.filter((panel) => panel.state.value?.open);
    const previous = this.#previous;
    const focused = deepActiveElement();

    this.#previous = active;

    if (
      previous &&
      previous !== active &&
      !open.includes(previous) &&
      (composedContains(previous.element, focused) ||
        (this.#hasLostFocus(focused) && this.#focusedPanel === previous))
    ) {
      this.#pending = {
        panel: previous,
        target: this.#returnTargets.get(previous),
      };
      this.#scheduleRestore();
    }

    const current = this.#coveredFocus(focused) ?? focused;

    for (const panel of open) {
      if (!this.#returnTargets.has(panel)) {
        this.#returnTargets.set(panel, current);
      }
    }

    for (const panel of this.#returnTargets.keys()) {
      if (!open.includes(panel)) {
        this.#returnTargets.delete(panel);
      }
    }
  });

  // Making content inert takes focus from it: what had it, in the shell.
  #coveredFocus(focused: Element | null) {
    const last = this.#focusPath[0];

    return focused === document.body &&
      last instanceof Element &&
      last.closest('[inert]') &&
      composedContains(this.#shell, last)
      ? last
      : undefined;
  }

  #hasLostFocus(focused: Element | null) {
    return (
      !focused ||
      focused === document.body ||
      Boolean(focused.shadowRoot && this.#focusPath.includes(focused))
    );
  }

  // A frame later, once panels have started to move.
  #scheduleRestore() {
    void waitForPromise(
      new Promise((resolve) => requestAnimationFrame(resolve)),
    ).then(() => this.#restore());
  }

  #restore() {
    const pending = this.#pending;

    if (!pending || isDestroying(this.#owner) || isDestroyed(this.#owner)) {
      return;
    }

    const active = this.active;
    const focused = deepActiveElement();

    // The user went elsewhere in the meantime.
    if (
      !this.#hasLostFocus(focused) &&
      !composedContains(pending.panel.element, focused) &&
      !(active && composedContains(active.element, focused))
    ) {
      this.#pending = undefined;

      return;
    }

    // Until it has opened, or closed or gone in the meantime.
    if (active && active.animationState !== 'open') {
      this.#scheduleRestore();

      return;
    }

    this.#pending = undefined;

    const { target } = pending;

    // The workspace can move into its panel with focus in it, which makes the
    // target part of what closed.
    if (
      target instanceof HTMLElement &&
      target !== document.body &&
      target.isConnected &&
      !composedContains(pending.panel.element, target) &&
      (!active || composedContains(active.element, target))
    ) {
      target.focus();

      if (deepActiveElement() === target) {
        return;
      }
    }

    if (!active) {
      this.#callbacks.focusFallback();

      return;
    }

    this.#focusInside(active);
  }

  #focusInside(panel: ChatPanel) {
    for (const element of tabbables(panel.element!)) {
      element.focus();

      if (deepActiveElement() === element) {
        return;
      }
    }

    const dialog = panel.element!.querySelector<HTMLElement>(
      ':scope > [role="dialog"]',
    );

    if (dialog) {
      dialog.tabIndex = -1;
      dialog.focus();
    }
  }
}
