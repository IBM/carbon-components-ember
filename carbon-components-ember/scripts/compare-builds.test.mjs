import assert from 'node:assert/strict';
import { test } from 'node:test';

import { compare, pageFiles } from './compare-builds.mjs';

const size = (raw, gzip) => ({ raw, gzip });
const run = (seconds, passed = true) => ({ seconds, passed });

test('it follows the files a page loads, and leaves out its tests', () => {
  assert.deepEqual(
    pageFiles('<script src="/assets/app-1.js"></script>', {
      'app-1.js': 'import "./main-2.js"',
      'lazy-3.js': 'import "./main-2.js"',
      'main-2.js': 'import("./lazy-3.js")',
      'tests-4.js': 'import "./main-2.js"',
    }),
    ['app-1.js', 'lazy-3.js', 'main-2.js'],
  );
});

test('it lists only the sizes that changed', () => {
  const { notable, report } = compare(
    { a: size(100_000, 20_000), b: size(1000, 500) },
    { a: size(102_000, 20_100), b: size(1000, 500) },
  );

  assert.match(
    report,
    /^\| a \| 100\.0 kB \(20\.0 kB\) \| 102\.0 kB \(20\.1 kB\) \| \+2\.0 kB \(\+100 B\) \|$/m,
  );
  assert.doesNotMatch(report, /\| b \|/);
  assert.equal(notable, false, '0.5% is not worth a comment');
});

test('1% of a size is worth a comment, unless it is a few bytes', () => {
  const notable = (before, after) =>
    compare({ a: size(0, before) }, { a: size(0, after) }).notable;

  assert.equal(notable(50_000, 50_500), true);
  assert.equal(notable(50_000, 49_500), true);
  assert.equal(notable(3000, 3400), false);
});

test('it shows an entry point that is new or gone', () => {
  const { report } = compare({ a: size(2000, 900) }, { b: size(3000, 1000) });

  assert.match(report, /\| a \| 2\.0 kB \(900 B\) \| none \| -2\.0 kB/);
  assert.match(report, /\| b \| none \| 3\.0 kB \(1\.0 kB\) \| \+3\.0 kB/);
});

test('it reports nothing when nothing changed', () => {
  assert.deepEqual(compare({ a: size(1, 1) }, { a: size(1, 1) }), {
    notable: false,
    report: 'The built package has the same size as the base.\n',
  });
});

test('it compares times, which vary by themselves', () => {
  const slower = compare(
    {},
    {},
    { ESLint: { base: run(60), head: run(90, false) } },
  );

  assert.match(
    slower.report,
    /\| ESLint \| 60\.0 s \| 90\.0 s, failed \| 1\.50/,
  );
  assert.equal(slower.notable, true);
  assert.equal(
    compare({}, {}, { ESLint: { base: run(60), head: run(66) } }).notable,
    false,
  );
});
