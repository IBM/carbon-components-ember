import assert from 'node:assert/strict';
import { test } from 'node:test';

import { JSDOM } from 'jsdom';

import { diffNormalized } from './diff-normalized.mjs';
import { liftTooltipAttributes, normalizeElement } from './normalize-dom.mjs';

// Glimmer renders a template's whitespace as text nodes of its own.
const render = (...nodes) => {
  const { document } = new JSDOM('<!doctype html><body></body>').window;
  const append = (parent, node) => {
    if (typeof node === 'string') parent.append(document.createTextNode(node));
    else if (node === null) parent.append(document.createComment(''));
    else {
      const [tag, ...children] = node;
      const element = document.createElement(tag);
      children.forEach((child) => append(element, child));
      parent.append(element);
    }
  };
  nodes.forEach((node) => append(document.body, node));
  return document.body.querySelector('*');
};

test('records whitespace at the edges of a run of text', () => {
  const tree = normalizeElement(render(['a', '\n  ', 'Link', null, '\n']));

  assert.deepEqual(tree.children, [
    { type: 'text', text: 'Link', whitespace: 'both' },
  ]);
});

test('ignores whitespace between elements, unless it is all the content', () => {
  const tree = normalizeElement(
    render(['div', '\n  ', ['span', '\n  '], '\n  ', ['span'], '\n']),
  );

  assert.deepEqual(
    tree.children.map((child) => child.children),
    [[{ type: 'text', text: '', whitespace: 'only' }], []],
  );
});

test('records whitespace beside the root', () => {
  const tree = normalizeElement(render('  ', ['button', 'Save'], '\n'));

  assert.equal(tree.whitespaceAround, 'both');
});

test('reads the styles React sets in jsdom as Chrome writes them', () => {
  const span = render(['span']);
  // As React sets `style={{ WebkitLineClamp: 2, transform: '…' }}`.
  span.style.WebkitLineClamp = '2';
  span.style.transform = 'translate(0px, 0px)';

  assert.deepEqual(normalizeElement(span).style, {
    '-webkit-line-clamp': '2',
    transform: 'translate(0px, 0px)',
  });
});

test("keeps a browser's styles, writing a one-argument translate in full", () => {
  const span = render(['span']);
  span.setAttribute(
    'style',
    '-webkit-line-clamp: 3; transform: translate(-50%, 4px) translateX(2px) translate(10px)',
  );

  assert.deepEqual(normalizeElement(span).style, {
    '-webkit-line-clamp': '3',
    transform: 'translate(-50%, 4px) translateX(2px) translate(10px, 0px)',
  });
});

test('reports whitespace React has no counterpart for', () => {
  const react = normalizeElement(render(['a', 'Link']));
  const ember = normalizeElement(render(' ', ['a', 'Link', '\n']));

  assert.deepEqual(diffNormalized(react, ember), [
    {
      path: 'a.whitespaceAround',
      kind: 'whitespace',
      detail: { react: 'none', ember: 'leading' },
    },
    {
      path: 'a > text("Link")[0].whitespace',
      kind: 'whitespace',
      detail: { react: 'none', ember: 'trailing' },
    },
  ]);
});

test('moves the id, role and aria-hidden on tooltip content to its popover', () => {
  const { document } = new JSDOM('<!doctype html><body></body>').window;
  document.body.innerHTML =
    '<span class="cds--popover-container"><span class="cds--popover">' +
    '<span class="cds--popover-content cds--tooltip-content" id="t" role="tooltip" aria-hidden="true">Close</span>' +
    '</span></span>';
  const tree = liftTooltipAttributes(
    normalizeElement(document.body.firstElementChild),
  );
  const popover = tree.children[0];

  assert.deepEqual(popover.attributes, {
    id: '#1',
    role: 'tooltip',
    'aria-hidden': 'true',
  });
  assert.deepEqual(popover.children[0].attributes, {});
});

test('leaves a tooltip attribute its popover has too on both', () => {
  const { document } = new JSDOM('<!doctype html><body></body>').window;
  document.body.innerHTML =
    '<span class="cds--popover-container"><span class="cds--popover" role="dialog">' +
    '<span class="cds--popover-content cds--tooltip-content" id="t" role="tooltip">Close</span>' +
    '</span></span>';
  const tree = liftTooltipAttributes(
    normalizeElement(document.body.firstElementChild),
  );
  const popover = tree.children[0];

  assert.deepEqual(popover.attributes, { role: 'dialog', id: '#1' });
  assert.deepEqual(popover.children[0].attributes, { role: 'tooltip' });
});

test("reads an input's value and checked state from its properties", () => {
  const { document } = new JSDOM('<!doctype html><body></body>').window;
  document.body.innerHTML =
    '<div><input type="text" value="default"><input type="checkbox" checked>' +
    '<input type="radio"><input type="number" value="3"><input type="hidden" value="h">' +
    '<input type="checkbox"></div>';
  const [text, checkbox, radio, number, , mixed] =
    document.querySelectorAll('input');
  // As Glimmer sets them: the properties, not the attributes.
  text.value = 'typed';
  checkbox.checked = false;
  radio.checked = true;
  number.value = '';
  mixed.indeterminate = true;

  assert.deepEqual(
    normalizeElement(document.body.firstElementChild).children.map(
      (input) => input.attributes,
    ),
    [
      { type: 'text', value: 'typed' },
      { type: 'checkbox' },
      { type: 'radio', checked: true },
      { type: 'number' },
      { type: 'hidden', value: 'h' },
      { type: 'checkbox', indeterminate: true },
    ],
  );
});

test('maps a reference to a generated id outside the subtree to one placeholder', () => {
  const { document } = new JSDOM('<!doctype html><body></body>').window;
  document.body.innerHTML =
    '<div><button aria-controls="id-_r_1_ tip-ember12 :r2: «r3» transcript-content-k3x9 missing member1"' +
    ' aria-describedby="hint"></button><p id="hint"></p></div>';
  const [button] = normalizeElement(document.body.firstElementChild).children;

  assert.deepEqual(button.attributes, {
    'aria-controls':
      '#unresolved #unresolved #unresolved #unresolved #unresolved missing member1',
    'aria-describedby': '#1',
  });
});

test('maps an SVG reference to a generated id outside the subtree to the placeholder', () => {
  const { document } = new JSDOM('<!doctype html><body></body>').window;
  document.body.innerHTML =
    '<svg><linearGradient id="g"><stop stop-color="#161616"></stop></linearGradient>' +
    '<path fill="url(#g)"></path><path fill="url(#_r_2_)"></path>' +
    '<use href="#icon-ember3"></use><use href="#icon"></use></svg>';
  const [gradient, found, dangling, use, linked] = normalizeElement(
    document.body.firstElementChild,
  ).children;

  assert.equal(gradient.children[0].attributes['stop-color'], '#161616');
  assert.equal(found.attributes.fill, 'url(#1)');
  assert.equal(dangling.attributes.fill, 'url(#unresolved)');
  assert.equal(use.attributes.href, '#unresolved');
  assert.equal(linked.attributes.href, '#icon');
});
