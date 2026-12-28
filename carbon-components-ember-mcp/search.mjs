/**
 * The `icons-search` and `tokens-search` tools: Carbon's icons and design
 * tokens, from the manifests that a release's docs publish beside the
 * components one (`icons.json` and `tokens.json`).
 */

import * as v from 'valibot';

const THEME_ORDER = ['white', 'g10', 'g90', 'g100'];

/**
 * Words that say what's being searched, or nothing: an entry needs more than
 * these, though one with them in its name (`ZoomIn`) comes first.
 */
const NOISE = new Set(
  'a an and color colors colour colours css for icon icons in of on or the to token tokens variable with'.split(
    ' ',
  ),
);

/** A text's words in lower case and singular: `['status', 'error']`. */
const wordsOf = (text = '') =>
  (text.toLowerCase().match(/[a-z0-9]+/g) ?? []).map((word) =>
    /[^su]s$/.test(word) && word.length > 3 ? word.slice(0, -1) : word,
  );

/** How well a word of the query matches a text's words, from 0 to 1. */
function match(term, words) {
  if (words.includes(term)) return 1;
  // `warn` finds `warning`, and `notifications` finds `notification`.
  return term.length > 2 && words.some((word) => word.startsWith(term))
    ? 0.5
    : 0;
}

/**
 * The entries that match the query, best first: those with more of its words,
 * then those with them in their name rather than their other text.
 * `describe` returns an entry's `name`, its other `text`, its `values`, and
 * whether it's `special`, for one kind of UI, or a `last` resort.
 */
function search(entries, query, values, describe) {
  const words = [...new Set(wordsOf(query))];
  const terms = words.filter((word) => !NOISE.has(word));
  const noise = words.filter((word) => NOISE.has(word));
  if (!terms.length && !values.length) terms.push(...noise.splice(0));

  return entries
    .map((entry) => {
      const { name, text, special, last, values: own = [] } = describe(entry);
      const names = wordsOf(name);
      const texts = wordsOf(text);
      let matched = 0;
      let score = 0;

      if (words.length > 1 && names.includes(words.join(''))) {
        // `log in` is `Login`.
        matched = terms.length;
        score = words.length * 3;
      } else {
        for (const term of terms) {
          const inName = match(term, names);
          const inText = match(term, texts);
          matched += Math.max(inName, inText);
          score += inName * 3 + inText;
        }
        score += noise.filter((word) => names.includes(word)).length * 2;
      }
      for (const value of values) {
        if (own.includes(value)) {
          matched += 1;
          score += 3;
        }
      }
      // The fewer other words in the name, the closer it is.
      score -= names.length / 10 + (special ? 2 : 0);
      return { entry, last, matched, score };
    })
    .filter(({ matched }) => matched > 0)
    .sort(
      (a, b) =>
        Number(a.last ?? false) - Number(b.last ?? false) ||
        b.matched - a.matched ||
        b.score - a.score,
    )
    .map(({ entry }) => entry);
}

const VALUES =
  /#(?:[0-9a-f]{6}|[0-9a-f]{3})\b|rgba?\([^()]*\)|(?<![\w-])(?:\d{1,4}(?:\.\d{1,4})?|\.\d{1,4})(?:px|rem)\b/gi;

/** A value as the manifest has it: `#FFF` is `#ffffff`, and `16px` is `1rem`. */
function normalize(value) {
  const text = value.toLowerCase();
  if (/^#[0-9a-f]{3}$/.test(text)) {
    return `#${[...text.slice(1)].map((digit) => digit + digit).join('')}`;
  }
  if (text.startsWith('rgb')) {
    return text
      .split(',')
      .map((part) => part.trim())
      .join(', ');
  }
  if (/px$|rem$/.test(text)) {
    return `${Number.parseFloat(text) / (text.endsWith('px') ? 16 : 1)}rem`;
  }
  return text;
}

export function searchIcons(icons, query) {
  return search(icons, query, [], (icon) => ({
    name: icon.title,
    text: [icon.module, ...icon.aliases, icon.category].join(' '),
    last: icon.deprecated !== undefined,
  }));
}

export function searchTokens({ colors, spacing, type }, query) {
  const values = [...query.matchAll(VALUES)].map(([value]) => normalize(value));
  return search(
    [...colors, ...spacing, ...type],
    query.replace(VALUES, ' '),
    values,
    (token) => ({
      name: (token.class ?? token.property).replace(/^(--)?cds-+/, ''),
      text: [
        token.description,
        ...(token.properties ?? []),
        token.class && 'typography font text style',
        token.value && 'space gap margin padding',
        // Carbon calls the surfaces on a page layers.
        token.property === '--cds-layer' && 'card tile panel surface',
      ].join(' '),
      special:
        token.component || /^--cds-(ai|chat|syntax)-/.test(token.property),
      values: token.values
        ? Object.values(token.values)
        : [token.value ?? token.fontSize],
    }),
  );
}

function iconText({ name, module, title, aliases, category, deprecated }) {
  // `<_4K />` isn't a tag.
  const local = name.replace(/^_/, 'Icon');
  const notes = deprecated === undefined ? '' : ` Deprecated: ${deprecated}`;
  return `- **${title}** (${category}): \`import ${local} from 'carbon-components-ember/components/icons/${module}';\` Also known as ${aliases.join(', ')}.${notes}`;
}

function tokenText(token) {
  if (token.class) {
    const own = token.property
      ? `In your own CSS: \`var(${token.property}-font-size)\`, and the same with \`-font-weight\`, \`-line-height\` and \`-letter-spacing\`.`
      : 'It grows with the viewport.';
    return `- \`class="${token.class}"\`: ${token.fontSize}, weight ${token.fontWeight}, line height ${token.lineHeight}, letter spacing ${token.letterSpacing}. ${own}`;
  }

  const values = token.values
    ? THEME_ORDER.map((theme) => `${theme} ${token.values[theme]}`).join(', ')
    : token.value;
  return [
    `- \`var(${token.property})\`: ${token.description.replace(/\.?$/, '.')}`,
    token.layered &&
      "Inside a Layer it takes that layer's color, so prefer it to the numbered ones.",
    token.component && `Carbon's ${token.component} component uses it.`,
    `Value: ${values}.`,
  ]
    .filter(Boolean)
    .join(' ');
}

const reply = (text, isError) => ({
  content: [{ type: 'text', text }],
  ...(isError && { isError }),
});

/**
 * A tool that answers with the entries of a manifest that match a query. The
 * docs of a release from before the manifest existed don't have it.
 */
function addSearchTool(
  server,
  { name, title, description, manifest, ...tool },
) {
  server.tool(
    {
      name,
      title,
      description,
      schema: v.object({
        query: v.pipe(v.string(), v.nonEmpty(), v.description(tool.query)),
        limit: v.optional(
          v.pipe(
            v.number(),
            v.integer(),
            v.minValue(1),
            v.maxValue(50),
            v.description('The most results to return, 10 by default'),
          ),
          10,
        ),
      }),
      annotations: { readOnlyHint: true },
    },
    async ({ query, limit }) => {
      let data;
      try {
        data = JSON.parse(
          await server.ctx.custom.manifestProvider(
            undefined,
            `./manifests/${manifest}.json`,
          ),
        );
      } catch (error) {
        return reply(
          `Can't read these docs' list of ${manifest} (${error.message}). ${tool.without}`,
          true,
        );
      }

      const found = tool.search(data, query);
      if (!found.length) {
        return reply(`No ${manifest} match "${query}". ${tool.none}`);
      }

      const more =
        found.length > limit
          ? `\n\n${found.length - limit} more: search for something more specific, or raise \`limit\`.`
          : '';
      return reply(
        `${tool.intro}\n\n${found.slice(0, limit).map(tool.format).join('\n')}${more}`,
      );
    },
  );
}

export function addIconsSearchTool(server) {
  addSearchTool(server, {
    name: 'icons-search',
    title: 'Search Carbon icons',
    description:
      "Find a Carbon icon and its import. Use it before importing an icon: a name that doesn't exist fails the build. Searches the icons' names, aliases and categories.",
    query:
      'What the icon shows or means: "trash", "warning", "arrow right", "log out"',
    manifest: 'icons',
    search: ({ icons }, query) => searchIcons(icons, query),
    format: iconText,
    intro:
      'Icons are components, 16px unless given `@size={{20}}`, `24` or `32`, and take the text color:',
    none: 'Try a synonym, or what the icon shows rather than what it means.',
    without:
      'List `node_modules/carbon-components-ember/declarations/components/icons` instead: each file is an icon.',
  });
}

export function addTokensSearchTool(server) {
  addSearchTool(server, {
    name: 'tokens-search',
    title: 'Search Carbon design tokens',
    description:
      "Find the Carbon design token for a color, a space or a type style in your own CSS and markup. Use it instead of writing hex colors, pixel values or font sizes. Searches the tokens' names, descriptions and values.",
    query:
      'What it\'s for, or a value to replace: "error text", "card background", "body text", "16px", "#0f62fe"',
    manifest: 'tokens',
    search: searchTokens,
    format: tokenText,
    intro:
      "The CSS custom properties and classes that Carbon's stylesheets define. Pick a color by its description, not its value: the value changes with the theme.",
    none: 'Search by what it\'s for, such as "error text" or "subtle border".',
    without:
      "Colors are Carbon's theme tokens (`var(--cds-text-primary)`), and spacing is `var(--cds-spacing-01)` to `-13`.",
  });
}
