#!/usr/bin/env node

/**
 * Compares our Storybook's docs with Carbon React's, page by page: the header
 * links, a description for each story React's page shows, one for each
 * argument, and the page's guidance. Run with --help for usage.
 */

import { createHash } from 'node:crypto';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import fs from 'node:fs/promises';
import path from 'node:path';
import { parseArgs } from 'node:util';
import { pathToFileURL } from 'node:url';

import { pinnedVersion } from './parity-check.mjs';
import { SKIPPED, key, readText, storyKey } from './story-parity.mjs';

export const EMBER_STORYBOOK_URL =
  'https://ibm.github.io/carbon-components-ember/versions/main';
export const REACT_FILE = path.join(
  import.meta.dirname,
  'docs-parity-react.json',
);
export const KNOWN_FILE = path.join(
  import.meta.dirname,
  'docs-parity-known-gaps.json',
);

const CARBON = 'carbon-design-system/carbon';
const ADDON = path.join(import.meta.dirname, '../carbon-components-ember');
const OUR_SOURCE = 'https://github.com/ibm/carbon-components-ember/';
// A link to a file or folder on this repository's main branch, and its path.
const OUR_FILE =
  /^https?:\/\/(?:www\.)?github\.com\/ibm\/carbon-components-ember\/(?:blob|tree)\/main\/([^#?]+)/i;

// The header links of Carbon React's pages, by the text React gives them.
export const LINKS = {
  source: 'Source code',
  usage: 'Usage guidelines',
  accessibility: 'Accessibility',
};

// Headings in Carbon React's pages that aren't guidance: the page's own parts,
// and those about one prop, which has its description in our table.
const NOT_GUIDANCE =
  /^(Table of Contents|Overview|Feedback|Component API|Live demo|References|Skeleton state|.*`.*|\w+ (props?|className|as|align|id|title|onChange|labelText|onHeadingClick|defaultChecked|noTrailingSlash|isCurrentPage))$/i;
// Fewer words than this introduce an example or point elsewhere.
const GUIDANCE_WORDS = 14;

// Why a section of React's needs none in our guide.
const DESCRIBED = "in the page's description";
const IN_ARGUMENTS = "in its arguments' descriptions";
const LABELLED = 'its label names it';
const REACT_ONLY = 'for apps moving between versions of the React component';

// Categories of gaps that are deliberate, by page, and why: whole ones, or
// for the sections, each one.
export const ACCEPTED = {
  'Components/AILabel': { sections: { 'AILabel anatomy': DESCRIBED } },
  'Components/ComboBox': {
    sections: {
      'Combobox uses Downshift': "ours isn't built on it",
    },
  },
  'Components/ComboButton': {
    sections: { 'Menu Alignment (experimental)': DESCRIBED },
  },
  'Components/ComposedModal/Feature Flags': {
    sections: { 'Enabling the flag': 'on the Feature Flags page' },
  },
  'Components/DataTable/Basic': {
    sections: {
      'Getting started': DESCRIBED,
      'Programmatic sorting': "in the Sorting page's description",
    },
  },
  'Components/DataTable/WithAILabel': {
    sections: {
      'AILabel anatomy': "in AILabel's description",
      'Using as a column header': DESCRIBED,
      'Using in a row': DESCRIBED,
    },
  },
  ...Object.fromEntries(
    [
      'FluidComboBox',
      'FluidDatePicker',
      'FluidDropdown',
      'FluidMultiSelect',
      'FluidNumberInput',
      'FluidPasswordInput',
      'FluidSearch',
      'FluidTextArea',
      'FluidTextInput',
      'FluidTimePicker',
    ].map((name) => [
      `Components/Fluid Components/${name}`,
      { sections: { 'Accessible Name': LABELLED } },
    ]),
  ),
  'Components/Fluid Components/FluidForm': {
    sections: { 'Accessible Name': DESCRIBED },
  },
  'Components/Form': { sections: { 'Accessible Name': DESCRIBED } },
  'Components/Layer': { sections: { 'Get the current layer': DESCRIBED } },
  'Components/Modal/Feature Flags': {
    sections: { 'Enabling the flag': 'on the Feature Flags page' },
  },
  'Components/MultiSelect': { sections: { 'Select all': DESCRIBED } },
  'Components/Notifications/Actionable': {
    sections: {
      ActionableNotification: DESCRIBED,
      'InlineNotification and ToastNotification':
        "in their own pages' descriptions",
      'Callout (previously StaticNotification)':
        "in its own page's description",
    },
  },
  'Components/Notifications/Actionable/Feature Flag': {
    sections: { 'Experimental focus wrap without sentinels': DESCRIBED },
  },
  'Components/PageHeader': {
    sections: {
      'Migration guidance from deprecated PageHeader to preview_PageHeader':
        REACT_ONLY,
      'Import path': REACT_ONLY,
      'Prop-to-component mapping': REACT_ONLY,
    },
  },
  'Components/Popover': { sections: { Appearance: IN_ARGUMENTS } },
  'Components/Tabs': {
    sections: {
      'Tab - tab activation modes': '"Activation modes" in our guide',
      'Tabs and the Grid - fullWidth prop': '"Tabs and the grid" in our guide',
      'Tabs composition': REACT_ONLY,
      'Various updates': REACT_ONLY,
      'Max width': REACT_ONLY,
    },
  },
  'Components/Theme': {
    sections: { 'Setting the global theme': DESCRIBED },
  },
  'Components/Tile/Feature Flag': {
    sections: {
      'Enable tile contrast': DESCRIBED,
      'Enable tile default icons': DESCRIBED,
      'Enable tile radio icons': DESCRIBED,
    },
  },
  'Elements/IBM Plex': {
    noArguments: 'a typeface, with no component to take arguments',
  },
  'Examples/Add and select/Overview': {
    page: 'comes with AddSelect, which Carbon v12 has (#926)',
  },
  'Examples/EmptyState': {
    notInManifest: "a recipe the package doesn't ship, so agents can't use it",
  },
  'Getting Started/Feature Flags': {
    sections: {
      'Turning on feature flags in Javascript/react': DESCRIBED,
      'Turning on feature flags in Sass': 'in the README',
      'FeatureFlags Prop Update': REACT_ONLY,
    },
  },
  'Helpers/HideAtBreakpoint': {
    noArguments: 'Sass mixins, with no component to take arguments',
  },
  'Preview/preview__DatePicker': {
    sections: {
      'API Compatibility': REACT_ONLY,
      'Breaking Changes': REACT_ONLY,
      'Modern implementation': DESCRIBED,
      'State machine': DESCRIBED,
      'Import path': REACT_ONLY,
      'Behavioral differences': REACT_ONLY,
      'Migration checklist': REACT_ONLY,
    },
  },
  'Preview/preview__Layout': {
    sections: { LayoutConstraint: 'on its own page' },
  },
  'Preview/StatusIndicators/preview__IconIndicator': {
    sections: { Kind: DESCRIBED, 'Compact mode': IN_ARGUMENTS },
  },
  'Preview/StatusIndicators/preview__ShapeIndicator': {
    sections: {
      Kind: DESCRIBED,
      'Text Size': IN_ARGUMENTS,
      'Compact mode': IN_ARGUMENTS,
    },
  },
};

// As Carbon React's Storybook finds them.
const STORIES_FILE = /(\.stories|-story)\.[jt]sx?$/;

const USAGE = `Usage: node scripts/docs-parity.mjs [options]

Compares each page of our Storybook with Carbon React's docs page of the same
title, in the @carbon/react version pnpm-workspace.yaml pins:

  links    the header links React's page has, in our page's description: our
           source code, and Carbon's usage guidelines and accessibility pages
  stories  stories React's page shows that we have without a description
  args     arguments without a description, on every page of ours, and pages
           with no table of arguments
  sections guidance on React's page, outside its stories, with no section of
           the same name in our page's guide (its \`.guide.md\`)
  page     React docs pages with no stories, such as a Feature Flag page's
           Flag details, that we have no page for

A page React has that our component manifest has no entry for, such as an
example's, can't be checked: that's its gap.

Known gaps are listed in docs-parity-known-gaps.json, deliberate ones in this
script's ACCEPTED, and React's pages in docs-parity-react.json.

  --ember <dir|url>  Our Storybook build (default: main's, deployed)
  --title <title>    Only this page, e.g. "Components/Button"
  --check            Fail on gaps that aren't listed as known, on listed ones
                     that are fixed, on links to files of this repository
                     that don't exist, and on guides that name an argument or
                     link to a story we don't have
  --update           Rewrite docs-parity-known-gaps.json to match
  --update-react     Rewrite docs-parity-react.json from Carbon React's pages
                     at the pinned version, and list the guidance that changed
  --json             Print the comparison as JSON
  --help             Show this message`;

/** Carbon tags `@carbon/react` 1.N.P as v11.N.P. */
export const reactTag = (version) => version.replace(/^1\./, 'v11.');

/**
 * Storybook's name for a story export, as its `storyNameFromExport` gives
 * it: `_WithLayer` is "With Layer".
 */
export const storyName = (exportName) =>
  exportName
    .replace(/[_.-]/g, ' ')
    .replace(/([^\n])([A-Z])([a-z])/g, '$1 $2$3')
    .replace(/([a-z])([A-Z])/g, '$1 $2')
    .replace(/([a-z])([0-9])/gi, '$1 $2')
    .replace(/([0-9])([a-z])/gi, '$1 $2')
    .replace(/(\s|^)(\w)/g, (_, space, letter) => space + letter.toUpperCase())
    .replace(/ +/g, ' ')
    .trim();

// A string literal, its text in the `text` group.
const STRING = String.raw`(?<quote>['"\`])(?<text>(?:\\.|(?!\k<quote>)[^\\])*)\k<quote>`;
const unescape = (text) => text.replace(/\\(.)/g, '$1');

/**
 * The names a stories file gives its stories, by export: `X.storyName =`,
 * or `name` in a story object.
 */
function storyNames(source) {
  const names = {};

  for (const match of source.matchAll(
    new RegExp(`^(\\w+)\\.storyName\\s*=\\s*${STRING}`, 'gm'),
  )) {
    names[match[1]] = unescape(match.groups.text);
  }

  // Prettier puts a story object's own keys two spaces in, and its closing
  // brace at the start of a line.
  for (const [, story, body] of source.matchAll(
    /^export const (\w+)\s*=\s*\{\n([\s\S]*?)^\};?$/gm,
  )) {
    const name = body.match(
      new RegExp(`^ {2}(?:name|storyName):\\s*${STRING}`, 'm'),
    )?.groups.text;

    if (name !== undefined) {
      names[story] = unescape(name);
    }
  }

  return names;
}

/**
 * A stories file's page title, its story exports in order with the names
 * that replace Storybook's, and the MDX file it uses as its docs page.
 */
export function parseStories(source) {
  const imports = [
    ...source.matchAll(
      /^import\s+(\w+)\s+from\s+['"](\.\.?\/[^'"]+\.mdx)['"]/gm,
    ),
  ];

  return {
    // Story args can have titles too, but not with a slash.
    title: source.match(/\btitle:\s*(['"`])([^'"`]*\/[^'"`]*)\1/)?.[2] ?? null,
    stories: [...source.matchAll(/^export const (\w+)\b/gm)]
      .map((match) => match[1])
      .filter((name) => name !== '__namedExportsOrder'),
    names: storyNames(source),
    docsPage:
      imports.find(([, name]) =>
        new RegExp(`\\bpage:\\s*${name}\\b`).test(source),
      )?.[2] ?? null,
  };
}

const FENCES = /^(`{3,}|~{3,})[\s\S]*?^\1/gm;

/** A Markdown text's headings below its title, outside code samples. */
export const headings = (text) =>
  [...text.replace(FENCES, '').matchAll(/^#{2,6} (.+)$/gm)].map((match) =>
    match[1].trim(),
  );

/**
 * The guidance in an MDX docs page, by heading, each with a fingerprint of
 * its text, code included, so an upgrade shows what changed. A section that
 * shows a story describes it, so it's left to the story's own description.
 */
export function guidance(source) {
  const samples = [];
  const text = source
    .replace(/\{\/\*[\s\S]*?\*\/\}/g, '')
    .replace(FENCES, (sample) => `\uE000${samples.push(sample) - 1}\uE000`);
  const [, ...parts] = text.split(/^#{2,6} (.+)$/m);
  const sections = {};

  for (let i = 0; i < parts.length; i += 2) {
    const heading = parts[i].trim();
    const body = parts[i + 1];
    // Tags and code samples match first, so their words don't count.
    const words = (body.match(/<[^>]*>|\uE000\d+\uE000|\w+/g) ?? []).filter(
      (match) => /^\w/.test(match),
    );

    if (
      NOT_GUIDANCE.test(heading) ||
      words.length < GUIDANCE_WORDS ||
      /<(Canvas|Story)\b[^>]*\b(of|id)=/.test(body)
    ) {
      continue;
    }

    sections[heading] = createHash('sha256')
      .update(
        body
          .replace(/\uE000(\d+)\uE000/g, (_, index) => samples[index])
          .replace(/\s+/g, ' ')
          .trim(),
      )
      .digest('hex')
      .slice(0, 8);
  }

  return sections;
}

/**
 * What an MDX docs page declares: its own title, or the stories module it's
 * attached to; its header links; and the stories it shows, each with the
 * module it imports it from.
 */
export function parseMdx(source) {
  // Code samples can hold anything.
  const text = source.replace(FENCES, '');
  const meta = text.match(/<Meta\b([^>]*)>/)?.[1] ?? '';
  const links = {};

  for (const [kind, label] of Object.entries(LINKS)) {
    // Absolute: a page's table of contents can link to its own sections.
    const url = text.match(
      new RegExp(`\\[${label}\\]\\(\\s*<?(https?:\\/\\/[^)\\s>]+)`, 'i'),
    )?.[1];

    if (url) {
      links[kind] = url;
    }
  }

  const imports = Object.fromEntries(
    [
      ...text.matchAll(
        /^import\s+\*\s+as\s+(\w+)\s+from\s+['"](\.\.?\/[^'"]+)['"]/gm,
      ),
    ].map((match) => [match[1], match[2]]),
  );
  // Stories imported by name: `import { Filterable } from './X.stories'`.
  const named = {};

  for (const [, list, file] of text.matchAll(
    /^import\s+\{([^}]+)\}\s+from\s+['"](\.\.?\/[^'"]+)['"]/gm,
  )) {
    for (const part of list.split(',')) {
      const [story, local = story] = part.trim().split(/\s+as\s+/);

      if (story) {
        named[local] = { path: file, story };
      }
    }
  }

  const shown = [];

  for (const [, tag, attributes, selfClosing] of text.matchAll(
    /<(Canvas|Story)\b([^>]*?)(\/?)>/g,
  )) {
    const of = attributes.match(/\bof=\{\s*(\w+)(?:\.(\w+))?\s*\}/);
    const id = attributes.match(/\bid=(['"])([^'"]+)\1/);

    if (of?.[2] && imports[of[1]]) {
      shown.push({ path: imports[of[1]], story: of[2] });
    } else if (of && named[of[1]]) {
      shown.push(named[of[1]]);
    } else if (id) {
      shown.push({ id: id[2] });
    } else if (tag === 'Canvas' && selfClosing) {
      // A bare <Canvas /> shows the page's first story; one with children
      // shows the <Story> inside it.
      shown.push({ primary: true });
    }
  }

  return {
    title: meta.match(/\btitle=(['"])([^'"]+)\1/)?.[2] ?? null,
    // The stories module a `<Meta of={...} />` page is attached to.
    of: imports[meta.match(/\bof=\{\s*(\w+)\s*\}/)?.[1]] ?? null,
    links,
    shown,
    sections: guidance(source),
  };
}

/**
 * Carbon React's docs pages, by title, from its stories and MDX sources
 * (paths relative to `packages/react/src`): each page's header links, the
 * stories it shows, its guidance, and whether it's a docs page with no stories
 * of its own.
 */
export function reactPages(sources) {
  const stories = new Map();

  for (const [file, text] of sources) {
    if (STORIES_FILE.test(file)) {
      stories.set(file, parseStories(text));
    }
  }

  const byTitle = new Map(
    [...stories.values()].filter((s) => s.title).map((s) => [key(s.title), s]),
  );
  const resolve = (from, relative) => {
    const base = path.posix.join(path.posix.dirname(from), relative);

    return stories.get(
      [base, ...['.js', '.jsx', '.ts', '.tsx'].map((ext) => base + ext)].find(
        (file) => stories.has(file),
      ),
    );
  };
  // A story's name in the stories module that exports it.
  const named = (s, story) => s?.names[story] ?? storyName(story);
  const pages = {};

  for (const [file, text] of sources) {
    if (!file.endsWith('.mdx')) {
      continue;
    }

    const mdx = parseMdx(text);
    // The stories modules whose page this is: those that use it as their
    // docs page, and the one it's attached to.
    const owners = [...stories]
      .filter(
        ([storiesFile, s]) =>
          s.docsPage &&
          path.posix.join(path.posix.dirname(storiesFile), s.docsPage) === file,
      )
      .map(([, s]) => s);
    const attached = mdx.of && resolve(file, mdx.of);

    if (attached) {
      owners.push(attached);
    }

    const titles = mdx.title
      ? [mdx.title]
      : [...new Set(owners.map((s) => s.title).filter(Boolean))];

    for (const title of titles) {
      const own = owners.find((s) => s.title === title);
      const shown = mdx.shown.flatMap((ref) => {
        if (ref.primary) {
          return own?.stories.length
            ? [[title, named(own, own.stories[0])]]
            : [];
        }

        if (ref.id) {
          const [page, id] = ref.id.split('--');
          const s = byTitle.get(key(page));
          const story = s?.stories.find((name) => key(name) === key(id));

          return [[s?.title ?? page, story ? named(s, story) : storyName(id)]];
        }

        const s = resolve(file, ref.path);

        return s?.title ? [[s.title, named(s, ref.story)]] : [];
      });
      // A title can have two: a Feature Flag page's stories use one, and
      // its Flag details are another.
      const page = (pages[title] ??= {
        links: {},
        stories: [],
        sections: {},
        // Notifications' pages, and DataTable's, all use one MDX file.
        ...(titles.length > 1 ? { shares: path.posix.basename(file) } : {}),
        ...(byTitle.has(key(title)) ? {} : { docsOnly: true }),
      });

      page.links = { ...mdx.links, ...page.links };
      page.stories.push(...shown);
      Object.assign(page.sections, mdx.sections);
    }
  }

  return Object.fromEntries(
    Object.entries(pages)
      .sort(([a], [b]) => a.localeCompare(b))
      .map(([title, { sections, ...page }]) => {
        const seen = new Set();

        return [
          title,
          {
            ...page,
            ...(Object.keys(sections).length ? { sections } : {}),
            stories: page.stories
              .filter(([storyTitle, story]) => {
                const id = storyKey(storyTitle, story);

                return !seen.has(id) && seen.add(id);
              })
              .map(([storyTitle, name]) =>
                storyTitle === title ? name : { title: storyTitle, name },
              ),
          },
        ];
      }),
  );
}

/** Fetches Carbon React's stories and MDX sources at a release tag. */
async function fetchReactSources(tag) {
  const response = await fetch(
    `https://api.github.com/repos/${CARBON}/git/trees/${tag}:packages/react/src?recursive=1`,
    { headers: { accept: 'application/vnd.github+json' } },
  );

  if (!response.ok) {
    throw new Error(`Listing ${tag}'s files: HTTP ${response.status}`);
  }

  const { tree, truncated } = await response.json();

  if (truncated) {
    throw new Error(`GitHub truncated ${tag}'s list of files`);
  }

  const files = tree
    .filter(
      (entry) =>
        entry.type === 'blob' &&
        (entry.path.endsWith('.mdx') || STORIES_FILE.test(entry.path)),
    )
    .map((entry) => entry.path);
  const sources = new Map();
  let next = 0;

  // Eight at a time.
  await Promise.all(
    Array.from({ length: 8 }, async () => {
      while (next < files.length) {
        const file = files[next++];

        sources.set(
          file,
          await readText(
            `https://raw.githubusercontent.com/${CARBON}/${tag}/packages/react/src/${file}`,
          ),
        );
      }
    }),
  );

  return new Map([...sources].sort(([a], [b]) => a.localeCompare(b)));
}

const normalizeUrl = (url) =>
  url
    .trim()
    .toLowerCase()
    .replace(/^http:/, 'https:')
    .replace(/^https:\/\/www\./, 'https://')
    .replace(/[#?].*$/, '')
    .replace(/\/+$/, '');

/** The arguments in a manifest entry's table, with their descriptions. */
export function argumentsTable(apiDescription) {
  const table =
    apiDescription.match(
      /^## Arguments\n([\s\S]*?)(?=^## |(?![\s\S]))/m,
    )?.[1] ?? '';

  return [
    ...table.matchAll(/^\| `@([^`]+)`(?: \(required\))? \|(.*)\|\s*$/gm),
  ].map(
    ([, name, cells]) => ({
      name,
      // Pipes inside a cell are escaped.
      description: cells
        .split(/(?<!\\)\|/)
        .at(-1)
        .trim(),
    }),
  );
}

/**
 * Our Storybook's pages, by title: the links in each page's description, the
 * files it and the guide link to, the guide, its stories and whether they have a description, and its arguments,
 * from the build's index.json and component manifest. A page with no component, such
 * as an MDX page or an example's, has no entry in the manifest.
 */
export function emberPages(index, manifest) {
  const titles = new Map(
    Object.values(index.entries ?? {}).map((entry) => [
      entry.id.split('--')[0],
      entry.title,
    ]),
  );
  const pages = new Map();

  for (const component of Object.values(manifest.components ?? {})) {
    const title = titles.get(component.id) ?? component.id;
    // `.storybook/manifests.ts` adds it, as Storybook would an MDX page.
    const guide = Object.values(component.docs ?? {})
      .map((doc) => doc.content)
      .join('\n\n');
    const linksIn = (text = '') =>
      [...text.matchAll(/\]\(\s*<?([^)\s>]+)/g)].map((match) => match[1]);
    // The guide links to Carbon's pages too, but isn't the page's header.
    const links = linksIn(component.description);

    pages.set(key(title), {
      title,
      name: component.name,
      guide,
      links: links.map(normalizeUrl),
      // As written: paths are case-sensitive on Linux, where CI runs.
      files: [...links, ...linksIn(guide)]
        .map((link) => link.trim().match(OUR_FILE)?.[1])
        .filter(Boolean)
        .map((file) => decodePath(file).replace(/\/+$/, '')),
      stories: new Map(
        (component.stories ?? []).map((story) => [
          key(story.name),
          { name: story.name, described: Boolean(story.description?.trim()) },
        ]),
      ),
      args:
        component.apiDescription == null
          ? null
          : argumentsTable(component.apiDescription),
    });
  }

  for (const entry of Object.values(index.entries ?? {})) {
    if (!pages.has(key(entry.title))) {
      pages.set(key(entry.title), {
        title: entry.title,
        inManifest: false,
        links: [],
        files: [],
        stories: new Map(),
        args: null,
      });
    }
  }

  return pages;
}

// A path that isn't valid percent-encoding stays as written, so it's
// reported as a file that doesn't exist.
const decodePath = (file) => {
  try {
    return decodeURIComponent(file);
  } catch {
    return file;
  }
};

/**
 * The links in our pages' descriptions and guides to files or folders on this
 * repository's main branch that `exists` says aren't there.
 */
export function brokenLinks(ember, exists) {
  return [...ember.values()].flatMap((page) =>
    page.files
      .filter((file) => !exists(file))
      .map((file) => ({ title: page.title, file })),
  );
}

/**
 * The files, relative to the addon, of the components our barrels export, by
 * name: two for `Card`, which AI Chat has too.
 */
export function componentFiles(barrels) {
  const files = new Map();

  for (const [, name, file] of barrels.matchAll(
    /export \{ default as (\w+)[^}]*\} from '\.\/([^']+)'/g,
  )) {
    files.set(name, [...(files.get(name) ?? []), `src/${file}`]);
  }

  return files;
}

/**
 * What our guides get wrong: an `@argument` that neither the page's component
 * nor one the guide names has, or a link to a story we don't have. `declared`
 * gives the names a component's own file declares, for the parts with no page.
 */
export function guideProblems(ember, storyIds, declared) {
  const byName = new Map();

  for (const page of ember.values()) {
    if (page.name) {
      byName.set(page.name, [
        ...(byName.get(page.name) ?? []),
        ...(page.args ?? []).map((arg) => arg.name),
      ]);
    }
  }

  return [...ember.values()].flatMap(({ title, name, guide }) => {
    if (!guide) {
      return [];
    }

    // Not a stylesheet's, whose rules start with an @, as decorators do.
    const code = (guide.match(/(`+)[\s\S]*?\1/g) ?? [])
      .filter((text) => !/^`{3,}s?css\b/.test(text))
      .map((text) => text.replace(/^[ \t]*@\w+\b(?!=)/gm, ''));
    const names = new Set([
      name,
      ...code.flatMap((text) => text.match(/\b[A-Z]\w+/g) ?? []),
    ]);
    const args = new Set(
      [...names].flatMap((component) => [
        ...(byName.get(component) ?? []),
        ...declared(component),
      ]),
    );
    const used = new Set(
      code.flatMap((text) =>
        // Not a package's scope, such as `@carbon/styles`.
        [...text.matchAll(/(?<![\w.])@([a-z]\w*)\b(?!\/)/g)].map(
          (match) => match[1],
        ),
      ),
    );
    const linked = [...guide.matchAll(/\]\(#anchor--([^)]+)\)/g)].map(
      (match) => match[1],
    );

    return [
      ...[...used]
        .filter((arg) => !args.has(arg))
        .map((arg) => ({
          title,
          problem: `names @${arg}, which no component in it has`,
        })),
      ...linked
        .filter((id) => !storyIds.has(id))
        .map((id) => ({
          title,
          problem: `links to ${id}, which isn't a story`,
        })),
    ];
  });
}

// React's `Tearsheet.Header` is the `Header` our `Tearsheet` yields, and
// "Action card (onClick)" names React's prop, which can differ from ours.
const sectionKey = (heading) =>
  key(heading.replace(/^[A-Z]\w*\.(?=[A-Z])| \([^)]*\)$/g, ''));

const skipped = (title) =>
  SKIPPED.some((skip) => !skip.name && skip.title.test(title));

/**
 * Each page's gaps: the header links, guidance, story descriptions and argument
 * descriptions it lacks, and React's docs-only pages we have no page for.
 * A page React has but the manifest doesn't can't be checked, so that's its
 * gap. The `accepted` ones are listed apart, those that aren't gaps as `stale`.
 */
export function compareDocs(react, ember, acceptedGaps = {}) {
  const gaps = {};
  const add = (title, category, item) => {
    gaps[title] ??= {};

    if (item === true) {
      gaps[title][category] = true;
    } else {
      (gaps[title][category] ??= []).push(item);
    }
  };
  // The stories React's pages show, wherever they are.
  const shown = new Set();
  const reactTitles = new Set();
  // The sections our pages have, by title, or by the MDX file React's pages
  // share: one of ours having a section is enough, so each has its own.
  const written = new Map();

  for (const [title, page] of Object.entries(react)) {
    const group = page.shares ?? title;
    const sections = written.get(group) ?? new Set();

    for (const heading of headings(ember.get(key(title))?.guide ?? '')) {
      sections.add(sectionKey(heading));
    }

    written.set(group, sections);
  }

  let absent = 0;

  for (const [title, page] of Object.entries(react)) {
    if (skipped(title)) {
      continue;
    }

    reactTitles.add(key(title));

    for (const story of page.stories) {
      const { title: storyTitle = title, name } =
        typeof story === 'string' ? { name: story } : story;

      shown.add(storyKey(storyTitle, name));
    }

    const ours = ember.get(key(title));

    if (!ours) {
      if (page.docsOnly) {
        add(title, 'page', true);
      } else {
        absent++;
      }

      continue;
    }

    if (ours.inManifest === false) {
      if (!page.docsOnly) {
        add(ours.title, 'notInManifest', true);
      }

      continue;
    }

    for (const [kind, url] of Object.entries(page.links)) {
      const found =
        kind === 'source'
          ? ours.links.some((link) => link.startsWith(OUR_SOURCE))
          : ours.links.includes(normalizeUrl(url));

      if (!found) {
        add(ours.title, 'links', kind);
      }
    }

    const sections = written.get(page.shares ?? title);

    for (const heading of Object.keys(page.sections ?? {})) {
      if (!sections.has(sectionKey(heading))) {
        add(ours.title, 'sections', heading);
        // Once, on the first of the pages that share it.
        sections.add(sectionKey(heading));
      }
    }
  }

  // On the story's own page, where its description goes: DataTable's pages
  // all show each other's stories.
  for (const page of ember.values()) {
    for (const story of page.stories.values()) {
      if (!story.described && shown.has(storyKey(page.title, story.name))) {
        add(page.title, 'stories', story.name);
      }
    }
  }

  const inManifest = [...ember.values()].filter(
    (page) => page.inManifest !== false,
  );

  for (const page of inManifest) {
    if (page.args === null) {
      add(page.title, 'noArguments', true);
    }

    for (const arg of page.args ?? []) {
      if (!arg.description) {
        add(page.title, 'args', arg.name);
      }
    }
  }

  const accepted = [];
  const stale = [];

  for (const [title, categories] of Object.entries(acceptedGaps)) {
    for (const [category, reason] of Object.entries(categories)) {
      const found = gaps[title]?.[category];

      if (typeof reason === 'string') {
        if (!found) {
          stale.push(`${title}: ${category}`);
          continue;
        }

        accepted.push({ title, category, reason });
        delete gaps[title][category];
      } else {
        for (const [item, why] of Object.entries(reason)) {
          if (found?.includes(item)) {
            accepted.push({ title, category, item, reason: why });
            found.splice(found.indexOf(item), 1);
          } else {
            stale.push(`${title}: ${category}: ${item}`);
          }
        }

        if (found && !found.length) {
          delete gaps[title][category];
        }
      }

      if (gaps[title] && !Object.keys(gaps[title]).length) {
        delete gaps[title];
      }
    }
  }

  const sorted = Object.fromEntries(
    Object.entries(gaps).sort(([a], [b]) => a.localeCompare(b)),
  );
  const checked = new Set([
    ...inManifest.map((page) => key(page.title)),
    ...[...ember.keys()].filter((title) => reactTitles.has(title)),
    ...Object.entries(sorted)
      .filter(([, page]) => page.page)
      .map(([title]) => key(title)),
  ]);

  return {
    checked: checked.size,
    complete: checked.size - Object.keys(sorted).length,
    matched: [...ember.keys()].filter((title) => reactTitles.has(title)).length,
    absent,
    gaps: sorted,
    accepted,
    stale,
  };
}

/** One line per gap, for comparing with the known ones. */
export function flattenGaps(gaps) {
  return Object.entries(gaps).flatMap(([title, page]) =>
    Object.entries(page).flatMap(([category, items]) =>
      items === true
        ? [`${title}: ${category}`]
        : items.map((item) => `${title}: ${category}: ${item}`),
    ),
  );
}

/** The gaps that aren't known, and the known ones that are fixed. */
export function checkGaps(gaps, known) {
  const now = new Set(flattenGaps(gaps));
  const before = new Set(flattenGaps(known));

  return {
    added: [...now].filter((gap) => !before.has(gap)),
    fixed: [...before].filter((gap) => !now.has(gap)),
  };
}

/**
 * The guidance whose text is new, changed or gone from one version of
 * Carbon React's pages to another.
 */
export function changedGuidance(before, after) {
  return [...new Set([...Object.keys(before), ...Object.keys(after)])]
    .sort((a, b) => a.localeCompare(b))
    .flatMap((title) => {
      const was = before[title]?.sections ?? {};
      const is = after[title]?.sections ?? {};

      return [
        ...Object.keys(is)
          .filter((heading) => is[heading] !== was[heading])
          .map((heading) => ({
            title,
            heading,
            change: was[heading] ? 'changed' : 'new',
          })),
        ...Object.keys(was)
          .filter((heading) => !is[heading])
          .map((heading) => ({ title, heading, change: 'gone' })),
      ];
    });
}

/** Why docs-parity-react.json is out of date, if it is. */
export function staleReactPages(react, pinned) {
  return react.version === pinned
    ? null
    : `docs-parity-react.json has the pages of @carbon/react ${react.version}, but pnpm-workspace.yaml pins ${pinned}: update it with \`node scripts/docs-parity.mjs --update-react\`.`;
}

const percent = (part, total) =>
  total ? `${Math.round((part / total) * 100)}%` : 'n/a';

const list = (names) => names.map((name) => `\`${name}\``).join(', ');

/** A Markdown report of a comparison. */
export function docsReport({
  checked,
  complete,
  matched,
  absent,
  gaps,
  accepted = [],
  brokenLinks = [],
  guideProblems = [],
}) {
  const pages = Object.entries(gaps);
  const lines = [
    '## Docs',
    '',
    `**${complete} of ${checked}** pages have no gaps (${percent(complete, checked)}). ${matched} of them have a Carbon React page; ${absent} React pages with stories have no page of ours, which this doesn't count.`,
  ];
  const missing = pages.filter(([, page]) => page.page);
  const unlisted = pages.filter(([, page]) => page.notInManifest);
  const partial = pages.filter(([, page]) => !page.page && !page.notInManifest);

  if (partial.length) {
    lines.push(
      '',
      `### Pages with gaps (${partial.length})`,
      '',
      '| Page | Header links | Missing guidance | Stories without a description | Arguments without a description |',
      '| --- | --- | --- | --- | --- |',
      ...partial.map(
        ([title, page]) =>
          `| ${title} | ${page.links?.join(', ') ?? ''} | ${page.sections?.join(', ') ?? ''} | ${list(page.stories ?? [])} | ${page.noArguments ? 'no table of arguments' : list((page.args ?? []).map((arg) => `@${arg}`))} |`,
      ),
    );
  }

  if (unlisted.length) {
    lines.push(
      '',
      `### Pages the component manifest has no entry for, so not checked (${unlisted.length})`,
      '',
      ...unlisted.map(([title]) => `- ${title}`),
    );
  }

  if (missing.length) {
    lines.push(
      '',
      `### React docs pages with no page of ours (${missing.length})`,
      '',
      ...missing.map(([title]) => `- ${title}`),
    );
  }

  if (accepted.length) {
    lines.push(
      '',
      `### Deliberate gaps (${accepted.length})`,
      '',
      ...accepted.map(
        ({ title, item, reason }) =>
          `- ${title}${item ? `, "${item}"` : ''}: ${reason}`,
      ),
    );
  }

  if (brokenLinks.length) {
    lines.push(
      '',
      `### Links to files that don't exist (${brokenLinks.length})`,
      '',
      ...brokenLinks.map(({ title, file }) => `- ${title}: \`${file}\``),
    );
  }

  if (guideProblems.length) {
    lines.push(
      '',
      `### Mistakes in guides (${guideProblems.length})`,
      '',
      ...guideProblems.map(({ title, problem }) => `- ${title}: ${problem}`),
    );
  }

  return `${lines.join('\n')}\n`;
}

/** The arguments a component's source declares, itself or in a `…Args` type. */
export function argumentNames(source) {
  return [
    ...source.matchAll(/\bArgs: [^;{]*\{|\binterface \w*Args\b[^{]*\{/g),
  ].flatMap((match) => {
    const start = match.index + match[0].length;
    let end = start;

    for (let depth = 1; depth > 0 && end < source.length; end += 1) {
      depth += { '{': 1, '}': -1 }[source[end]] ?? 0;
    }

    return [...source.slice(start, end).matchAll(/^ +(\w+)\??[:(]/gm)].map(
      ([, name]) => name,
    );
  });
}

/**
 * The arguments of a component and its parts, which are in the folder named
 * after it: `tearsheet/tearsheet-header.gts` for `Tearsheet`.
 */
function declaredArguments(file) {
  const folder = file.replace(/\.gts$/, '');
  const parts = existsSync(folder)
    ? readdirSync(folder)
        .filter((name) => /(?<!\.stories)\.gts$/.test(name))
        .map((name) => path.join(folder, name))
    : [];

  return [file, ...parts].flatMap((source) =>
    argumentNames(readFileSync(source, 'utf-8')),
  );
}

async function writeJson(file, value) {
  const { format } = await import('prettier');

  await fs.writeFile(
    file,
    await format(JSON.stringify(value), { parser: 'json' }),
  );
}

async function main() {
  const { values } = parseArgs({
    options: {
      ember: { type: 'string', default: EMBER_STORYBOOK_URL },
      title: { type: 'string' },
      check: { type: 'boolean' },
      update: { type: 'boolean' },
      'update-react': { type: 'boolean' },
      json: { type: 'boolean' },
      help: { type: 'boolean' },
    },
  });

  if (values.help) {
    console.log(USAGE);

    return;
  }

  const version = pinnedVersion(
    await fs.readFile(
      path.join(import.meta.dirname, '../pnpm-workspace.yaml'),
      'utf-8',
    ),
    '@carbon/react',
  );

  if (!version) {
    throw new Error('pnpm-workspace.yaml pins no exact @carbon/react');
  }

  if (values['update-react']) {
    const pages = reactPages(await fetchReactSources(reactTag(version)));

    const before = JSON.parse(await readText(REACT_FILE));

    await writeJson(REACT_FILE, { version, pages });
    console.log(
      `Wrote ${Object.keys(pages).length} pages of @carbon/react ${version}.`,
    );

    const changes = changedGuidance(before.pages, pages);

    if (changes.length) {
      console.log(
        `\nGuidance that changed since ${before.version}, so check our guides against it:`,
      );

      for (const { title, heading, change } of changes) {
        console.log(`- ${title}: ${heading} (${change})`);
      }
    }

    return;
  }

  const storybook = values.ember.replace(/\/+$/, '');
  const [react, index, manifest] = await Promise.all([
    readText(REACT_FILE).then(JSON.parse),
    readText(`${storybook}/index.json`).then(JSON.parse),
    readText(`${storybook}/manifests/components.json`).then(JSON.parse),
  ]);
  const stale = staleReactPages(react, version);

  if (stale) {
    // Another version's pages would give the wrong gaps.
    console.error(stale);
    process.exitCode = 1;

    return;
  }

  const ember = emberPages(index, manifest);
  const comparison = compareDocs(react.pages, ember, ACCEPTED);
  const root = path.join(import.meta.dirname, '..');
  const broken = brokenLinks(ember, (file) =>
    existsSync(path.join(root, file)),
  );
  const files = componentFiles(
    ['components', 'ai-chat', 'charts', 'ibm-products']
      .map((barrel) => readFileSync(`${ADDON}/src/${barrel}.ts`, 'utf-8'))
      .join('\n'),
  );
  const mistakes = guideProblems(
    ember,
    new Set(Object.keys(index.entries)),
    (component) =>
      (files.get(component) ?? []).flatMap((file) =>
        declaredArguments(path.join(ADDON, file)),
      ),
  );

  if (values.update) {
    await writeJson(KNOWN_FILE, comparison.gaps);
    console.log(
      `Wrote ${flattenGaps(comparison.gaps).length} known gaps on ${Object.keys(comparison.gaps).length} pages.`,
    );

    return;
  }

  if (values.check) {
    const known = JSON.parse(await readText(KNOWN_FILE));
    const { added, fixed } = checkGaps(comparison.gaps, known);

    for (const gap of added) {
      console.log(`New gap: ${gap}`);
    }

    for (const gap of fixed) {
      console.log(`Fixed, so remove it from the known gaps: ${gap}`);
    }

    for (const gap of comparison.stale) {
      console.log(`No longer a gap, so remove it from ACCEPTED: ${gap}`);
    }

    for (const { title, file } of broken) {
      console.log(`Links to a file that doesn't exist: ${title}: ${file}`);
    }

    for (const { title, problem } of mistakes) {
      console.log(`${title}'s guide ${problem}`);
    }

    if (added.length || fixed.length) {
      console.log(
        '\nFix the new gaps, or list them as known with `node scripts/docs-parity.mjs --update --ember http://localhost:6006` (a running Storybook, or a build: carbon-components-ember/storybook-static).',
      );
    }

    if (
      added.length ||
      fixed.length ||
      comparison.stale.length ||
      broken.length ||
      mistakes.length
    ) {
      process.exitCode = 1;
    } else {
      console.log(
        `Docs parity: ${comparison.complete} of ${comparison.checked} pages have no gaps; no new gaps.`,
      );
    }

    return;
  }

  let brokenLinksShown = broken;
  let mistakesShown = mistakes;

  if (values.title) {
    const title = Object.keys(comparison.gaps).find(
      (page) => key(page) === key(values.title),
    );

    brokenLinksShown = broken.filter(
      (link) => key(link.title) === key(values.title),
    );

    mistakesShown = mistakes.filter(
      (mistake) => key(mistake.title) === key(values.title),
    );

    comparison.accepted = comparison.accepted.filter(
      (gap) => key(gap.title) === key(values.title),
    );

    if (
      !title &&
      !comparison.accepted.length &&
      !brokenLinksShown.length &&
      !mistakesShown.length &&
      !values.json
    ) {
      console.log(`${values.title}: no gaps.`);

      return;
    }

    comparison.gaps = title ? { [title]: comparison.gaps[title] } : {};
  }

  const report = {
    ...comparison,
    brokenLinks: brokenLinksShown,
    guideProblems: mistakesShown,
  };

  console.log(
    values.json
      ? JSON.stringify(report, null, 2)
      : docsReport(report).trimEnd(),
  );
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  main().catch((error) => {
    console.error(error.message);
    process.exit(1);
  });
}
