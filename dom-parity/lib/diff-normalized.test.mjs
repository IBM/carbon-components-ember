import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { applyKnownDifferences, diffNormalized } from './diff-normalized.mjs';

const element = (tag, properties = {}) => ({
  type: 'element',
  tag,
  classes: [],
  attributes: {},
  style: {},
  children: [],
  ...properties,
});

const text = (value) => ({ type: 'text', text: value });

test('a known wrapper tag difference leaves trigger regressions visible', () => {
  const react = element('div', {
    classes: ['wrapper'],
    attributes: { role: 'group' },
    style: { display: 'inline-block' },
    children: [element('a', { attributes: { 'aria-describedby': '#1' } })],
  });
  const ember = element('span', { children: [element('a')] });
  const differences = diffNormalized(react, ember);

  assert.deepEqual(differences, [
    { path: 'div', kind: 'tag', detail: { react: 'div', ember: 'span' } },
    {
      path: 'div.classes[wrapper]',
      kind: 'classes-missing',
      detail: 'wrapper',
    },
    {
      path: 'div.attributes.role',
      kind: 'attributes-missing',
      detail: 'group',
    },
    {
      path: 'div.style.display',
      kind: 'style-missing',
      detail: 'inline-block',
    },
    {
      path: 'div > a[0].attributes.aria-describedby',
      kind: 'attributes-missing',
      detail: '#1',
    },
  ]);
  assert.deepEqual(
    applyKnownDifferences(
      differences,
      [{ path: 'div', reason: 'Wrapper tag.' }],
      'href',
    ),
    differences.slice(1),
  );
});

test('compares text, whitespace and child presence below different tags', () => {
  const differences = diffNormalized(
    element('div', { children: [text('Save'), element('svg')] }),
    element('span', {
      whitespaceAround: 'leading',
      children: [{ ...text('Copy'), whitespace: 'trailing' }],
    }),
  );

  assert.deepEqual(
    differences.map(({ kind }) => kind),
    ['tag', 'whitespace', 'text', 'whitespace', 'node-presence'],
  );
});

test('a known difference matches only its exact path and applicable variants', () => {
  const differences = [
    { path: 'div', kind: 'tag' },
    { path: 'div.attributes.role', kind: 'attributes-missing' },
    { path: 'div > a[0]', kind: 'tag' },
    { path: 'div > a[0].attributes.href', kind: 'attributes-missing' },
  ];
  const known = [
    { path: 'div', reason: 'Wrapper tag.', variant: ['href', 'disabled'] },
    { path: 'div > a[0]', reason: 'Trigger tag.', variant: 'disabled' },
  ];

  assert.deepEqual(
    applyKnownDifferences(differences, known, 'href'),
    differences.slice(1),
  );
  assert.deepEqual(applyKnownDifferences(differences, known, 'disabled'), [
    differences[1],
    differences[3],
  ]);
  assert.deepEqual(
    applyKnownDifferences(differences, known, 'default'),
    differences,
  );
});

test('presence and node-type differences remain terminal', () => {
  assert.deepEqual(diffNormalized(element('button'), null), [
    {
      path: 'button',
      kind: 'node-presence',
      detail: { react: 'button', ember: '(missing)' },
    },
  ]);
  assert.deepEqual(diffNormalized(element('button'), text('Save')), [
    {
      path: 'button',
      kind: 'node-type',
      detail: { react: 'element', ember: 'text' },
    },
  ]);
});

test('the Button allowlist preserves checks inside its documented wrapper gap', () => {
  const fixture = JSON.parse(
    readFileSync(new URL('../fixtures/Button.json', import.meta.url)),
  );
  const known = JSON.parse(
    readFileSync(new URL('../known-differences.json', import.meta.url)),
  );
  const allowed = [
    ...known.Button,
    {
      path: 'span > div[0]',
      reason: 'The test fixture uses an alternate wrapper tag.',
    },
  ];
  const react = fixture.variants['icon-only'].dom;
  const ember = structuredClone(react);
  ember.children[0].tag = 'span';
  assert.deepEqual(
    applyKnownDifferences(diffNormalized(react, ember), allowed, 'icon-only'),
    [],
  );

  delete ember.children[0].children[0].attributes['aria-labelledby'];
  assert.deepEqual(
    applyKnownDifferences(diffNormalized(react, ember), allowed, 'icon-only'),
    [
      {
        path: 'span > div[0] > button[0].attributes.aria-labelledby',
        kind: 'attributes-missing',
        detail: '#1',
      },
    ],
  );
});
