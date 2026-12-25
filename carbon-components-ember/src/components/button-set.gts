/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import ButtonSetButton from './button-set/-button-set-button.gts';
import { afterRender } from '../utils/after-render.ts';
import { observeResize } from '../utils/resize-observer.ts';

import type { WithBoundArgs } from '@glint/template';
import type { ButtonSignature } from './button.gts';

export interface ButtonSetSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Grows with its container, up to a width set by the number of buttons,
     * and stacks the buttons when the container is too narrow for them.
     */
    fluid?: boolean;
    /** Stacks the buttons vertically. A fluid set stacks by itself. */
    stacked?: boolean;
  };
  Blocks: {
    /**
     * Yields a Button. A fluid set sorts the ones it yields by kind, as
     * Carbon React's does, after anything else in the block.
     */
    default: [Button: WithBoundArgs<typeof ButtonSetButton, 'set'>];
  };
}

// Carbon React's order: ghost buttons first, primary last.
const ORDER: Partial<Record<string, number>> = {
  ghost: 1,
  'danger--ghost': 2,
  tertiary: 3,
  danger: 5,
  primary: 6,
};
const order = (kind: ButtonSignature['Args']['kind']) =>
  ORDER[kind ?? 'primary'] ?? 4;

// Buttons of a kind keep the order they're written in.
const written = (
  { marker: a }: ButtonSetButton,
  { marker: b }: ButtonSetButton,
) =>
  a && b && a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING
    ? -1
    : 1;

/**
 * Buttons side by side, or stacked. A fluid set sorts the buttons it yields
 * by kind, and puts the primary button first when it stacks them.
 */
export default class ButtonSet extends Component<ButtonSetSignature> {
  // Whether a fluid set's container queries have stacked its buttons.
  @tracked fluidStacked = false;
  @tracked fluidInner?: HTMLElement;
  @tracked buttons: ButtonSetButton[] = [];

  get fluid() {
    return !!this.args.fluid;
  }

  get isStacked() {
    return this.args.fluid ? this.fluidStacked : !!this.args.stacked;
  }

  register(button: ButtonSetButton) {
    this.buttons = [...this.buttons, button];
  }

  unregister(button: ButtonSetButton) {
    this.buttons = this.buttons.filter((other) => other !== button);
  }

  // Reversed when stacked, as Carbon React's.
  get sortedButtons() {
    const direction = this.isStacked ? -1 : 1;

    return this.buttons
      .toSorted(
        (a, b) =>
          (order(a.kind.value) - order(b.kind.value)) * direction ||
          written(a, b),
      )
      .filter((button) => button.node);
  }

  watchStacking = modifier((element: HTMLElement) => {
    const check = () => {
      const stacked =
        getComputedStyle(element).getPropertyValue('--flex-direction') ===
        'column';

      if (stacked !== this.fluidStacked) {
        this.fluidStacked = stacked;
      }
    };

    // Before the first paint, as React's layout effect does.
    const cancel = afterRender(this, check);
    const stop = observeResize(element, check);

    return () => {
      cancel();
      stop();
    };
  });

  captureInner = modifier((element: HTMLElement) => {
    const cancel = afterRender(this, () => (this.fluidInner = element));

    return () => {
      cancel();
      afterRender(this, () => {
        if (this.fluidInner === element) {
          this.fluidInner = undefined;
        }
      });
    };
  });

  // Moves the buttons into order, and gives focus back to one it took it
  // from, as React does after a commit.
  sortButtons = modifier(
    (inner: HTMLElement, [buttons]: [ButtonSetButton[]]) => {
      const sorted = buttons.filter(
        (button) => button.node?.parentElement === inner,
      );
      const nodes = sorted.map((button) => button.node);
      const placed = [...inner.children].filter((node) => nodes.includes(node));

      if (placed.every((node, i) => node === nodes[i])) {
        return;
      }

      const root = inner.getRootNode() as Document | ShadowRoot;
      const focused = root.activeElement;

      inner.append(...sorted.flatMap((button) => button.nodes));

      if (
        focused instanceof HTMLElement &&
        focused !== root.activeElement &&
        inner.contains(focused)
      ) {
        focused.focus({ preventScroll: true });
      }
    },
  );

  <template>
    <div
      class="cds--btn-set
        {{if this.isStacked 'cds--btn-set--stacked'}}
        {{if @fluid 'cds--btn-set--fluid'}}"
      ...attributes
    >
      {{#if @fluid}}
        <div
          class="cds--btn-set__fluid-inner cds--btn-set__fluid-inner--auto-stack"
          {{this.watchStacking}}
          {{this.captureInner}}
          {{this.sortButtons this.sortedButtons}}
        >{{yield (component ButtonSetButton set=this)}}</div>
      {{else}}
        {{yield (component ButtonSetButton set=this)}}
      {{/if}}
    </div>
  </template>
}
