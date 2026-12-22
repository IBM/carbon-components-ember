import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import { test } from 'node:test';

const read = (url) => JSON.parse(readFileSync(url, 'utf8'));

const entries = ['known-differences.json', 'accepted-differences.json'].flatMap(
  (file) =>
    Object.entries(read(new URL(file, import.meta.url))).flatMap(
      ([component, list]) =>
        list.map((entry) => ({ file, component, ...entry })),
    ),
);

// The AI Chat suite compares upstream's components live, with no fixtures.
const isLive = (component) => component.startsWith('AiChat');

test('every entry names a component and variants that have fixtures', () => {
  const problems = [];

  for (const { file, component, path, variant } of entries) {
    if (isLive(component)) {
      continue;
    }

    const fixture = new URL(`fixtures/${component}.json`, import.meta.url);

    if (!existsSync(fixture)) {
      problems.push(`${file}: ${component} has no fixture`);
      continue;
    }

    const { variants } = read(fixture);

    for (const name of [variant ?? []].flat()) {
      if (!(name in variants)) {
        problems.push(`${file}: ${component} ${path} names no "${name}"`);
      }
    }
  }

  assert.deepEqual(problems, []);
});

test('each entry is in one file, once, with a reason', () => {
  const seen = new Map();
  const problems = [];

  for (const { file, component, path, variant, reason } of entries) {
    const key = JSON.stringify([component, path, variant ?? null]);

    if (seen.has(key)) {
      problems.push(`${key} is in ${seen.get(key)} and ${file}`);
    }

    seen.set(key, file);

    if (!reason?.trim()) {
      problems.push(`${key} in ${file} has no reason`);
    }
  }

  assert.deepEqual(problems, []);
});
