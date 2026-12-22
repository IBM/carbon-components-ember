/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { task, timeout } from 'ember-concurrency';

/**
 * Calls `fn` at once, then at most once more per `ms` with the latest
 * arguments (lodash's `throttle` with `leading` and `trailing`). With
 * `leading: false` the first call waits too, so `fn` runs once per `ms`, at
 * the end of each burst. It waits with an ember-concurrency task, so tests
 * wait for it too. `cancel()` drops a call that's waiting, and the next call
 * runs at once, as after lodash's.
 */
export class Throttle<Args extends unknown[]> {
  #lastRun = 0;
  #pending: Args | null = null;
  #waiting = false;
  readonly #fn: (...args: Args) => void;
  readonly #ms: number;
  readonly #leading: boolean;

  constructor(
    fn: (...args: Args) => void,
    ms: number,
    { leading = true }: { leading?: boolean } = {},
  ) {
    this.#fn = fn;
    this.#ms = ms;
    this.#leading = leading;
  }

  run(...args: Args) {
    this.#pending = args;

    if (this.#waiting) {
      return;
    }

    const wait = this.#leading
      ? this.#ms - (Date.now() - this.#lastRun)
      : this.#ms;

    if (wait > 0) {
      this.#waiting = true;
      void this.trailing.perform(wait);
    } else {
      this.#flush();
    }
  }

  cancel() {
    this.#pending = null;
    this.#lastRun = 0;
    this.#waiting = false;
    void this.trailing.cancelAll();
  }

  #flush() {
    const args = this.#pending;

    if (args === null) {
      return;
    }

    this.#lastRun = Date.now();
    this.#pending = null;
    this.#fn(...args);
  }

  // No concurrency policy: a call right after `cancel()` starts its own wait,
  // while the one cancelled may still be finishing.
  private trailing = task(async (ms: number) => {
    await timeout(ms);
    this.#waiting = false;
    this.#flush();
  });
}
