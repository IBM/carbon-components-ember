/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

/**
 * A value scoped to part of the page, as a React context is. A provider marks
 * where its scope starts, and ends unless an element holds it, with empty text
 * nodes. A consumer renders one too, and finds the nearest provider by walking
 * back through the DOM from it while rendering, so neither adds an element.
 * It needs the DOM it renders into: with server-side rendering there's no
 * document to make markers in, and with rehydration Glimmer keeps the server's
 * nodes instead, so consumers find no provider.
 */
export class Context<T> {
  declare private readonly type: T;
  /** What it's for, to tell contexts apart while debugging. */
  readonly name: string;

  constructor(name: string) {
    this.name = name;
  }
}

interface Scope {
  context: Context<unknown>;
  read: () => unknown;
}

const starts = new WeakMap<Node, Scope>();
// Each end marker's start, to skip a scope that ended.
const ends = new WeakMap<Node, Node>();
// Where each block rendered elsewhere was invoked.
const bridges = new WeakMap<Node, Node>();

// What a lookup from each node it walked found, so the lookup of the next
// sibling, or of what renders in it, stops there instead of walking every
// sibling again. It's dropped once the code running now finishes, as nodes
// can move after that.
let resolved:
  WeakMap<Node, Map<Context<unknown>, Scope | undefined>> | undefined;

function resolvedNow() {
  if (!resolved) {
    resolved = new WeakMap();
    queueMicrotask(() => {
      resolved = undefined;
    });
  }

  return resolved;
}

function createMarker(): Text | undefined {
  return globalThis.document?.createTextNode('');
}

// The node before this one on the way out through what's around it: past a
// scope that ended, and from a block rendered elsewhere to where it was invoked.
function before(node: Node): Node | null {
  const from = ends.get(node) ?? bridges.get(node) ?? node;

  return from.previousSibling ?? from.parentNode;
}

function lookup(context: Context<unknown>, from: Node): Scope | undefined {
  const cache = resolvedNow();
  const walked: Node[] = [];
  let node: Node | null = from;
  let scope: Scope | undefined;

  while (node) {
    const known = cache.get(node);

    if (known?.has(context)) {
      scope = known.get(context);
      break;
    }

    const start = starts.get(node);

    if (start?.context === context) {
      scope = start;
      break;
    }

    walked.push(node);
    node = before(node);
  }

  for (const node of walked) {
    let known = cache.get(node);

    if (!known) {
      known = new Map();
      cache.set(node, known);
    }

    known.set(context, scope);
  }

  return scope;
}

/**
 * The nearest provider's value from where a node is in the page, for a
 * modifier. To read it while rendering, use a `ContextConsumer`.
 */
export function readContext<T>(context: Context<T>, from: Node): T | undefined {
  return lookup(context, from)?.read() as T | undefined;
}

/**
 * Provides a value to what renders after `start`: render it first inside the
 * element that holds the scope, or render `end` after the scope too.
 */
export class ContextProvider<T> {
  readonly start = createMarker();
  readonly end = createMarker();

  constructor(context: Context<T>, read: () => T) {
    if (this.start && this.end) {
      starts.set(this.start, { context, read });
      ends.set(this.end, this.start);
    }
  }
}

/**
 * Reads the nearest provider's value from where `marker` renders, so render
 * the marker before anything whose render reads `value`.
 */
export class ContextConsumer<T> {
  readonly marker = createMarker();
  readonly #context: Context<T>;
  #scope?: Scope | null;

  constructor(context: Context<T>) {
    this.#context = context;
  }

  /** The nearest provider's value, or `undefined` outside every one. */
  get value(): T | undefined {
    // The providers around a rendered node don't change. One moved after it
    // renders keeps them, unless it's in a block that a ContextBridge carries.
    if (this.#scope === undefined && this.marker?.parentNode) {
      this.#scope = lookup(this.#context, this.marker) ?? null;
    }

    return this.#scope?.read() as T | undefined;
  }
}

/**
 * Carries the providers around a block rendered elsewhere, or an element moved
 * elsewhere, into it, as React's context goes through portals. Render `outer`
 * where the block is invoked, `(start)` first inside it and, unless an element
 * holds the block, `(end)` last.
 */
export class ContextBridge {
  readonly outer: Node | undefined;
  #first?: Text;
  #last?: Text;

  constructor(outer: Node | undefined = createMarker()) {
    this.outer = outer;
  }

  /** The block's first node, as it last rendered. */
  get first(): Text | undefined {
    return this.#first;
  }

  /** The block's last node, as it last rendered. */
  get last(): Text | undefined {
    return this.#last;
  }

  /**
   * Whether `node` is in the block, as it's rendered now, or in one that
   * something in it rendered elsewhere.
   */
  holds = (node: Node): boolean => {
    for (let at: Node | null = node; at; at = before(at)) {
      if (at === this.#first) {
        return true;
      }
    }

    return false;
  };

  // New nodes each time the block renders: Glimmer clears a block rendered
  // elsewhere once its replacement has rendered, from its first node to its
  // last, and only if the first is still where it was.
  start = (): Text | undefined => {
    const first = createMarker();

    if (first && this.outer) {
      bridges.set(first, this.outer);
    }

    this.#first = first;

    return first;
  };

  // What renders after the block skips it.
  end = (): Text | undefined => {
    const last = createMarker();

    if (last && this.#first) {
      ends.set(last, this.#first);
    }

    this.#last = last;

    return last;
  };
}
