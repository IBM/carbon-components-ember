/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

// Brings rendered markdown up to date in place, as upstream's Lit rendering
// does, so the nodes that stay keep their focus, selection and state while
// the content streams, and a block's host is never taken out of the page.

/** Where `morph` puts each block's host: its placeholder in the new HTML. */
export type MorphHosts = Map<Node, Element>;

function isSameKind(live: Node, next: Node): boolean {
  if (live.nodeType !== next.nodeType) {
    return false;
  }

  if (live.nodeType !== Node.ELEMENT_NODE) {
    return true;
  }

  const element = next as Element;

  return (
    (live as Element).localName === element.localName &&
    (live as Element).namespaceURI === element.namespaceURI
  );
}

function syncAttributes(live: Element, next: Element): void {
  for (const attribute of [...live.attributes]) {
    if (!next.hasAttributeNS(attribute.namespaceURI, attribute.localName)) {
      live.removeAttributeNode(attribute);
    }
  }

  for (const { namespaceURI, localName, name, value } of next.attributes) {
    if (live.getAttributeNS(namespaceURI, localName) !== value) {
      // Without a namespace, `setAttributeNS` throws on a colon (`xml:id`).
      if (namespaceURI === null) {
        live.setAttribute(name, value);
      } else {
        live.setAttributeNS(namespaceURI, name, value);
      }
    }
  }
}

// Keeps a moved host's state where the browser can (`moveBefore`).
function move(parent: ParentNode & Node, node: Node, before: Node | null) {
  if ('moveBefore' in parent && parent.isConnected && node.isConnected) {
    parent.moveBefore(node, before);
  } else {
    parent.insertBefore(node, before);
  }
}

function placeHosts(node: Node, hosts: MorphHosts): void {
  for (const [placeholder, host] of hosts) {
    if (node.contains(placeholder)) {
      move(placeholder.parentNode!, host, placeholder);
      placeholder.parentNode!.removeChild(placeholder);
    }
  }
}

function update(
  live: Node,
  next: Node,
  hosts: MorphHosts,
  isHost: (node: Node) => boolean,
): void {
  if (live.nodeType !== Node.ELEMENT_NODE) {
    if (live.nodeValue !== next.nodeValue) {
      live.nodeValue = next.nodeValue;
    }

    return;
  }

  syncAttributes(live as Element, next as Element);
  morph(live as Element, next as Element, hosts, isHost);
}

/**
 * Makes `live`'s children match `next`'s, moving `next`'s nodes in where
 * `live` has nothing of the same kind. A node `isHost` accepts is never
 * updated: it goes where `hosts` places it, or is removed.
 */
export function morph(
  live: ParentNode & Node,
  next: ParentNode & Node,
  hosts: MorphHosts,
  isHost: (node: Node) => boolean,
): void {
  let current = live.firstChild;

  for (const node of [...next.childNodes]) {
    const host = hosts.get(node);

    if (host) {
      if (host === current) {
        current = current.nextSibling;
      } else {
        move(live, host, current);
      }
    } else if (current && !isHost(current) && isSameKind(current, node)) {
      update(current, node, hosts, isHost);
      current = current.nextSibling;
    } else {
      live.insertBefore(node, current);
      placeHosts(node, hosts);
      // `current` may be a host that just moved into `node`.
      current = node.nextSibling;
    }
  }

  const placed = new Set<Node>(hosts.values());

  while (current) {
    const after: ChildNode | null = current.nextSibling;

    // A host still here moves once its placeholder is reached.
    if (!placed.has(current)) {
      live.removeChild(current);
    }

    current = after;
  }
}

type Changeable = HTMLInputElement | HTMLDetailsElement;

const CHANGEABLE = 'input[type="checkbox"], input[type="radio"], details';

// What each one was rendered with, to tell what the user changed since.
const renderedStates = new WeakMap<Changeable, boolean>();

function stateOf(element: Changeable): boolean {
  return element instanceof HTMLDetailsElement ? element.open : element.checked;
}

function textOf(element: Changeable): string {
  const text =
    element instanceof HTMLDetailsElement
      ? element.querySelector(':scope > summary')
      : element.closest('label');

  return text?.textContent?.trim() ?? '';
}

function changeables(
  root: ParentNode,
  byText: boolean,
  isInBlock: (node: Node) => boolean,
): Map<string, Changeable> {
  const found = new Map<string, Changeable>();
  const counts = new Map<string, number>();

  for (const element of root.querySelectorAll<Changeable>(CHANGEABLE)) {
    if (isInBlock(element)) {
      continue;
    }

    const name = `${element.localName} ${byText ? textOf(element) : ''}`;
    const count = counts.get(name) ?? 0;

    counts.set(name, count + 1);
    found.set(`${count} ${name}`, element);
  }

  return found;
}

/**
 * Runs `update`, which morphs `root`, and keeps what the user checked or
 * opened in it. `morph` reuses the element in the same place, so when the
 * content was only `appended` to, an item is the one in its place, and
 * otherwise the one with its text. `isDecided` says which take the state
 * they're rendered with, whatever the user did.
 */
export function keepUserState(
  root: ParentNode,
  appended: boolean,
  isInBlock: (node: Node) => boolean,
  isDecided: (element: Element) => boolean,
  update: () => void,
): void {
  const changed = new Map<string, boolean>();

  for (const [key, element] of changeables(root, !appended, isInBlock)) {
    if (stateOf(element) !== renderedStates.get(element)) {
      changed.set(key, stateOf(element));
    }
  }

  update();

  for (const [key, element] of changeables(root, !appended, isInBlock)) {
    const isDetails = element instanceof HTMLDetailsElement;
    const rendered = isDetails ? element.open : element.defaultChecked;
    const state = isDecided(element)
      ? rendered
      : (changed.get(key) ?? rendered);

    renderedStates.set(element, rendered);

    if (isDetails) {
      element.open = state;
    } else {
      element.checked = state;
    }
  }
}
