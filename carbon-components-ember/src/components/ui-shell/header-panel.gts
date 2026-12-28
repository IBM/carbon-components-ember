/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import Switcher from './switcher.gts';
import { afterBlur } from '../../utils/after-blur.ts';

import type { WithBoundArgs } from '@glint/template';

export interface HeaderPanelSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Closes it when focus leaves it or on Escape, calling
     * `@onHeaderPanelFocus`.
     * @default true
     */
    addFocusListeners?: boolean;
    /** Whether it's open. Without it, it closes itself. */
    expanded?: boolean;
    /**
     * The `#id` of the button that toggles it. Escape sends the page there,
     * and it stays open when focus leaves it for that button.
     */
    href?: string;
    /**
     * Called when it closes itself: on Escape, when focus leaves it, or, for
     * a `Switcher`, on a click outside it. Set `@expanded` to `false` here.
     */
    onHeaderPanelFocus?: () => void;
  };
  Blocks: {
    default: [Switcher: WithBoundArgs<typeof Switcher, 'panel'>];
  };
}

/**
 * A panel the `Header` opens from a `HeaderGlobalAction`, such as the app
 * `Switcher` it yields.
 */
export default class HeaderPanel extends Component<HeaderPanelSignature> {
  #controlled = this.args.expanded !== undefined;
  // Without @expanded, it starts closed, as React's state does.
  @tracked expandedState = false;
  switchers = 0;
  #lastClicked: Element | null = null;
  // Safari doesn't focus a button on a click, so focus leaving the panel
  // doesn't say what took it; the last mousedown does.
  #mouseDownTarget: Element | null = null;

  get isExpanded() {
    return this.#controlled ? this.args.expanded : this.expandedState;
  }

  close = () => {
    this.expandedState = false;
    this.args.onHeaderPanelFocus?.();
  };

  // Whether `element` is in the header action `@href` points at, which
  // toggles the panel itself: closing it here too would open it again.
  #isPanelToggle(element: Element | null) {
    const { href } = this.args;

    if (!element || !href?.startsWith('#') || href.length === 1) {
      return false;
    }

    return !!element.ownerDocument
      .getElementById(href.slice(1))
      ?.contains(element);
  }

  closeOnBlur = (event: FocusEvent) => {
    if (this.args.addFocusListeners === false) {
      return;
    }

    const panel = event.currentTarget as HTMLElement;
    const related = event.relatedTarget as Element | null;

    if (
      panel.contains(related) ||
      this.#isPanelToggle(related ?? this.#mouseDownTarget) ||
      this.#lastClicked?.classList.contains('cds--switcher__item-link')
    ) {
      return;
    }

    afterBlur(this, event, () => {
      // Not when a render took the focused element away.
      if (!(event.target as Element).isConnected) {
        return;
      }

      this.expandedState = false;
      this.#lastClicked = null;

      if (this.args.expanded) {
        this.args.onHeaderPanelFocus?.();
      }
    });
  };

  closeOnEscape = (event: KeyboardEvent) => {
    if (this.args.addFocusListeners === false || event.key !== 'Escape') {
      return;
    }

    this.close();

    if (this.args.href) {
      window.location.href = this.args.href;
    }
  };

  // A panel holding a Switcher closes on a click outside it and the header's
  // actions.
  closeOnOutsideClick = modifier((panel: HTMLElement) => {
    const onMouseDown = ({ target }: MouseEvent) => {
      this.#mouseDownTarget = target instanceof Element ? target : null;
    };

    const listener = (event: MouseEvent) => {
      const { target } = event;

      this.#mouseDownTarget = null;

      if (!(target instanceof Element)) {
        return;
      }

      this.#lastClicked = target;

      // By the event's path: a render since it started can have replaced its
      // target, such as an action's icon.
      const isInPanelOrAction = event
        .composedPath()
        .some(
          (node) =>
            node instanceof Element &&
            node.matches('.cds--header-panel--expanded, .cds--header__action'),
        );

      if (
        this.switchers &&
        this.args.expanded &&
        !isInPanelOrAction &&
        !panel.classList.contains('cds--switcher')
      ) {
        this.close();
      }
    };

    window.addEventListener('mousedown', onMouseDown);
    window.addEventListener('click', listener);

    return () => {
      window.removeEventListener('mousedown', onMouseDown);
      window.removeEventListener('click', listener);
    };
  });

  <template>
    {{! eslint-disable-next-line ember/template-no-invalid-interactive -- as in Carbon React, the panel closes on Escape and when focus leaves it ~}}
    <div
      ...attributes
      class="cds--header-panel
        {{if this.isExpanded 'cds--header-panel--expanded'}}"
      {{on "focusout" this.closeOnBlur}}
      {{on "keydown" this.closeOnEscape}}
      {{this.closeOnOutsideClick}}
    >
      {{~yield (component Switcher panel=this)~}}
    </div>
  </template>
}
