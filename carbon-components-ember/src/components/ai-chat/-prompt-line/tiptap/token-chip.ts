/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { Node as PMNode } from '@tiptap/pm/model';
import type { NodeView } from '@tiptap/pm/view';
import type { TokenHost, TokenHosts } from './token-hosts.ts';
import type { SuggestionItem } from './types.ts';

/**
 * Ported from `@carbon/ai-chat-components`' `tiptap/token-node-view.ts` and
 * `tiptap/render-token-chip.ts`. Upstream's `renderCustomToken` is
 * `PromptLine`'s block of the same name: a chip shows its text until
 * `PromptLine` renders the block into its element, in place of the text.
 */
export interface TokenChipAttrs {
  /** Identifier of the item the chip came from. */
  id?: string;
  /** Text shown on the chip. */
  label?: string;
  /** String the chip contributes to the message text. Falls back to `label`. */
  value?: string;
  /** Trigger character prefixed onto the chip text (e.g. `/summarize` vs `summarize`). */
  trigger?: string | null;
}

/** The text a chip shows: its trigger, then its label or value. */
export function tokenChipText(attrs: TokenChipAttrs): string {
  const label = typeof attrs.label === 'string' ? attrs.label : null;
  const value = typeof attrs.value === 'string' ? attrs.value : null;
  const trigger = typeof attrs.trigger === 'string' ? attrs.trigger : '';

  return `${trigger}${label || value || ''}`;
}

/** The value a chip carries: its `value`, else its `label`, when they're strings. */
export function tokenRawValue(attrs: TokenChipAttrs): string {
  const value = typeof attrs.value === 'string' ? attrs.value : null;
  const label = typeof attrs.label === 'string' ? attrs.label : null;

  return value ?? label ?? '';
}

function createDefaultChip(attrs: TokenChipAttrs): HTMLElement {
  const chip = document.createElement('span');

  chip.textContent = tokenChipText(attrs);

  return chip;
}

export function renderTokenChip(
  attrs: TokenChipAttrs,
  type: string,
): HTMLElement {
  const dom = document.createElement('span');

  dom.setAttribute('contenteditable', 'false');
  dom.setAttribute('data-token-type', type);
  dom.setAttribute('data-token-context', 'composer');
  dom.setAttribute('data-raw-value', tokenRawValue(attrs));
  dom.className = 'cds-aichat--token';
  dom.appendChild(createDefaultChip(attrs));

  return dom;
}

/** Tiptap's `NodeView` for inline tokens (mentions, commands). */
export class CarbonTokenNodeView implements NodeView {
  dom: HTMLElement;
  #hosts: TokenHosts | undefined;
  #host: TokenHost;

  constructor(node: PMNode, item: SuggestionItem, hosts?: TokenHosts) {
    this.dom = renderTokenChip(node.attrs, node.type.name);
    this.#host = {
      element: this.dom,
      type: node.type.name as TokenHost['type'],
      item,
      attrs: node.attrs,
    };
    this.#hosts = hosts;
    hosts?.add(this.#host);
  }

  destroy() {
    this.#hosts?.delete(this.#host);
  }

  stopEvent(): boolean {
    return true;
  }

  ignoreMutation(): boolean {
    return true;
  }

  /** Atomic: PM does not track interior content. */
  get contentDOM(): null {
    return null;
  }
}
