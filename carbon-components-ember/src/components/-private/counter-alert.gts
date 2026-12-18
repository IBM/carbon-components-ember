/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { rawTimeout, task } from 'ember-concurrency';
import { modifier } from 'ember-modifier';

/** The arguments a counter's messages get. */
export interface CounterTranslationArgs {
  count: number;
  maxCount: number;
}

/**
 * What a field announces as its count nears `maxCount`, as Carbon React's
 * `getAnnouncement`: how many are left, from ten, then that the limit is
 * reached.
 */
export function counterAnnouncement<Id extends string>(
  count: number,
  maxCount: number | undefined,
  ids: { remaining: Id; maxReached: Id },
  t: (id: Id, args: CounterTranslationArgs) => string,
): string | undefined {
  if (maxCount === undefined) {
    return undefined;
  }

  const remaining = maxCount - count;

  if (remaining > 10) {
    return undefined;
  }

  return remaining > 0
    ? t(ids.remaining, { count: remaining, maxCount })
    : t(ids.maxReached, { count: maxCount, maxCount });
}

export interface CounterAlertSignature {
  Element: HTMLSpanElement;
  Args: {
    message?: string;
    /** How long a new message waits, in milliseconds. */
    delay: number;
  };
}

/**
 * The alert that announces a field's counter messages, as Carbon React's
 * TextInput and TextArea do: a new message empties it and shows after
 * `@delay`, so screen readers read it out again.
 */
export default class CounterAlert extends Component<CounterAlertSignature> {
  #announced?: string;

  // rawTimeout, not timeout: settled() mustn't wait for an announcement.
  announce = task(
    { restartable: true },
    async (element: HTMLElement, message: string, delay: number) => {
      element.textContent = '';
      await rawTimeout(delay);
      element.textContent = message;
      this.#announced = message;
    },
  );

  update = modifier(
    (
      element: HTMLSpanElement,
      [message, delay]: [message: string | undefined, delay: number],
    ) => {
      if (message && message !== this.#announced) {
        void this.announce.perform(element, message, delay);

        return;
      }

      void this.announce.cancelAll();
      element.textContent = message ?? '';
    },
  );

  <template>
    <span
      role="alert"
      aria-live="assertive"
      aria-atomic="true"
      ...attributes
      {{this.update @message @delay}}
    ></span>
  </template>
}
