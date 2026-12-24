/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';
import { Context, readContext } from '../../utils/context.ts';

import type { TextDir } from '../text.gts';

/**
 * Returns the direction of a text. It gets the text, or a list where elements
 * divide it: the texts between them. `Hello {{name}}` is one text, where Carbon
 * React passes a list of two.
 */
export type GetTextDirection = (text: string | string[]) => TextDir;

export interface TextDirectionScope {
  direction: TextDir;
  getTextDirection?: GetTextDirection;
  /** Where the scope starts in the page. */
  start?: Node;
}

/**
 * The direction around a `Text`, as Carbon React's `TextDirectionContext`: the
 * nearest `Text`'s or `TextDirection`'s.
 */
export const TextDirectionContext = new Context<TextDirectionScope>(
  'TextDirection',
);

/**
 * The `dir` a text with this direction needs: none where the one around it is
 * the same, unless something in between, rendered in `parent`, has its own.
 */
export function neededDir(
  direction: TextDir,
  around: TextDirectionScope | undefined,
  parent: Element | null | undefined,
): TextDir | undefined {
  if (direction === 'auto' || direction !== around?.direction) {
    return direction;
  }

  const closest = parent?.closest('[dir]');
  const isBetween =
    closest &&
    around.start &&
    around.start.compareDocumentPosition(closest) &
      Node.DOCUMENT_POSITION_FOLLOWING;

  return isBetween ? direction : undefined;
}

// The texts right in an element, divided by the elements in it, as Carbon React
// finds them in `children`: without the line breaks and indentation of the
// template they're in.
function textIn(element: Element): string | string[] {
  const texts = [''];

  for (const node of element.childNodes) {
    if (node instanceof Text) {
      texts.push((texts.pop() ?? '') + node.data);
    } else if (node instanceof Element) {
      texts.push('');
    }
  }

  const trimmed = texts
    .filter((text) => text.trim() !== '')
    .map((text) =>
      text.replace(/^\s*\n\s*|\s*\n\s*$/g, '').replace(/\s*\n\s*/g, ' '),
    );

  return trimmed.length === 1 ? (trimmed[0] ?? '') : trimmed;
}

/**
 * Calls back with an element's text, now and when it changes, until the
 * function it returns is called. Nothing tells a component that text in its
 * block changed, so this watches the DOM. Use it only for `getTextDirection`.
 */
export function watchText(
  element: Element,
  callback: (text: string | string[]) => void,
): () => void {
  let last: string | undefined;

  const read = () => {
    const text = textIn(element);
    const key = JSON.stringify(text);

    if (key !== last) {
      last = key;
      callback(text);
    }
  };

  const observer = new MutationObserver(read);

  read();
  observer.observe(element, {
    childList: true,
    characterData: true,
    subtree: true,
  });

  return () => observer.disconnect();
}

/**
 * Lets the `getTextDirection` of a `TextDirection` around it decide an
 * element's `dir`, if it has one. It goes on each `dir="auto"` element of a
 * component that Carbon React renders with `Text`, which costs more than an
 * element.
 */
export const followTextDirection = modifier((element: HTMLElement) => {
  const around = readContext(TextDirectionContext, element);
  const getTextDirection = around?.getTextDirection;

  if (!getTextDirection || !element.hasAttribute('dir')) {
    return;
  }

  // A caller's own `dir`, or the component's `auto`.
  const own = element.getAttribute('dir') ?? 'auto';

  // Always set, where Carbon React leaves out one the `TextDirection` has: a
  // `Text` inside then knows not to rely on it.
  const stop = watchText(element, (text) => {
    element.setAttribute('dir', getTextDirection(text));
  });

  return () => {
    stop();
    element.setAttribute('dir', own);
  };
});
