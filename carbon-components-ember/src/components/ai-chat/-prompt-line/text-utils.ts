/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { JSONContent } from '@tiptap/core';

/**
 * Ported from `@carbon/ai-chat-components`' `tiptap/json-utils.ts`, trimmed
 * to what this port needs. `import type` only, so the eagerly loaded textarea
 * controller can use these functions without a real `@tiptap/core` import.
 */

/**
 * Build a paragraph-per-line JSONContent doc from a plain-text string — the
 * inverse of {@link getRawText} for plain text. Used to seed the rich editor
 * losslessly from the textarea's value when `@rich` upgrades the surface
 * mid-session.
 */
export function textToDoc(text: string): JSONContent {
  return {
    type: 'doc',
    content: text
      .split('\n')
      .map((line) =>
        line
          ? { type: 'paragraph', content: [{ type: 'text', text: line }] }
          : { type: 'paragraph' },
      ),
  };
}

/**
 * Project a JSONContent doc to a plain-text string — the inverse of
 * {@link textToDoc}. Paragraph boundaries become `"\n"` (excluding the
 * trailing one); `hardBreak` nodes contribute `"\n"`.
 */
export function getRawText(json: JSONContent): string {
  const parts: string[] = [];

  collect(json, parts, { count: 0 });

  return parts.join('');
}

/** The text of `@content`, which may be a document. */
export function toText(content: string | JSONContent): string {
  return typeof content === 'string' ? content : getRawText(content);
}

function collect(
  node: JSONContent,
  out: string[],
  paragraphIndex: { count: number },
) {
  switch (node.type) {
    case 'text':
      out.push(node.text ?? '');

      return;
    case 'hardBreak':
      out.push('\n');

      return;
    case 'paragraph':
      if (paragraphIndex.count > 0) {
        out.push('\n');
      }

      paragraphIndex.count += 1;
      node.content?.forEach((child) => collect(child, out, paragraphIndex));

      return;
    case 'doc':
      node.content?.forEach((child) => collect(child, out, paragraphIndex));

      return;
    default: {
      // Atom nodes like mention/command — pull `value` (or `label`) off attrs.
      const attrs = (node.attrs ?? {}) as Record<string, unknown>;
      const value = typeof attrs['value'] === 'string' ? attrs['value'] : null;
      const label = typeof attrs['label'] === 'string' ? attrs['label'] : null;

      if (value !== null || label !== null) {
        out.push(value ?? label ?? '');

        return;
      }

      node.content?.forEach((child) => collect(child, out, paragraphIndex));
    }
  }
}

/**
 * `node` with its text in place of each node inside it that `isKnown` turns
 * down, such as a mention in an editor without `carbonMention`.
 */
export function keepKnownNodes(
  node: JSONContent,
  isKnown: (type: string | undefined) => boolean,
): JSONContent {
  if (!node.content) {
    return node;
  }

  const content = node.content.flatMap((child) => {
    if (isKnown(child.type)) {
      return [keepKnownNodes(child, isKnown)];
    }

    const text = getRawText(child);

    if (node.type === 'doc') {
      return textToDoc(text).content ?? [];
    }

    return text ? [{ type: 'text', text }] : [];
  });

  return { ...node, content };
}
