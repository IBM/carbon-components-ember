/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { Context } from '../../utils/context.ts';
import { observeResize } from '../../utils/resize-observer.ts';

export type StackStepSize = 'sm' | 'md' | 'lg';

// In rem, as Carbon React's.
const BUFFER: Record<StackStepSize, number> = { sm: 0.5, md: 0.75, lg: 1 };

const remToPx = (rem: number) =>
  rem * parseFloat(getComputedStyle(document.documentElement).fontSize);

/**
 * The open Tearsheets inside a `StackProvider`, from the first opened to the
 * last, and how far each sits behind the last, as Carbon React's
 * `StackContext`.
 */
export class TearsheetStack {
  /** The ids of the open tearsheets, the one on top last. */
  @tracked stack: string[] = [];
  /** The width of the tearsheet on top. */
  @tracked width = 0;

  readonly #stepSize: () => StackStepSize;
  // The open tearsheets' elements, by id
  readonly #containers = new Map<string, HTMLElement>();
  #measured?: HTMLElement;
  #stop?: () => void;

  constructor(destroyable: object, stepSize: () => StackStepSize) {
    this.#stepSize = stepSize;
    registerDestructor(destroyable, () => this.#stop?.());
  }

  /** A tearsheet opening or closing; `container` is its element. */
  notify(id: string, open: boolean, container: HTMLElement | null) {
    if (open && container) {
      this.#containers.set(id, container);
    } else {
      this.#containers.delete(id);
    }

    this.stack = open
      ? [...this.stack.filter((other) => other !== id), id]
      : this.stack.filter((other) => other !== id);

    const top = this.stack.at(-1);

    this.#measure(top === undefined ? undefined : this.#containers.get(top));
  }

  // Follows the width of the tearsheet on top.
  #measure(container: HTMLElement | undefined) {
    if (container === this.#measured) {
      return;
    }

    this.#stop?.();
    this.#stop = undefined;
    this.#measured = container;

    if (container) {
      this.#stop = observeResize(container, () => {
        this.width = container.offsetWidth;
      });
    }
  }

  /** How many tearsheets are in front of it, or -1 when it isn't open. */
  depth(id: string) {
    const index = this.stack.indexOf(id);

    return index === -1 ? -1 : this.stack.length - 1 - index;
  }

  scaleFactor(id: string) {
    const depth = this.depth(id);

    if (depth === -1 || !this.width) {
      return 1;
    }

    const buffer = remToPx(BUFFER[this.#stepSize()]);

    return (this.width - buffer * 2 * depth) / this.width;
  }

  blockSizeChange(id: string) {
    return `${remToPx(BUFFER[this.#stepSize()]) * this.depth(id)}px`;
  }
}

/** The stack a `StackProvider` gives the tearsheets inside it. */
export const StackContext = new Context<TearsheetStack>('Tearsheet stack');
