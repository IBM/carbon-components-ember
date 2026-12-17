/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';

/** A message's arguments, as ICU messages and formatjs take them. */
export type MessageValues = Record<
  string,
  string | number | boolean | undefined
>;

export interface I18nOptions {
  /**
   * The locale the app renders in, a BCP 47 tag such as `de-DE`. Components
   * call it while they render, so a change to tracked state it reads
   * re-renders them.
   */
  locale?: () => string | undefined;
  /**
   * The app's text for one of Carbon's messages, or `undefined` to keep
   * Carbon's English. `id` is namespaced (`carbon.number-input.increment.number`),
   * `values` are the message's arguments, and `defaultMessage` is the English
   * text, already formatted. `carbon-components-ember/translations/en.json`
   * lists every message. Components call it while they render, as `locale`.
   */
  translate?: (
    id: string,
    values: MessageValues | undefined,
    defaultMessage: string,
  ) => string | undefined;
}

/**
 * The app's translations for Carbon's messages, and its locale. `configure`
 * it when the app starts. A component's `@translateWithId` and text
 * arguments still win over it.
 */
export default class I18nService extends Service {
  #options = tracked<I18nOptions | undefined>(undefined);

  /** Replaces the options. */
  configure(options: I18nOptions) {
    this.#options.value = options;
  }

  /** The app's locale, if it gave one. */
  get locale() {
    return this.#options.value?.locale?.();
  }

  /** The app's text for a message, or its English `defaultMessage`. */
  translate(
    id: string,
    values: MessageValues | undefined,
    defaultMessage: string,
  ) {
    return (
      this.#options.value?.translate?.(id, values, defaultMessage) ??
      defaultMessage
    );
  }
}
