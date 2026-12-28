/**
 * The StackBlitz projects of the stories: each is a small app, as `test-app`
 * is, whose application template is the story. Agents read the same code as the
 * story's example (.storybook/manifests.ts).
 */

import fs from 'node:fs';
import path from 'node:path';

import * as prettier from 'prettier';
import { preprocessCSS } from 'vite';

import { isUsed, Module } from './source.mjs';
import { Code, describe, readDocsStories, storyApp } from './story-app.mjs';

const root = path.resolve(import.meta.dirname, '../..');
const src = path.join(root, 'src');
const storybook = path.join(root, '.storybook');
const testApp = path.join(root, '../test-app');

/**
 * Stands for this Storybook's address in the projects. The button fills it in
 * (see .storybook/stackblitz.ts), as only the page knows where it's published.
 */
export const STORYBOOK = '%STORYBOOK%';

// The addon, packed next to that Storybook.
const PACKAGE = 'carbon-components-ember.tgz';

const read = (...parts) => fs.readFileSync(path.join(...parts), 'utf8');
const readJson = (...parts) => JSON.parse(read(...parts));

const manifest = readJson(root, 'package.json');

// `test-app` builds the projects in CI, so they use what it does.
const versions = readJson(testApp, 'package.json').devDependencies;

// A catalog's versions come from pnpm-workspace.yaml.
const catalogs = new Map(
  [
    ...read(root, '../pnpm-workspace.yaml').matchAll(
      /^ {4}'?([^\s':]+)'?: ([\^~]?\d[\w.-]*)$/gm,
    ),
  ].map(([, name, version]) => [name, version]),
);

function versionOf(name) {
  const version = versions[name]?.startsWith('catalog:')
    ? catalogs.get(name)
    : versions[name];

  if (!version) {
    throw new Error(`it imports ${name}, which test-app doesn't have`);
  }

  return version;
}

// Only the projects that have ember-concurrency get its plugin.
const babelConfig = read(testApp, 'babel.config.mjs');
const CONCURRENCY = "    'ember-concurrency/async-arrow-task-transform',\n";

if (!babelConfig.includes(CONCURRENCY)) {
  throw new Error("test-app's Babel config has another ember-concurrency line");
}

// What `test-app` needs to run, rather than to be tested.
const APP_DEPENDENCIES = [
  '@babel/core',
  '@babel/plugin-transform-typescript',
  '@babel/runtime',
  '@carbon/styles',
  '@embroider/core',
  '@embroider/macros',
  '@embroider/vite',
  '@glimmer/component',
  '@rollup/plugin-babel',
  'babel-plugin-ember-template-compilation',
  'decorator-transforms',
  'ember-source',
  'vite',
];

const byName = ([a], [b]) => (a < b ? -1 : 1);

function packageJson(id, packages) {
  const dependencies = [...new Set([...APP_DEPENDENCIES, ...packages])].map(
    (name) => [name, versionOf(name)],
  );

  dependencies.push(['carbon-components-ember', `file:${PACKAGE}`]);

  return {
    name: id,
    private: true,
    type: 'module',
    scripts: {
      // npm can't download it in StackBlitz: GitHub Pages refuses the preflight
      // that the browser sends for npm's headers.
      start: `curl -sLo ${PACKAGE} ${STORYBOOK}${PACKAGE} && npm install && vite`,
      dev: 'vite',
      build: 'vite build',
    },
    stackblitz: { installDependencies: false, startCommand: 'npm start' },
    dependencies: Object.fromEntries(dependencies.sort(byName)),
    // It works with Babel 8, but its peer range doesn't have it yet, which npm
    // refuses.
    overrides: { '@rollup/plugin-babel': { '@babel/core': '$@babel/core' } },
  };
}

/** The barrel that exports a component, and under which names. */
function readBarrels() {
  const exports = new Map();

  for (const barrel of ['components', 'ai-chat', 'charts', 'ibm-products']) {
    const source = read(src, `${barrel}.ts`);

    for (const [, specifiers, file] of source.matchAll(
      /export \{([^}]*)\} from '\.\/([^']+)'/g,
    )) {
      const names = new Map(
        specifiers.split(',').flatMap((specifier) => {
          const [name, as = name] = specifier.trim().split(/\s+as\s+/);

          return name ? [[name, as]] : [];
        }),
      );

      exports.set(path.join(src, file), { barrel, names });
    }
  }

  return exports;
}

/** The path the package exports a file at, if it does. */
function exportedAs(file) {
  const name = `./${path.relative(src, file).replace(/\.g?ts$/, '')}`;

  return Object.keys(manifest.exports).some((key) =>
    key.endsWith('/*') ? name.startsWith(key.slice(0, -1)) : key === name,
  )
    ? name.replace('.', 'carbon-components-ember')
    : undefined;
}

const format = async (code, file) => {
  const filepath = path.join(root, file);

  return prettier.format(code, {
    ...(await prettier.resolveConfig(filepath)),
    filepath,
  });
};

const classNames = (css) =>
  new Set([...css.matchAll(/\.([a-z][\w-]*)/gi)].map(([, name]) => name));

class Project {
  packages = new Set();
  packageStyles = new Set();
  // What the app has of our files that the package doesn't export, such as
  // fixtures, by their path in the app.
  #copies = new Map();
  #styles = new Set();

  constructor(barrels, load, vite) {
    this.barrels = barrels;
    this.load = load;
    this.vite = vite;
  }

  /**
   * The `import` statements for what a module of the app needs. Its code can
   * need less than it refers to, as a story leaves out the blocks that its args
   * don't show.
   */
  importsOf(imports, from, code) {
    const statements = new Map();

    const add = (source, { name, isType }, local) => {
      // A type import takes a default or names, not both.
      const isAlone = isType && name === 'default';
      const key = `${isType ? 'type ' : ''}${source}${isAlone ? ' default' : ''}`;

      if (!statements.has(key)) {
        statements.set(key, { source, isType, names: [] });
      }

      statements.get(key).names.push([name, local]);
    };

    for (const [source, names] of imports) {
      for (const [local, imported] of names) {
        if (code && !isUsed(local, code)) {
          continue;
        }

        const [to, name] = this.#resolve(source, imported, from);

        add(to, { ...imported, name }, local);
      }
    }

    const written = [...statements.values()].map(
      ({ source, isType, names }) => {
        const main = names.find(([name]) => name === 'default')?.[1];
        const all = names.find(([name]) => name === '*')?.[1];
        const others = names
          .filter(([name]) => !['default', '*'].includes(name))
          .map(([name, local]) =>
            name === local ? name : `${name} as ${local}`,
          )
          .sort();
        const clause = [
          main,
          all && `* as ${all}`,
          others.length && `{ ${others.join(', ')} }`,
        ].filter(Boolean);

        return {
          source,
          isType,
          code: `import ${isType ? 'type ' : ''}${clause.join(', ')} from '${source}';`,
        };
      },
    );

    // Packages, then our own, then the app's files.
    const place = ({ source }) =>
      source.startsWith('.')
        ? 2
        : Number(source.startsWith('carbon-components-ember'));

    written.sort(
      (a, b) =>
        place(a) - place(b) || a.source.localeCompare(b.source, 'en-US'),
    );

    return [false, true]
      .map((isType) =>
        written
          .filter((statement) => statement.isType === isType)
          .map(({ code }) => code)
          .join('\n'),
      )
      .filter(Boolean)
      .join('\n\n');
  }

  // Where the app imports something from, and under which name.
  #resolve(source, { name, isType }, from) {
    const file = source.startsWith('#storybook/')
      ? path.join(storybook, source.slice('#storybook/'.length))
      : source.startsWith('#src/')
        ? path.join(src, source.slice('#src/'.length))
        : source;

    if (!path.isAbsolute(file)) {
      this.#addPackage(source);

      return [source, name];
    }

    const barrel = this.barrels.get(file);

    if (!isType && barrel?.names.has(name)) {
      return [
        `carbon-components-ember/${barrel.barrel}`,
        barrel.names.get(name),
      ];
    }

    const exported = file.startsWith(src) && exportedAs(file);

    if (exported) {
      return [exported, name];
    }

    const copy = this.#copy(file, name);
    const to = path.posix.relative(path.posix.dirname(from), copy);

    return [to.startsWith('.') ? to : `./${to}`, name];
  }

  #addPackage(source) {
    const name = source
      .split('/')
      .slice(0, source.startsWith('@') ? 2 : 1)
      .join('/');

    // `@ember/helper` comes with ember-source, and `@glint/template` has only
    // types, which the build leaves out.
    const isEmbers = name.startsWith('@ember/') && !versions[name];

    if (!isEmbers && !['@glimmer/tracking', '@glint/template'].includes(name)) {
      this.packages.add(name);
    }
  }

  // Takes what's needed of a file, and of those it imports.
  #copy(file, name) {
    if (file === path.join(src, 'utils/context.ts')) {
      throw new Error("the addon's contexts don't reach a copy of its context");
    }

    const to = `app/${path.relative(file.startsWith(src) ? src : storybook, file)}`;
    const copy = this.#copies.get(to) ?? new Code(this.load(file));

    this.#copies.set(to, copy);

    if (!copy.has(name)) {
      copy.include(name);
      this.importsOf(copy.imports, to);
    }

    return to;
  }

  /** The code of the copied files, by their path in the app. */
  copies() {
    return [...this.#copies].map(([to, copy]) => {
      this.addStyles(copy.styles);

      return [
        to,
        [this.importsOf(copy.imports, to), ...copy.declarations()].join('\n\n'),
      ];
    });
  }

  addStyles(sources) {
    for (const source of sources) {
      const file = source.replace(/^#storybook/, storybook);

      if (path.isAbsolute(file)) {
        this.#styles.add(file);
      } else {
        // A package's own, such as the charts'.
        this.#addPackage(source);
        this.packageStyles.add(source);
      }
    }
  }

  /** The styles of the classes the app has. */
  async styles(code) {
    const styles = [];

    for (const file of this.#styles) {
      const { code: css } = await preprocessCSS(read(file), file, this.vite);

      if ([...classNames(css)].some((name) => code.includes(name))) {
        styles.push(css);
      }
    }

    return styles.join('\n');
  }
}

const PADDING = {
  // As Storybook lays a story out.
  padded: 'body {\n  padding: 1rem;\n}\n',
  centered:
    'body {\n  display: grid;\n  min-height: 100vh;\n  place-items: center;\n}\n',
  fullscreen: '',
};

// Reads the modules that a stories file uses once. It's read again with its
// stories, as an edit can be to any of them.
function loader(modules = new Map()) {
  return (source, from) => {
    const file = source.startsWith('#storybook/')
      ? path.join(storybook, source.slice('#storybook/'.length))
      : path.resolve(from ? path.dirname(from.file) : root, source);

    if (!modules.has(file)) {
      modules.set(file, new Module(file));
    }

    return modules.get(file);
  };
}

const MAIN = 'app/templates/application.gts';

/** A story as the app's template, with the files it needs of ours. */
function write(module, objects, load, barrels, vite) {
  const app = new Project(barrels, load, vite);
  const story = storyApp(module, objects, load);
  const imports = app.importsOf(story.imports, MAIN, story.code);
  const copies = app.copies();

  app.addStyles(story.styles);

  const packageStyles = [...app.packageStyles].map(
    (file) => `import '${file}';`,
  );

  return {
    app,
    code: [...packageStyles, imports, story.code].join('\n\n'),
    copies,
    layout: story.layout,
  };
}

/** Files Storybook serves (`.storybook/public`), and links to its pages. */
function withStorybookUrls(code, assets) {
  return code
    .replaceAll('./?path=', `${STORYBOOK}?path=`)
    .replace(/(?<=["'`])[\w-]+\/[\w./-]+\.\w+(?=["'`])/g, (file) =>
      assets.has(file) ? `${STORYBOOK}${file}` : file,
    );
}

/**
 * Returns a function that writes the projects of a stories file, by export.
 * Styles are compiled with Vite, which takes its resolved config.
 */
export function createProjects(vite) {
  const barrels = readBarrels();
  const assets = new Set(
    fs
      .readdirSync(path.join(storybook, 'public'), { recursive: true })
      .map((file) => file.replaceAll(path.sep, '/')),
  );

  async function project(module, load, name, objects) {
    const { id, title } = describe(objects, name);
    const { app, code, copies, layout } = write(
      module,
      objects,
      load,
      barrels,
      vite,
    );
    const css = await app.styles([code, ...copies.flat()].join('\n'));
    const files = [
      [MAIN, code],
      ...copies,
      ['app/styles.css', PADDING[layout ?? 'padded'] + css],
      ['package.json', JSON.stringify(packageJson(id, app.packages))],
      ...(app.packages.has('ember-concurrency')
        ? [['babel.config.mjs', babelConfig]]
        : []),
    ];

    return {
      title,
      files: Object.fromEntries(
        await Promise.all(
          files.map(async ([file, contents]) => [
            file,
            await format(withStorybookUrls(contents, assets), file),
          ]),
        ),
      ),
    };
  }

  return async function projectsOf(file) {
    const module = new Module(file);
    const load = loader();
    const projects = {};

    for (const [name, objects] of readDocsStories(module)) {
      try {
        projects[name] = await project(module, load, name, objects);
      } catch (error) {
        throw new Error(
          `The StackBlitz project of ${name} in ${path.relative(root, file)}: ${error.message}`,
          { cause: error },
        );
      }
    }

    return projects;
  };
}

/**
 * Returns a function that writes a stories file's stories as code to read, by
 * their id: the template, then the files it needs of ours, each after a comment
 * with its path. Also returns the files that it read them from.
 */
export function createExamples() {
  const barrels = readBarrels();

  return async function examplesOf(file) {
    const module = new Module(file);
    const modules = new Map();
    const load = loader(modules);
    const examples = new Map();

    for (const [name, objects] of readDocsStories(module)) {
      const { code, copies } = write(module, objects, load, barrels);
      const files = [[MAIN, code], ...copies].map(async ([to, contents]) => {
        const formatted = (await format(contents, to)).trim();

        return to === MAIN ? formatted : `// ${to}\n${formatted}`;
      });

      examples.set(
        describe(objects, name).id,
        (await Promise.all(files)).join('\n\n'),
      );
    }

    return { examples, files: [file, ...modules.keys()] };
  };
}

/** The files that every project has. */
export function appFiles() {
  const app = path.join(import.meta.dirname, 'app');

  return {
    'index.html': read(app, 'index.html'),
    'vite.config.mjs': read(app, 'vite.config.mjs'),
    'babel.config.mjs': babelConfig.replace(CONCURRENCY, ''),
    'app/app.ts': read(app, 'app/app.ts'),
  };
}
