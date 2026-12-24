import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  applyKnownDifferences,
  compareIn,
  differencesFor,
  diffNormalized,
  lookExceptions,
  takeStaleDifferences,
  withDocumentedStyles,
} from './diff-normalized.mjs';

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

test('an entry with `inside` matches everything in its element', () => {
  const option = (...children) =>
    element('ul', {}, element('li', {}, ...children), element('li', {}));
  const differences = diffNormalized(
    option(element('input', { attributes: { type: 'checkbox' } })),
    option(element('div', { classes: ['box'] }, element('span', {}))),
  );
  const unexpected = (path, inside) =>
    paths(
      applyKnownDifferences(
        differences,
        [{ path, inside, reason: '' }],
        'default',
      ),
    );

  assert.ok(differences.length > 1);
  assert.deepEqual(unexpected('ul > li[0]', true), []);
  assert.deepEqual(unexpected('ul > li[0]'), paths(differences));
  assert.deepEqual(unexpected('ul > li[1]', true), paths(differences));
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

test('lists the entries, of the components a scope compared, that document nothing', () => {
  const differences = diffNormalized(
    element('ul', {
      classes: ['a'],
      attributes: { role: 'menu', 'aria-label': 'Menu' },
    }),
    element('ul'),
  );
  const file = {
    Menu: [
      { path: 'ul.attributes', reason: '' },
      { path: 'ul.attributes.role', reason: '' },
      { path: 'ul.classes[a]', reason: '' },
      { path: 'ul.attributes.id', reason: '' },
      { path: 'ul.classes[a]', variant: 'closed', reason: '' },
    ],
    Tabs: [{ path: 'ul.attributes.role', reason: '' }],
  };
  const scope = Symbol('menu');

  compareIn(scope);
  applyKnownDifferences(differences, differencesFor('Menu', file), 'open');

  assert.deepEqual(takeStaleDifferences(scope, [file]), [
    {
      component: 'Menu',
      path: 'ul.attributes.role',
      variant: undefined,
      matches: 'only what another entry matches',
    },
    {
      component: 'Menu',
      path: 'ul.attributes.id',
      variant: undefined,
      matches: 'nothing',
    },
    {
      component: 'Menu',
      path: 'ul.classes[a]',
      variant: 'closed',
      matches: 'nothing',
    },
  ]);
  assert.deepEqual(takeStaleDifferences(scope, [file]), [], 'it takes them');
});

test('of entries that match the same differences, lists all but the first', () => {
  const differences = diffNormalized(
    element('ul', { attributes: { role: 'menu' } }),
    element('ul'),
  );
  const known = { Menu: [{ path: 'ul.attributes', reason: '' }] };
  const accepted = {
    Menu: [
      { path: 'ul.attributes.role', reason: '' },
      { path: 'ul.attributes.role', variant: 'open', reason: '' },
    ],
  };
  const scope = Symbol('menu');

  compareIn(scope);
  applyKnownDifferences(
    differences,
    differencesFor('Menu', known, accepted),
    'open',
  );

  assert.deepEqual(
    takeStaleDifferences(scope, [known, accepted]).map(({ path, variant }) => [
      path,
      variant,
    ]),
    [
      ['ul.attributes.role', undefined],
      ['ul.attributes.role', 'open'],
    ],
  );
});

test('keeps the first of entries matching the same differences, wherever the broader one is', () => {
  const differences = diffNormalized(
    element('ul', { attributes: { role: 'menu', 'aria-label': 'Menu' } }),
    element('ul'),
  );
  const file = {
    Menu: [
      { path: 'ul.attributes.role', reason: '' },
      { path: 'ul.attributes.aria-label', reason: '' },
      { path: 'ul.attributes', reason: '' },
    ],
  };
  const scope = Symbol('menu');

  compareIn(scope);
  applyKnownDifferences(differences, differencesFor('Menu', file), 'open');

  assert.deepEqual(
    takeStaleDifferences(scope, [file]).map(({ path }) => path),
    ['ul.attributes'],
  );
});

test("leaves another scope's comparisons to it", () => {
  const differences = diffNormalized(
    element('ul', { attributes: { role: 'menu' } }),
    element('ul'),
  );
  const file = {
    Menu: [
      { path: 'ul.attributes.role', variant: 'open', reason: '' },
      { path: 'ul.attributes.role', variant: 'closed', reason: '' },
    ],
    Tabs: [{ path: 'ul.attributes.role', reason: '' }],
  };
  const menu = Symbol('menu');
  const tabs = Symbol('tabs');

  compareIn(menu);
  applyKnownDifferences(differences, differencesFor('Menu', file), 'open');
  compareIn(tabs);
  applyKnownDifferences(differences, differencesFor('Tabs', file), 'default');

  assert.deepEqual(takeStaleDifferences(tabs, [file]), []);

  compareIn(menu);
  applyKnownDifferences(differences, differencesFor('Menu', file), 'closed');

  assert.deepEqual(takeStaleDifferences(menu, [file]), []);
});

test('lists the entries of the components a scope owns but never compared', () => {
  const file = {
    AiChatMarkdown: [{ path: 'div.attributes.role', reason: '' }],
    Menu: [{ path: 'ul.attributes.role', reason: '' }],
  };

  assert.deepEqual(
    takeStaleDifferences(Symbol('ai chat'), [file], (component) =>
      component.startsWith('AiChat'),
    ),
    [
      {
        component: 'AiChatMarkdown',
        path: 'div.attributes.role',
        variant: undefined,
        matches: 'nothing',
      },
    ],
  );
});

test('accepts a look only with what to leave out of it', () => {
  const differences = [
    { path: 'look', kind: 'look', detail: ['ours: text'] },
    { path: 'look without h2', kind: 'look', detail: ['React: box'] },
  ];
  const left = (entries) => {
    compareIn(Symbol('looks'));

    return applyKnownDifferences(differences, entries, 'open').map(
      ({ path }) => path,
    );
  };
  const entries = [
    { path: 'look', without: 'h2', variant: 'open', reason: '' },
    { path: 'look', without: 'th, td', reason: '' },
    { path: 'look', reason: '' },
  ];

  assert.equal(lookExceptions(entries, 'open'), 'h2, th, td');
  assert.equal(lookExceptions(entries, 'closed'), 'th, td');
  assert.equal(lookExceptions([entries[2]], 'open'), '');
  assert.deepEqual(left(entries), ['look without h2']);
  assert.deepEqual(left([entries[2]]), ['look', 'look without h2']);
});

test('takes our values for documented styles, on the elements where we set one', () => {
  const react = element(
    'div',
    { style: { height: '0px', color: 'red' } },
    { type: 'text', text: 'Text' },
    element('ul', { style: { visibility: 'hidden', top: '0px' } }),
    element('textarea', { style: { width: '100%' } }),
  );
  const ember = element(
    'div',
    { style: { height: '96px', color: 'blue' } },
    { type: 'text', text: 'Text' },
    element('ul', { style: { top: '20px', left: '4px' } }),
    element('textarea'),
  );
  const entries = [
    { path: 'div.style.height', variant: 'open', reason: '' },
    { path: 'div > ul[1].style', reason: '' },
    { path: 'div > textarea[2].style.width', reason: '' },
  ];
  const styles = (variant) => {
    const { style, children } = withDocumentedStyles(
      react,
      ember,
      entries,
      variant,
    );

    return [style, ...children.slice(1).map((child) => child.style)];
  };

  assert.deepEqual(styles('open'), [
    { height: '96px', color: 'red' },
    { top: '20px', left: '4px' },
    { width: '100%' },
  ]);
  assert.deepEqual(styles('closed')[0], { height: '0px', color: 'red' });
  assert.equal(withDocumentedStyles(null, ember, entries, 'open'), null);

  const inside = [{ path: 'div', inside: true, reason: '' }];

  assert.deepEqual(
    withDocumentedStyles(react, ember, inside, 'open'),
    react,
    'not where the markup inside differs',
  );
});
