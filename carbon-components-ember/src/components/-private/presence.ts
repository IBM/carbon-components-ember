/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { tracked } from '@glimmer/tracking';
import { isDestroyed, isDestroying } from '@ember/destroyable';
import { renderSettled } from '@ember/renderer';
import { waitForPromise } from '@ember/test-waiters';
import { afterRender } from '../../utils/after-render.ts';
import { Context } from '../../utils/context.ts';

import type { ComposedModalState } from './composed-modal-state.ts';

/**
 * Keeps a modal rendered after it closes until its exit animation ends, as
 * Carbon React's `usePresence`: the animations on its element and inside it
 * whose names start with `animationPrefix`.
 */
export class Presence {
  readonly #open: () => boolean;
  readonly #animationPrefix: string;

  // The last exit is over, or no modal renders with it.
  @tracked exited = true;

  #owner?: object;

  // Modals turned down for good, and how often one is to ask again.
  readonly #turnedDown = new WeakSet<object>();
  @tracked askAgain = 0;

  // The last `watch`, while a modal renders with it.
  #watcher?: object;

  constructor(open: () => boolean, animationPrefix = 'cds--presence') {
    this.#open = open;
    this.#animationPrefix = animationPrefix;
  }

  get isPresent(): boolean {
    return this.#open() || !this.exited;
  }

  get isExiting(): boolean {
    return !this.#open() && !this.exited;
  }

  /**
   * Whether it's `owner`'s: the first modal to ask, while it lives. Carbon
   * React's `isPresenceExclusive`. One turned down keeps a presence of its
   * own, unless it took the place of the owner, which goes after it renders.
   */
  claim(owner: object): boolean {
    void this.askAgain;
    const current = this.#owner;

    if (current === owner) {
      return true;
    }

    if (this.#turnedDown.has(owner)) {
      return false;
    }

    if (current && !isDestroying(current) && !isDestroyed(current)) {
      // Ember destroys what this render removed once it's done.
      void waitForPromise(
        renderSettled().then(() => {
          if (isDestroying(current)) {
            this.askAgain += 1;
          } else {
            this.#turnedDown.add(owner);
          }
        }),
      );

      return false;
    }

    this.#owner = owner;

    return true;
  }

  /**
   * Ends the exit once the element's animations do, or once nothing watches
   * it. Call it from a modifier, which it returns the teardown for.
   */
  watch(element: HTMLElement): () => void {
    const watcher = {};

    this.#watcher = watcher;
    const stop = this.#watch(element);

    return () => {
      stop?.();

      // Not watched again, as its modal was removed or renders without it:
      // nothing is left to animate, also while it's open.
      afterRender(this, () => {
        if (this.#watcher === watcher) {
          this.#watcher = undefined;

          if (!this.exited) {
            this.exited = true;
          }
        }
      });
    };
  }

  #watch(element: HTMLElement): (() => void) | undefined {
    // Open, and not watched until now: the next close plays its exit.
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
          animation.animationName.startsWith(this.#animationPrefix),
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
