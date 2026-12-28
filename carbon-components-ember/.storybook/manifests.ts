/**
 * A Storybook preset for the components manifest, which agents read. It points
 * each component's import at the barrel that exports it:
 * `carbon-components-ember/components`, or `/ai-chat`, `/charts` and
 * `/ibm-products`. Every component is a named export there, including those that
 * aren't their file's default export. It makes each story's example a module
 * that builds, adds each page's guide, and fills in the Welcome page's Carbon
 * versions. It also publishes the icons and design tokens, for our MCP server to
 * search.
 */

import { readFileSync, statSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { createExamples } from '../scripts/stackblitz/project.mjs';
import { carbonVersions } from './carbon-versions.ts';
import { iconsManifest } from './icons-manifest.ts';
import { tokensManifest } from './tokens-manifest.ts';

import type { Manifests } from 'storybook/internal/types';

// Written by `pnpm generate`.
const BARRELS = {
  components: '../src/components.ts',
  'ai-chat': '../src/ai-chat.ts',
  charts: '../src/charts.ts',
  'ibm-products': '../src/ibm-products.ts',
};

/**
 * Each component file's barrel and exported names. Read on every call, so
 * the dev server picks up a component added while it runs.
 */
function barrelExports() {
  const byFile = new Map<string, { barrel: string; names: Set<string> }>();

  for (const [barrel, file] of Object.entries(BARRELS)) {
    const source = readFileSync(new URL(file, import.meta.url), 'utf8');

    for (const [, specifiers = '', path = ''] of source.matchAll(
      /export \{([^}]*)\} from '\.\/components\/([^']+?)\.g?[jt]s'/g,
    )) {
      const names = specifiers
        .split(',')
        .map((name) => name.replace(/^\s*default as /, '').trim());

      byFile.set(path, { barrel, names: new Set(names) });
    }
  }

  return byFile;
}

/**
 * The guide a stories file imports for its page, in the shape Storybook gives
 * an MDX page attached to a component.
 */
function guideOf(id: string, storiesPath: string) {
  const stories = new URL(`../${storiesPath}`, import.meta.url);
  const file = readFileSync(stories, 'utf8').match(
    /from '(\.[^']+\.guide\.md)\?raw'/,
  )?.[1];

  if (!file) {
    return undefined;
  }

  const [, title = '', content = ''] =
    readFileSync(new URL(file, stories), 'utf8').match(
      /^# (.+)\n+([\s\S]*)$/,
    ) ?? [];
  const guide = { id: `${id}--guide`, name: 'Guide', title, content };

  return { [guide.id]: guide };
}

interface Page {
  examples: Map<string, string>;
  files: string[];
}

const pages = new Map<string, Page & { time: number }>();

const lastEdit = (files: string[]) =>
  Math.max(
    ...files.map(
      (file) => statSync(file, { throwIfNoEntry: false })?.mtimeMs ?? Infinity,
    ),
  );

/**
 * The code of a page's stories, by their id: what "Open in StackBlitz" opens.
 * The framework's snippet is only the template, without the functions, data and
 * imports it uses. The dev server asks on every read, so a page is written again
 * only once one of the files it's read from changes.
 */
async function examplesOf(storiesPath: string) {
  const file = fileURLToPath(new URL(`../${storiesPath}`, import.meta.url));
  const written = pages.get(file);

  if (written && written.time === lastEdit(written.files)) {
    return written.examples;
  }

  const page: Page = await createExamples()(file);

  pages.set(file, { ...page, time: lastEdit(page.files) });

  return page.examples;
}

/**
 * Agents get an MDX page's source, so the `{synced.react}` in one is replaced
 * with the version the page shows.
 */
function fillInVersions(manifests: Manifests | undefined) {
  const { docs = {} } = (manifests?.docs ?? {}) as {
    docs?: Record<string, { content?: string }>;
  };
  const versions = Object.entries(
    carbonVersions(
      readFileSync(
        new URL('../../pnpm-workspace.yaml', import.meta.url),
        'utf8',
      ),
    ),
  );

  for (const page of Object.values(docs)) {
    for (const [name, version] of versions) {
      page.content = page.content?.replaceAll(`{synced.${name}}`, version);
    }
  }
}

export const experimental_manifests = async (
  manifests: Manifests | undefined,
  { watch }: { watch?: boolean } = {},
) => {
  fillInVersions(manifests);

  const byFile = barrelExports();

  const components = manifests?.components?.components ?? {};

  for (const [id, component] of Object.entries(components)) {
    // An `Examples/` page is a recipe to copy, built from code that isn't in
    // the package, so agents get no component page for it.
    if (id.startsWith('examples-')) {
      delete components[id];

      continue;
    }

    // The framework imports each component from its file:
    // `import Name from 'carbon-components-ember/components/<file>';`.
    const file = component.import?.match(
      /carbon-components-ember\/components\/([^'"]+)/,
    )?.[1];
    const exported = file ? byFile.get(file) : undefined;

    if (exported?.names.has(component.name)) {
      component.import = `import { ${component.name} } from 'carbon-components-ember/${exported.barrel}';`;
    }

    const examples = await examplesOf(component.path).catch((error: Error) => {
      // On the dev server, it's being edited: the page keeps the framework's
      // snippets meanwhile.
      if (watch) {
        return undefined;
      }

      throw new Error(`The examples of ${component.path}: ${error.message}`, {
        cause: error,
      });
    });

    if (examples) {
      // Those that the docs page leaves out have no example.
      component.stories = component.stories
        .filter((story) => examples.has(story.id))
        .map((story) => ({ ...story, snippet: examples.get(story.id) }));
    }

    const docs = guideOf(id, component.path);

    if (docs) {
      // Not in Storybook's types, though its MCP server reads it.
      Object.assign(component, { docs });
    }
  }

  return { ...manifests, icons: iconsManifest(), tokens: tokensManifest() };
};
