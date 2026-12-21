/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { tracked } from '@glimmer/tracking';
import { isDestroyed, isDestroying } from '@ember/destroyable';
import { waitForPromise } from '@ember/test-waiters';
import { afterRender } from '../../utils/after-render.ts';
import { Context } from '../../utils/context.ts';

import type { ComposedModalState } from './composed-modal-state.ts';

/**
 * Keeps a modal rendered after it closes until its exit animation ends, as
 * Carbon React's `usePresence`: the `cds--presence` animations on its element
 * and inside it.
 */
export class Presence {
  readonly #open: () => boolean;

  // The last exit is over, or it rendered closed.
  @tracked exited: boolean;

  #owner?: object;

  // The element it last watched.
  #element?: HTMLElement;

  constructor(open: () => boolean) {
    this.#open = open;
    this.exited = !open();
  }

  get isPresent(): boolean {
    return this.#open() || !this.exited;
  }

  get isExiting(): boolean {
    return !this.#open() && !this.exited;
  }

  /**
   * Whether it's `owner`'s: the first modal to ask, while it lives. Carbon
   * React's `isPresenceExclusive`.
   */
  claim(owner: object): boolean {
    const current = this.#owner;

    if (
      current &&
      current !== owner &&
      !isDestroying(current) &&
      !isDestroyed(current)
    ) {
      return false;
    }

    this.#owner = owner;

    return true;
  }

  /**
   * Ends the exit once the element's animations do, or once it's removed.
   * Call it from a modifier, which it returns the teardown for.
   */
  watch(element: HTMLElement): () => void {
    this.#element = element;
    const stop = this.#watch(element);

    return () => {
      stop?.();

      // Removed, rather than watched again: nothing is left to animate.
      afterRender(this, () => {
        if (this.#element === element && !element.isConnected) {
          this.#element = undefined;

          if (this.isExiting) {
            this.exited = true;
          }
        }
      });
    };
  }

  #watch(element: HTMLElement): (() => void) | undefined {
    // Open again after an exit: the next close plays its own.
    if (this.exited) {
      return afterRender(this, () => {
        this.exited = false;
      });
    }

    if (!this.isExiting) {
      return;
    }

    const exits = element
      .getAnimations({ subtree: true })
      .filter(
        (animation) =>
          animation instanceof CSSAnimation &&
          animation.animationName.startsWith('cds--presence'),
      );
    let cancelled = false;

    // `finished` rejects when an animation is cancelled, which ends it too.
    void waitForPromise(
      Promise.allSettled(exits.map((animation) => animation.finished)),
    ).then(() => {
      if (!cancelled) {
        this.exited = true;
      }
    });

    return () => {
      cancelled = true;
    };
  }
}

/** The presence a modal renders with. */
export interface PresenceScope {
  presence: Presence;
  /** Plays Carbon's presence animations (`cds--modal--enable-presence`). */
  autoEnable: boolean;
}

/** A ComposedModal's, with the open state it shares with its modal. */
export interface ComposedModalPresenceScope extends PresenceScope {
  state: ComposedModalState;
}

/** The `ModalPresence` a Modal is in. */
export const ModalPresenceContext = new Context<PresenceScope>('ModalPresence');

/** The `ComposedModalPresence` a ComposedModal is in. */
export const ComposedModalPresenceContext =
  new Context<ComposedModalPresenceScope>('ComposedModalPresence');
