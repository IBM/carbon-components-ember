import assert from 'node:assert/strict';
import { test } from 'node:test';

import { jsxText } from './jsx-whitespace.mjs';

test('drops whitespace with a line break in it', () => {
  assert.equal(jsxText('\n  '), '');
  assert.equal(jsxText('\n  Activity\n'), 'Activity');
});

test('joins lines with a space', () => {
  assert.equal(
    jsxText('\n  Lorem ipsum\n  dolor sit\n'),
    'Lorem ipsum dolor sit',
  );
  assert.equal(jsxText('a\n\n  b'), 'a b');
});

test('keeps whitespace within a line', () => {
  assert.equal(jsxText(' '), ' ');
  assert.equal(jsxText(', then '), ', then ');
  assert.equal(jsxText('a  b'), 'a  b');
  assert.equal(jsxText(' a\n  b '), ' a b ');
});

test('turns tabs into spaces, and keeps a no-break space', () => {
  assert.equal(jsxText('a\tb'), 'a b');
  assert.equal(jsxText('\n   \n'), ' ');
});
