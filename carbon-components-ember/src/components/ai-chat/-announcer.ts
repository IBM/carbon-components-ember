/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { associateDestroyableChild } from '@ember/destroyable';
import { tracked } from '@glimmer/tracking';
import { task, timeout } from 'ember-concurrency';
import { Context } from '../../utils/context.ts';

/**
 * What a component's live regions say, as upstream's `AriaAnnouncerManager`:
 * messages that come together are joined, and the regions are written in turn,
 * so a repeated message is read again. The component renders a live region for
 * each of `regions`.
 */
export class Announcer {
  @tracked regions: string[];

  #regionCount: number;
  #next = 0;
  #pending: (string | (() => string))[] = [];

  constructor(component: object, regionCount: number) {
    associateDestroyableChild(component, this);
    this.#regionCount = regionCount;
    this.regions = this.#empty();
  }

  #empty() {
    return Array.from({ length: this.#regionCount }, () => '');
  }

  /** A function gives its text once it's time to announce it. */
  announce(message: string | (() => string)) {
    if (!message) {
      return;
    }

    this.#pending.push(message);
    void this.flush.perform();
  }

  /**
   * Takes back what was announced, or is about to be, once it no longer holds.
   * With one region, the same message is read again only after this.
   */
  clear() {
    this.#pending = [];
    this.regions = this.#empty();
  }

  // 250 ms, as upstream: a focus change at the same time can drop it (NVDA).
  flush = task({ drop: true }, async () => {
    await timeout(250);
    const texts = this.#pending
      .map((message) => (typeof message === 'function' ? message() : message))
      .filter(Boolean);
    // Each once, as a chat that opens again can load several players.
    const text = [...new Set(texts)].join(' ');

    this.#pending = [];

    if (!text) {
      return;
    }

    this.regions = this.regions.map((_, index) =>
      index === this.#next ? text : '',
    );
    this.#next = (this.#next + 1) % this.regions.length;
  });
}

/**
 * The announcer of the chat around a component, whose messages it joins
 * instead of speaking at the same time.
 */
export const AnnouncerContext = new Context<Announcer>('Announcer');
