/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { isDestroying } from '@ember/destroyable';
import { Announcer, AnnouncerContext } from '../-announcer.ts';
import { readContext } from '../../../utils/context.ts';
import { afterRender } from '../../../utils/after-render.ts';

/**
 * What a player says of its media: only the latest, as media that's soon ready
 * needn't be heard loading. Anywhere in a `SessionShell`, the chat says it, as
 * VoiceOver reads only one of two regions that change together.
 */
export class MediaStatus {
  readonly #component: object;
  readonly #own: Announcer;
  #chat?: Announcer;
  #message = '';

  constructor(component: object) {
    this.#component = component;
    this.#own = new Announcer(component, 1);
  }

  /** What the player's own live region says. */
  get regions(): string[] {
    return this.#own.regions;
  }

  /** Finds the chat around the player, from a modifier on `element`. */
  attach(element: Element): void {
    const chat = readContext(AnnouncerContext, element);
    const dialog = element.closest('dialog');
    // Nothing outside an open Modal is read, so not a chat the Modal is in.
    const isOutside =
      dialog !== null && readContext(AnnouncerContext, dialog) === chat;

    this.#chat = isOutside ? undefined : chat;
  }

  say(message: string): void {
    this.#message = message;

    if (this.#chat) {
      // After the message the player is in, which renders with it.
      afterRender(this.#component, () => this.#chat?.announce(this.#latest));

      return;
    }

    this.#own.clear();
    this.#own.announce(message);
  }

  clear(): void {
    this.#message = '';
    this.#own.clear();
  }

  #latest = (): string => (isDestroying(this.#component) ? '' : this.#message);
}
