/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { tracked } from '@glimmer/tracking';

import type { Editor } from '@tiptap/core';
import type { TokenChipAttrs } from './token-chip.ts';
import type { SuggestionItem } from './types.ts';

/** A chip in the editor, and the element its content goes in. */
export interface TokenHost {
  element: HTMLElement;
  type: 'mention' | 'command';
  item: SuggestionItem;
  attrs: TokenChipAttrs;
}

/** The chips in one `PromptLine`, which renders its `renderCustomToken` block into each. */
export class TokenHosts {
  @tracked current: readonly TokenHost[] = [];

  #hosts = new Set<TokenHost>();

  add(host: TokenHost) {
    this.#hosts.add(host);
    this.#publish();
  }

  delete(host: TokenHost) {
    this.#hosts.delete(host);
    this.#publish();
  }

  // Only writes `current`: chips come and go in modifiers, which would re-run
  // for what they read.
  #publish() {
    this.current = [...this.#hosts];
  }
}

const hostsByEditor = new WeakMap<Editor, TokenHosts>();

export function setTokenHosts(editor: Editor, hosts: TokenHosts) {
  hostsByEditor.set(editor, hosts);
}

export function getTokenHosts(editor: Editor): TokenHosts | undefined {
  return hostsByEditor.get(editor);
}
