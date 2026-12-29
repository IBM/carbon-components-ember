/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

// The sender's name, which an announcement starts with, what a player says
// itself, and controls.
const SKIPPED = [
  '.cds-aichat-message-byline',
  '.cds-aichat-audio-player__status',
  '.cds-aichat-video-player__status',
  '[aria-hidden="true"]',
  'button',
  '[role="button"]',
].join();

// Whose value isn't text to read.
const SILENT_INPUTS = new Set([
  'checkbox',
  'color',
  'hidden',
  'image',
  'password',
  'radio',
]);

/** What to announce of `node`, as upstream's `nodeToText`. */
export function spokenText(node: Node): string {
  if (node instanceof Text) {
    return node.data.replaceAll('\n', ' ').trim();
  }

  if (
    !(node instanceof Element) ||
    node.matches(SKIPPED) ||
    getComputedStyle(node).display === 'none'
  ) {
    return '';
  }

  return [
    node.getAttribute('aria-label')?.trim(),
    ownText(node),
    ...(node instanceof HTMLTextAreaElement
      ? []
      : Array.from(node.childNodes, spokenText)),
  ]
    .filter(Boolean)
    .join(' ');
}

function ownText(element: Element) {
  if (
    element instanceof HTMLTextAreaElement ||
    (element instanceof HTMLInputElement && !SILENT_INPUTS.has(element.type))
  ) {
    return element.value || element.placeholder;
  }

  return element instanceof HTMLImageElement ? element.alt : '';
}
