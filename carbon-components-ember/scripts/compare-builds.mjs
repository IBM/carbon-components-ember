/**
 * Compares this checkout with another, both built, and writes what it finds
 * to `<out>/report.md`:
 *
 * - the size of each entry point, minified, without its dependencies;
 * - the size of styles.css, and of what the test app's production build loads;
 * - with `--times`, how long ESLint and the type check take without a cache.
 *
 * `<out>/notable` exists when a difference is worth a comment.
 *
 * Usage: node scripts/compare-builds.mjs <other checkout> <out> [--times]
 */

import { spawn } from 'node:child_process';
import { once } from 'node:events';
import fs from 'node:fs';
import path from 'node:path';
import { parseArgs } from 'node:util';
import { gzipSync } from 'node:zlib';
import { build } from 'vite';

const PACKAGE = 'carbon-components-ember';
const ENTRY_POINTS = [
  'components',
  'ai-chat',
  'charts',
  'ibm-products',
  'icons',
];
const COMMANDS = {
  ESLint: ['eslint', '.'],
  Types: ['ember-tsc', '--noEmit'],
};
const RUNS = 2;

/** The size of some files together, as they are and each gzipped. */
function sizeOf(contents) {
  let raw = 0;
  let gzip = 0;

  for (const content of contents) {
    raw += Buffer.byteLength(content);
    gzip += gzipSync(content).length;
  }

  return { raw, gzip };
}

/** An entry point and all it imports from the package, minified. */
async function entryPointSize(input) {
  // Not `build.lib`, which keeps whitespace, and comments with file paths.
  const { output } = await build({
    configFile: false,
    logLevel: 'error',
    build: {
      modulePreload: false,
      rolldownOptions: {
        external: (id) => !/^[./]/.test(id),
        input,
        preserveEntrySignatures: 'strict',
      },
      write: false,
    },
  });

  return sizeOf(
    output.filter(({ type }) => type === 'chunk').map(({ code }) => code),
  );
}

/**
 * The files of a built app that its page can load: those `index.html` names,
 * those they name, and so on. The rest are its tests'.
 */
export function pageFiles(html, assets) {
  const found = new Set();

  const search = (text) => {
    for (const [name, content] of Object.entries(assets)) {
      if (!found.has(name) && text.includes(name)) {
        found.add(name);
        search(content);
      }
    }
  };

  search(html);

  return [...found].sort();
}

/** Each size of a built checkout, by what the report calls it. */
async function sizes(checkout) {
  const dist = path.join(checkout, PACKAGE, 'dist');
  const app = path.join(checkout, 'test-app/dist');
  const found = {};

  for (const name of ENTRY_POINTS) {
    const entry = path.join(dist, `${name}.js`);

    if (fs.existsSync(entry)) {
      found[`\`${name}\``] = await entryPointSize(entry);
    }
  }

  found['`styles.css`'] = sizeOf([
    fs.readFileSync(path.join(dist, 'styles.css'), 'utf-8'),
  ]);

  const assets = Object.fromEntries(
    fs
      .readdirSync(path.join(app, 'assets'))
      .map((name) => [
        name,
        fs.readFileSync(path.join(app, 'assets', name), 'utf-8'),
      ]),
  );
  const files = pageFiles(
    fs.readFileSync(path.join(app, 'index.html'), 'utf-8'),
    assets,
  );

  for (const [type, label] of [
    ['.js', "The test app's JavaScript"],
    ['.css', "The test app's CSS"],
  ]) {
    found[label] = sizeOf(
      files.filter((name) => name.endsWith(type)).map((name) => assets[name]),
    );
  }

  return found;
}

/** How long a command takes in a checkout's package, in seconds. */
async function time(checkout, [bin, ...args]) {
  const cwd = path.join(checkout, PACKAGE);
  const start = performance.now();
  const command = spawn(path.join(cwd, 'node_modules/.bin', bin), args, {
    cwd,
    stdio: 'ignore',
  });
  const [status] = await once(command, 'close');

  return { seconds: (performance.now() - start) / 1000, passed: status === 0 };
}

/**
 * Each command's fastest run in both checkouts, by its name. The two run at
 * the same time, so whatever else slows the machine slows both.
 */
async function times(base, head) {
  const found = {};

  for (const [name, command] of Object.entries(COMMANDS)) {
    const runs = [];

    for (let i = 0; i < RUNS; i++) {
      runs.push(await Promise.all([time(base, command), time(head, command)]));
    }

    const [before, after] = [0, 1].map((side) => ({
      seconds: Math.min(...runs.map((run) => run[side].seconds)),
      passed: runs.every((run) => run[side].passed),
    }));

    found[name] = { base: before, head: after };
  }

  return found;
}

const bytes = (count) =>
  Math.abs(count) < 1000 ? `${count} B` : `${(count / 1000).toFixed(1)} kB`;
const signed = (count) => `${count > 0 ? '+' : ''}${bytes(count)}`;
const size = (found) =>
  found ? `${bytes(found.raw)} (${bytes(found.gzip)})` : 'none';

function sizeRow([name, base, head]) {
  const raw = (head?.raw ?? 0) - (base?.raw ?? 0);
  const gzip = (head?.gzip ?? 0) - (base?.gzip ?? 0);

  return `| ${name} | ${size(base)} | ${size(head)} | ${signed(raw)} (${signed(gzip)}) |`;
}

const seconds = (found) =>
  `${found.seconds.toFixed(1)} s${found.passed ? '' : ', failed'}`;

/**
 * The report as Markdown, and whether a difference in it is worth a comment:
 * 1% of a gzipped size, if that's at least half a kilobyte, or 15% of a time,
 * which varies by itself.
 */
export function compare(base, head, timed = {}) {
  const changed = [...new Set([...Object.keys(base), ...Object.keys(head)])]
    .map((name) => [name, base[name], head[name]])
    .filter(
      ([, before, after]) =>
        before?.raw !== after?.raw || before?.gzip !== after?.gzip,
    );
  const lines = [];

  if (changed.length) {
    lines.push(
      '| | Base | This PR | Difference |',
      '| --- | ---: | ---: | ---: |',
      ...changed.map(sizeRow),
      '',
      'In brackets, the gzipped size. An entry point is all of its modules, minified, without the dependencies; the test app has both.',
    );
  } else {
    lines.push('The built package has the same size as the base.');
  }

  const timings = Object.entries(timed);

  if (timings.length) {
    lines.push(
      '',
      '| | Base | This PR | Ratio |',
      '| --- | ---: | ---: | ---: |',
      ...timings.map(
        ([name, { base: before, head: after }]) =>
          `| ${name} | ${seconds(before)} | ${seconds(after)} | ${(after.seconds / before.seconds).toFixed(2)} |`,
      ),
      '',
      `The fastest of ${RUNS} runs each, without a cache, both at the same time.`,
    );
  }

  const notable =
    changed.some(([, before, after]) => {
      const gzip = Math.abs((after?.gzip ?? 0) - (before?.gzip ?? 0));

      return gzip >= 500 && gzip >= (before?.gzip ?? 0) / 100;
    }) ||
    timings.some(([, { base: before, head: after }]) => {
      const ratio = after.seconds / before.seconds;

      return ratio >= 1.15 || ratio <= 1 / 1.15;
    });

  return { notable, report: `${lines.join('\n')}\n` };
}

if (import.meta.main) {
  const { positionals, values } = parseArgs({
    allowPositionals: true,
    options: { times: { type: 'boolean', default: false } },
  });
  const [other, out] = positionals.map((each) => path.resolve(each));
  const here = path.resolve(import.meta.dirname, '../..');
  const { notable, report } = compare(
    await sizes(other),
    await sizes(here),
    values.times ? await times(other, here) : {},
  );

  fs.mkdirSync(out, { recursive: true });
  fs.writeFileSync(path.join(out, 'report.md'), report);

  if (notable) {
    fs.writeFileSync(path.join(out, 'notable'), '');
  }

  console.log(report);
}
