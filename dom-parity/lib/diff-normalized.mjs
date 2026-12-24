/**
 * Diffs two trees produced by `normalizeElement` (see normalize-dom.mjs)
 * and returns a flat list of differences. Each difference carries a `path`
 * (e.g. `div > svg[1].classes[cds--icon]`) so a gap can be documented by an
 * entry in known-differences.json or accepted-differences.json rather than by
 * skipping the whole component. Elements whose tags differ are still
 * compared, so an entry for the tag doesn't hide what's inside.
 */

function describeNode(node) {
  if (!node) return '(missing)';
  if (node.type === 'text') return `text("${node.text}")`;
  return node.tag;
}

function diffArray(prefix, key, a, b, out) {
  const aSet = new Set(a);
  const bSet = new Set(b);
  for (const value of a) {
    if (!bSet.has(value)) {
      out.push({
        path: `${prefix}.${key}[${value}]`,
        kind: `${key}-missing`,
        detail: value,
      });
    }
  }
  for (const value of b) {
    if (!aSet.has(value)) {
      out.push({
        path: `${prefix}.${key}[${value}]`,
        kind: `${key}-extra`,
        detail: value,
      });
    }
  }
}

function diffRecord(prefix, key, a, b, out) {
  const aKeys = Object.keys(a);
  const bKeys = Object.keys(b);
  for (const k of aKeys) {
    if (!(k in b)) {
      out.push({
        path: `${prefix}.${key}.${k}`,
        kind: `${key}-missing`,
        detail: a[k],
      });
    } else if (JSON.stringify(a[k]) !== JSON.stringify(b[k])) {
      out.push({
        path: `${prefix}.${key}.${k}`,
        kind: `${key}-value`,
        detail: { react: a[k], ember: b[k] },
      });
    }
  }
  for (const k of bKeys) {
    if (!(k in a)) {
      out.push({
        path: `${prefix}.${key}.${k}`,
        kind: `${key}-extra`,
        detail: b[k],
      });
    }
  }
}

function diffNode(react, ember, path, out) {
  if (!react || !ember) {
    if (react !== ember) {
      out.push({
        path,
        kind: 'node-presence',
        detail: { react: describeNode(react), ember: describeNode(ember) },
      });
    }
    return;
  }

  if (react.type !== ember.type) {
    out.push({
      path,
      kind: 'node-type',
      detail: { react: react.type, ember: ember.type },
    });
    return;
  }

  if (react.type === 'text') {
    if (react.text !== ember.text) {
      out.push({
        path,
        kind: 'text',
        detail: { react: react.text, ember: ember.text },
      });
    }
    if (react.whitespace !== ember.whitespace) {
      out.push({
        path: `${path}.whitespace`,
        kind: 'whitespace',
        detail: {
          react: react.whitespace ?? 'none',
          ember: ember.whitespace ?? 'none',
        },
      });
    }
    return;
  }

  if (react.tag !== ember.tag) {
    out.push({
      path,
      kind: 'tag',
      detail: { react: react.tag, ember: ember.tag },
    });
  }

  if (react.whitespaceAround !== ember.whitespaceAround) {
    out.push({
      path: `${path}.whitespaceAround`,
      kind: 'whitespace',
      detail: {
        react: react.whitespaceAround ?? 'none',
        ember: ember.whitespaceAround ?? 'none',
      },
    });
  }

  diffArray(path, 'classes', react.classes, ember.classes, out);
  diffRecord(path, 'attributes', react.attributes, ember.attributes, out);
  diffRecord(path, 'style', react.style, ember.style, out);

  const max = Math.max(react.children.length, ember.children.length);
  for (let i = 0; i < max; i++) {
    const childPath = `${path} > ${describeNode(react.children[i] ?? ember.children[i])}[${i}]`;
    diffNode(
      react.children[i] ?? null,
      ember.children[i] ?? null,
      childPath,
      out,
    );
  }
}

/** Returns a flat array of `{ path, kind, detail }` differences. */
export function diffNormalized(reactTree, emberTree) {
  const out = [];
  diffNode(
    reactTree,
    emberTree,
    reactTree?.tag ?? emberTree?.tag ?? 'root',
    out,
  );
  return out;
}

// What `takeStaleDifferences` checks, per scope: the components compared, and
// the entries that matched each difference.
const scopes = new Map();
let currentScope;

/** Records the comparisons from now on as `scope`'s. */
export function compareIn(scope) {
  currentScope = scope;
}

function comparisonsIn(scope) {
  if (!scopes.has(scope)) {
    scopes.set(scope, { components: new Set(), hits: [] });
  }

  return scopes.get(scope);
}

/**
 * A component's entries in the given differences files: known-differences.json
 * holds the gaps still to close, accepted-differences.json the deliberate ones.
 */
export function differencesFor(component, ...files) {
  comparisonsIn(currentScope).components.add(component);

  return files.flatMap((file) => file[component] ?? []);
}

/**
 * Filters out the differences the given entries document for a variant. An
 * entry matches the difference at its `path`, and an entry for an element's
 * `classes`, `attributes` or `style` matches each of them. One with `inside`
 * matches everything inside its element as well. It either carries no
 * `variant` (applies to every variant of the component) or names this
 * `variant`, alone or in a list.
 */
export function applyKnownDifferences(differences, knownDifferences, variant) {
  const applicable = entriesFor(knownDifferences, variant);
  const { hits } = comparisonsIn(currentScope);

  return differences.filter((diff) => {
    const matching = applicable.filter((known) => matches(known, diff.path));

    if (matching.length > 0) {
      hits.push(matching);
    }

    return matching.length === 0;
  });
}

/**
 * Selects what the given entries leave out of how a variant looks, with their
 * `without`. An entry for the path `look` matches only with one.
 */
export function lookExceptions(knownDifferences, variant) {
  return entriesFor(knownDifferences, variant)
    .filter(({ path, without }) => path === 'look' && without)
    .map(({ without }) => without)
    .join(', ');
}

/**
 * React's tree with our values for the styles the given entries document for
 * a variant, on the elements where we set any: those are measured, which jsdom
 * can't do, so React's own say nothing about how it looks. An entry's `inside`
 * doesn't count: it's for markup that differs, whose elements don't pair up.
 */
export function withDocumentedStyles(
  reactTree,
  emberTree,
  knownDifferences,
  variant,
) {
  const applicable = entriesFor(knownDifferences, variant);

  const visit = (react, ember, path) => {
    if (react?.type !== 'element' || ember?.type !== 'element') return react;

    const documented = (name) =>
      applicable.some((known) =>
        matches({ path: known.path }, `${path}.style.${name}`),
      );
    const ours = Object.entries(ember.style).filter(([name]) =>
      documented(name),
    );
    const theirs = Object.entries(react.style).filter(
      ([name]) => ours.length === 0 || !documented(name),
    );

    return {
      ...react,
      style: Object.fromEntries([...theirs, ...ours]),
      children: react.children.map((child, i) =>
        visit(
          child,
          ember.children[i],
          `${path} > ${describeNode(child)}[${i}]`,
        ),
      ),
    };
  };

  return visit(reactTree, emberTree, reactTree?.tag);
}

/**
 * The entries that document nothing, of the components `scope` compared and
 * of those `owns` says it compares: they match no difference, or only
 * differences other entries match too. Of entries matching the same
 * differences, all but the first are listed, so deleting every one listed
 * leaves each difference documented. Forgets what `scope` compared.
 */
export function takeStaleDifferences(scope, files, owns = () => false) {
  const { components, hits } = comparisonsIn(scope);

  scopes.delete(scope);
  files
    .flatMap((file) => Object.keys(file))
    .filter(owns)
    .forEach((component) => components.add(component));

  const entries = [...components].flatMap((component) =>
    files.flatMap((file) =>
      (file[component] ?? []).map((entry) => ({ component, entry })),
    ),
  );
  const stale = new Set();

  // Last to first: an entry goes when another left matches each of its
  // differences, so the first of those matching the same ones stays.
  for (const { entry } of [...entries].reverse()) {
    const documentedElsewhere = hits
      .filter((hit) => hit.includes(entry))
      .every((hit) =>
        hit.some((other) => other !== entry && !stale.has(other)),
      );

    if (documentedElsewhere) {
      stale.add(entry);
    }
  }

  return entries
    .filter(({ entry }) => stale.has(entry))
    .map(({ component, entry }) => ({
      component,
      path: entry.path,
      variant: entry.variant,
      matches: hits.some((hit) => hit.includes(entry))
        ? 'only what another entry matches'
        : 'nothing',
    }));
}

function entriesFor(knownDifferences, variant) {
  return knownDifferences.filter(
    (known) => !known.variant || [known.variant].flat().includes(variant),
  );
}

function matches({ path: knownPath, inside, without }, path) {
  if (knownPath === 'look' && !without) return false;
  if (knownPath === path) return true;
  if (inside && path.startsWith(`${knownPath} > `)) return true;
  return (
    /\.(classes|attributes|style)$/.test(knownPath) &&
    (path.startsWith(`${knownPath}.`) || path.startsWith(`${knownPath}[`))
  );
}
