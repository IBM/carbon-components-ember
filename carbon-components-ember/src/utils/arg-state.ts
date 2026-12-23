/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { tracked } from '@glimmer/tracking';

class Own<T> {
  @tracked set?: { value: T };
}

/**
 * State an argument sets at first and again each time it changes, and the
 * component sets in between, as Carbon React's `useState` with an effect on
 * the prop: `new ArgState(() => this.args.selected)`.
 *
 * It sees the argument change only when `value` is read, so read it even
 * while the argument is in control. `same` says which arguments count as
 * unchanged, such as another array of the same ids.
 */
export class ArgState<T> {
  #read: () => T;
  #same: (a: T, b: T) => boolean;
  #seen?: { arg: T; own: Own<T> };

  constructor(read: () => T, same: (a: T, b: T) => boolean = Object.is) {
    this.#read = read;
    this.#same = same;
  }

  // Not tracked, so a render that sees a new argument may replace it.
  get #own(): Own<T> {
    const arg = this.#read();

    if (!this.#seen || !this.#same(this.#seen.arg, arg)) {
      this.#seen = { arg, own: new Own<T>() };
    }

    return this.#seen.own;
  }

  get value(): T {
    const { set } = this.#own;

    return set ? set.value : this.#read();
  }

  set value(value: T) {
    this.#own.set = { value };
  }
}
