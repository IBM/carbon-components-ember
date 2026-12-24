import type { NormalizedNode } from './normalize-dom.mjs';

export interface Difference {
  path: string;
  kind: string;
  detail: unknown;
}

/** An entry in known-differences.json or accepted-differences.json. */
export interface KnownDifference {
  path: string;
  reason: string;
  variant?: string | string[];
  /** Matches everything inside the element at `path` too. */
  inside?: boolean;
  /** For the path `look`: a selector for what to leave out of both sides. */
  without?: string;
}

/** Returns a flat array of the differences between the two trees. */
export function diffNormalized(
  reactTree: NormalizedNode | null,
  emberTree: NormalizedNode | null,
): Difference[];

/** Records the comparisons from now on as `scope`'s. */
export function compareIn(scope: unknown): void;

/** A component's entries in the given differences files. */
export function differencesFor(
  component: string,
  ...files: Record<string, KnownDifference[]>[]
): KnownDifference[];

/** Drops the differences the given entries document for this variant. */
export function applyKnownDifferences(
  differences: Difference[],
  knownDifferences: KnownDifference[],
  variant: string,
): Difference[];

/** Selects what the given entries leave out of how a variant looks. */
export function lookExceptions(
  knownDifferences: KnownDifference[],
  variant: string,
): string;

/** React's tree with our values for the styles the given entries document. */
export function withDocumentedStyles<Tree extends NormalizedNode | null>(
  reactTree: Tree,
  emberTree: NormalizedNode | null,
  knownDifferences: KnownDifference[],
  variant: string,
): Tree;

/**
 * The entries that document nothing, of the components `scope` compared and
 * of those `owns` says it compares. Forgets what `scope` compared.
 */
export function takeStaleDifferences(
  scope: unknown,
  files: Record<string, KnownDifference[]>[],
  owns?: (component: string) => boolean,
): {
  component: string;
  path: string;
  variant?: string | string[];
  matches: 'nothing' | 'only what another entry matches';
}[];
