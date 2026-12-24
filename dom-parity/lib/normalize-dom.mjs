/**
 * Normalizes a rendered DOM subtree into a plain, JSON-serializable shape so
 * a React render (Node/jsdom) and an Ember render (real browser, via
 * ember-qunit's `render()`) can be diffed for structural/attribute parity.
 *
 * Only standard DOM APIs are used (nodeType, attributes, childNodes,
 * classList) so this file works unmodified in both jsdom and a real
 * browser - do not import anything environment-specific here.
 */

// Attributes whose mere presence is the signal, not their string value.
// React omits `disabled={false}` entirely; Ember/HTML may render
// `disabled=""` or `disabled="disabled"` for a true value - normalize both
// sides to "attribute present" and drop it entirely when false/absent so
// the two conventions compare equal.
const BOOLEAN_ATTRIBUTES = new Set([
  'disabled',
  'checked',
  'required',
  'readonly',
  'hidden',
  'multiple',
  'selected',
  'autofocus',
]);

// Attributes that reference one or more `id` values elsewhere in the
// document. Their value is a (possibly space-separated) list of ids that
// must be rewritten through the same id -> canonical-token map as the ids
// themselves, so a real link (e.g. aria-describedby pointing at a live id)
// still compares equal even though the concrete generated id differs
// between frameworks.
const ID_REF_ATTRIBUTES = new Set([
  'aria-labelledby',
  'aria-describedby',
  'aria-controls',
  'aria-owns',
  'aria-activedescendant',
  'aria-flowto',
  'aria-details',
  'aria-errormessage',
  'for',
  'headers',
  'list',
]);

// Inputs whose `value` property is what they show, and the attribute only its
// default. React writes both; Glimmer sets only the property.
const LIVE_VALUE_TYPES = new Set([
  'text',
  'search',
  'url',
  'tel',
  'email',
  'password',
  'number',
  'range',
  'date',
  'month',
  'week',
  'time',
  'datetime-local',
  'color',
]);

// A generated id referred to from outside the subtree, such as a closed
// toggletip's content's: React's `useId` (`_r_1_`, or `:r1:` and `«r1»`
// before React 19.1), Ember's `guidFor` (`ember12`, not `member1`) and AI
// Chat's random transcript ids can't match, so only the fact that it's
// dangling is compared. Any other id keeps its value.
const GENERATED_ID =
  /_r_[\da-z]+_|:r[\da-z]+:|«r[\da-z]+»|(?<![\da-z])ember\d+(?![\da-z])|^transcript-content-[\da-z]+$/i;
const UNRESOLVED_ID = '#unresolved';

const unresolved = (id, ref) => (GENERATED_ID.test(id) ? UNRESOLVED_ID : ref);

const SVG_LINK_ATTRIBUTES = new Set(['href', 'xlink:href']);

function isElement(node) {
  return node && node.nodeType === 1;
}

function isText(node) {
  return node && node.nodeType === 3;
}

// jsdom serializes some declarations differently from browsers: it writes
// `-webkit-line-clamp: 2` as `line-clamp: 2 -webkit-legacy`, and drops a
// translate's zero `y`. Write both as Chrome does.
function normalizeDeclaration(prop, value) {
  const legacyClamp = /^(\S+) -webkit-legacy$/.exec(value);
  if (prop === 'line-clamp' && legacyClamp) {
    return ['-webkit-line-clamp', legacyClamp[1]];
  }
  if (prop === 'transform') {
    return [
      prop,
      value.replace(/\btranslate\(([^,()]+)\)/g, 'translate($1, 0px)'),
    ];
  }
  return [prop, value];
}

function parseStyle(styleValue) {
  const style = {};
  if (!styleValue) return style;
  for (const decl of styleValue.split(';')) {
    const idx = decl.indexOf(':');
    if (idx === -1) continue;
    const prop = decl.slice(0, idx).trim().toLowerCase();
    const value = decl.slice(idx + 1).trim();
    if (!prop || !value) continue;
    const [name, normalized] = normalizeDeclaration(prop, value);
    style[name] = normalized;
  }
  return style;
}

/**
 * Collects every `id` attribute in the subtree, in document order, and
 * returns a Map from the original id value to a canonical `#1`, `#2`, ...
 * token. Canonicalizing (rather than deleting) ids preserves the
 * information of *whether* something is id-referenced at all - a missing
 * aria-describedby link is a real parity bug, and simply stripping ids
 * would hide it.
 */
function collectIdMap(root, scope = root) {
  const map = new Map();
  let counter = 0;
  const walk = (node) => {
    if (!isElement(node)) return;
    // Don't index the test runner's own container ID (e.g. `ember-testing`).
    if (node.id === 'ember-testing' || node.id === 'ember-testing-container') {
      for (const child of node.childNodes) walk(child);
      return;
    }
    const id = node.getAttribute('id');
    if (id && !map.has(id)) {
      counter += 1;
      map.set(id, `#${counter}`);
    }
    for (const child of node.childNodes) walk(child);
  };
  walk(scope ?? root);
  return map;
}

function canonicalizeIdRefs(value, idMap) {
  return value
    .split(/\s+/)
    .filter(Boolean)
    .map((token) => idMap.get(token) ?? unresolved(token, token))
    .join(' ');
}

const HTML_NAMESPACE = 'http://www.w3.org/1999/xhtml';

function normalizeAttributes(el, idMap) {
  // Unlike HTML, SVG (and other foreign-content) attribute names are
  // case-sensitive (`viewBox`, `preserveAspectRatio`, `gradientTransform`,
  // ...) - a real browser ignores `viewbox` entirely. Only fold case for
  // elements in the HTML namespace, so a case bug on either side (e.g.
  // rendering `viewbox` instead of `viewBox`) still shows up as a diff
  // instead of silently normalizing to the same key on both sides.
  const isHtml = !el.namespaceURI || el.namespaceURI === HTML_NAMESPACE;
  const attributes = {};
  for (const attr of Array.from(el.attributes)) {
    const name = isHtml ? attr.name.toLowerCase() : attr.name;
    if (name.toLowerCase() === 'class' || name.toLowerCase() === 'style')
      continue;

    if (BOOLEAN_ATTRIBUTES.has(name)) {
      // Presence-only: a "false"/"" HTML boolean attribute is still
      // "present" per the HTML spec, so any non-absent value normalizes to
      // `true`. Genuinely absent attributes never reach this loop.
      attributes[name] = true;
      continue;
    }

    if (name === 'id') {
      attributes[name] = idMap.get(attr.value) ?? attr.value;
      continue;
    }

    if (ID_REF_ATTRIBUTES.has(name)) {
      attributes[name] = canonicalizeIdRefs(attr.value, idMap);
      continue;
    }

    if (!isHtml && name === 'd') {
      // Path data treats any whitespace alike, and @carbon/icons puts a tab
      // where @carbon/icons-react has a space.
      attributes[name] = attr.value.replace(/\s+/g, ' ').trim();
      continue;
    }

    if (!isHtml) {
      // SVG paints and gradients refer to ids as `url(#id)`, and links as
      // `#id`; other values starting with `#` are colors.
      const value = attr.value.replace(
        /url\(#([^)]+)\)/g,
        (ref, id) => `url(${idMap.get(id) ?? unresolved(id, `#${id}`)})`,
      );
      attributes[name] = SVG_LINK_ATTRIBUTES.has(name)
        ? value.replace(
            /^#(.+)$/,
            (ref, id) => idMap.get(id) ?? unresolved(id, ref),
          )
        : value;
      continue;
    }

    attributes[name] = attr.value;
  }
  if (el.localName === 'input') readLiveState(el, attributes);
  return attributes;
}

/**
 * Records what an input shows, from its properties: React mirrors `checked`
 * and `value` into the attributes, while Glimmer sets only the properties.
 * An empty value counts as none. `indeterminate` has no attribute at all.
 */
function readLiveState(input, attributes) {
  if (input.type === 'checkbox' || input.type === 'radio') {
    if (input.checked) {
      attributes.checked = true;
    } else {
      delete attributes.checked;
    }

    if (input.indeterminate) {
      attributes.indeterminate = true;
    }
  } else if (LIVE_VALUE_TYPES.has(input.type)) {
    if (input.value) {
      attributes.value = input.value;
    } else {
      delete attributes.value;
    }
  }
}

// HTML's whitespace, which CSS collapses; not a no-break space.
const SPACES = /[ \t\n\r\f]+/g;
const LEADING_SPACE = /^[ \t\n\r\f]/;
const TRAILING_SPACE = /[ \t\n\r\f]$/;

/**
 * A run of adjacent text nodes as one. Templates keep the whitespace JSX
 * trims, so its edges are recorded: it shows as a space and defeats `:empty`.
 */
function normalizeText(data) {
  const text = data.replace(SPACES, ' ').replace(/^ | $/g, '');
  if (!text) return { type: 'text', text, whitespace: 'only' };
  const whitespace = edges(LEADING_SPACE.test(data), TRAILING_SPACE.test(data));
  return { type: 'text', text, ...(whitespace && { whitespace }) };
}

function edges(leading, trailing) {
  if (leading && trailing) return 'both';
  if (leading) return 'leading';
  if (trailing) return 'trailing';
  return undefined;
}

function normalizeChildren(node, idMap) {
  const children = [];
  let run = null;
  const endRun = () => {
    if (run !== null && run !== '') children.push(normalizeText(run));
    run = null;
  };
  for (const child of node.childNodes) {
    if (isText(child)) {
      run = (run ?? '') + child.data;
    } else if (isElement(child)) {
      endRun();
      children.push(normalizeNode(child, idMap));
    }
    // A comment, Glimmer's placeholder for an empty block, doesn't end a run.
  }
  endRun();
  // Whitespace between elements rarely renders, so it counts only as an
  // element's whole content.
  if (children.length === 1 && children[0].whitespace === 'only') {
    return children;
  }
  return children.filter((child) => child.whitespace !== 'only');
}

function normalizeNode(node, idMap) {
  if (isText(node)) {
    const text = normalizeText(node.data);
    return text.whitespace === 'only' ? null : text;
  }

  if (!isElement(node)) return null;

  const classes = Array.from(node.classList).sort();
  const attributes = normalizeAttributes(node, idMap);
  const style = parseStyle(node.getAttribute('style'));
  const children = normalizeChildren(node, idMap);

  return {
    type: 'element',
    tag: node.tagName.toLowerCase(),
    classes,
    attributes,
    style,
    children,
  };
}

/**
 * Normalizes a single root element (and its subtree) for comparison.
 * If `scope` is provided, ID discovery walks `scope` (e.g. a parent container)
 * so that IDs on sibling elements outside `root` (like Tabs' `TabPanel` elements)
 * are also discovered in document order and canonicalized.
 */
export function normalizeElement(root, scope = root) {
  const idMap = collectIdMap(root, scope);
  const node = normalizeNode(root, idMap);
  if (node?.type !== 'element') return node;
  const whitespaceAround = edges(
    TRAILING_SPACE.test(textBeside(root, 'previousSibling')),
    LEADING_SPACE.test(textBeside(root, 'nextSibling')),
  );
  return { ...node, ...(whitespaceAround && { whitespaceAround }) };
}

/**
 * The text between `node` and the nearest element on one side: a template
 * renders whitespace beside a root inside a block, such as `{{#let}}`.
 */
function textBeside(node, sibling) {
  let text = '';
  for (
    let next = node[sibling];
    next && !isElement(next);
    next = next[sibling]
  ) {
    if (!isText(next)) continue;
    text = sibling === 'previousSibling' ? next.data + text : text + next.data;
  }
  return text;
}

const TOOLTIP_ATTRIBUTES = ['id', 'role', 'aria-hidden'];

/**
 * Our PopoverContent puts its attributes on the `.cds--popover-content` span,
 * with its class, where Carbon React puts them on the `.cds--popover` span
 * around it. So a Tooltip's `id`, `role` and `aria-hidden`, and a Toggletip's
 * `id`, are on the content here. Carbon hides that span while it's closed, and
 * testing-library leaves hidden content out of a name unless it's referenced
 * itself, so React's markup leaves an icon-only button unnamed in tests. Moves
 * them up, so the rest is compared.
 */
export function liftTooltipAttributes(node) {
  if (node?.type !== 'element') return node;
  const children = node.children.map(liftTooltipAttributes);
  const content = children.find(
    (child) =>
      child.type === 'element' &&
      child.classes.includes('cds--popover-content'),
  );
  if (!node.classes.includes('cds--popover') || !content) {
    return { ...node, children };
  }
  // One the popover has too stays on both, so the difference shows.
  const names = TOOLTIP_ATTRIBUTES.filter(
    (name) => name in content.attributes && !(name in node.attributes),
  );
  const lifted = Object.fromEntries(
    names.map((name) => [name, content.attributes[name]]),
  );
  const rest = Object.fromEntries(
    Object.entries(content.attributes).filter(
      ([name]) => !names.includes(name),
    ),
  );
  return {
    ...node,
    attributes: { ...node.attributes, ...lifted },
    children: children.map((child) =>
      child === content ? { ...content, attributes: rest } : child,
    ),
  };
}
