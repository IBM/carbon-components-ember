import assert from 'node:assert/strict';
import { test } from 'node:test';

import { applyKnownDifferences, diffNormalized } from './diff-normalized.mjs';

const element = (
  tag,
  { classes = [], attributes = {}, style = {} } = {},
  ...children
) => ({
  type: 'element',
  tag,
  classes,
  attributes,
  style,
  children,
});

const paths = (differences) => differences.map(({ path }) => path);

test('compares everything about elements whose tags differ', () => {
  const react = element(
    'div',
    {},
    element(
      'div',
      { classes: ['cds--menu'], attributes: { role: 'menu' } },
      element('button', { attributes: { 'aria-describedby': 'x' } }),
    ),
  );
  const ember = element(
    'div',
    {},
    {
      ...element(
        'span',
        { classes: ['cds--menu'], style: { top: '0px' } },
        element('button'),
      ),
      whitespaceAround: 'both',
    },
  );

  assert.deepEqual(paths(diffNormalized(react, ember)), [
    'div > div[0]',
    'div > div[0].whitespaceAround',
    'div > div[0].attributes.role',
    'div > div[0].style.top',
    'div > div[0] > button[0].attributes.aria-describedby',
  ]);
});

test("an entry for an element's tag doesn't match what's inside it", () => {
  const differences = diffNormalized(
    element(
      'div',
      {},
      element('div', {}, element('button', { attributes: { title: 'x' } })),
    ),
    element('div', {}, element('span', {}, element('button'))),
  );

  assert.deepEqual(
    paths(
      applyKnownDifferences(
        differences,
        [{ path: 'div > div[0]', reason: '' }],
        'default',
      ),
    ),
    ['div > div[0] > button[0].attributes.title'],
  );
});

test("an entry for an element's classes, attributes or style matches each of them", () => {
  const differences = diffNormalized(
    element('ul', {
      classes: ['a'],
      attributes: { role: 'menu' },
      style: { top: '0px' },
    }),
    element('ul', {
      classes: ['b'],
      attributes: { id: 'x' },
      style: { left: '1px' },
    }),
  );
  const unexpected = (path) =>
    paths(
      applyKnownDifferences(differences, [{ path, reason: '' }], 'default'),
    );

  assert.deepEqual(unexpected('ul.style'), [
    'ul.classes[a]',
    'ul.classes[b]',
    'ul.attributes.role',
    'ul.attributes.id',
  ]);
  assert.deepEqual(unexpected('ul.classes'), [
    'ul.attributes.role',
    'ul.attributes.id',
    'ul.style.top',
    'ul.style.left',
  ]);
  assert.deepEqual(unexpected('ul.attributes'), [
    'ul.classes[a]',
    'ul.classes[b]',
    'ul.style.top',
    'ul.style.left',
  ]);
  assert.deepEqual(unexpected('ul'), paths(differences));
});

test('an entry for one class, attribute or text matches only that', () => {
  const differences = diffNormalized(
    element(
      'ul',
      { classes: ['a', 'ab'], attributes: { role: 'menu', 'role-x': 'y' } },
      { type: 'text', text: 'Item' },
    ),
    element('ul', {}, { type: 'text', text: 'Items', whitespace: 'both' }),
  );
  const unexpected = (path) =>
    paths(
      applyKnownDifferences(differences, [{ path, reason: '' }], 'default'),
    );

  assert.deepEqual(unexpected('ul.classes[a]'), [
    'ul.classes[ab]',
    'ul.attributes.role',
    'ul.attributes.role-x',
    'ul > text("Item")[0]',
    'ul > text("Item")[0].whitespace',
  ]);
  assert.deepEqual(unexpected('ul.attributes.role'), [
    'ul.classes[a]',
    'ul.classes[ab]',
    'ul.attributes.role-x',
    'ul > text("Item")[0]',
    'ul > text("Item")[0].whitespace',
  ]);
  assert.deepEqual(unexpected('ul > text("Item")[0]'), [
    'ul.classes[a]',
    'ul.classes[ab]',
    'ul.attributes.role',
    'ul.attributes.role-x',
    'ul > text("Item")[0].whitespace',
  ]);
});

test('an entry with a variant applies to that variant, or each in its list', () => {
  const differences = diffNormalized(
    element('ul', { attributes: { role: 'menu' } }),
    element('ul'),
  );
  const unexpected = (variant, entryVariant) =>
    paths(
      applyKnownDifferences(
        differences,
        [{ path: 'ul.attributes.role', variant: entryVariant, reason: '' }],
        variant,
      ),
    );

  assert.deepEqual(unexpected('open', 'open'), []);
  assert.deepEqual(unexpected('closed', 'open'), ['ul.attributes.role']);
  assert.deepEqual(unexpected('closed', ['open', 'closed']), []);
  assert.deepEqual(unexpected('small', ['open', 'closed']), [
    'ul.attributes.role',
  ]);
});
