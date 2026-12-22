import { module, test } from 'qunit';
import {
  citationHostname,
  insertHighlightMarkdown,
  sortCitations,
} from '#src/components/ai-chat/-conversational-search/citation-utils.ts';

module('Unit | ai-chat/citation-utils', () => {
  test('insertHighlightMarkdown wraps each range, later ones first so offsets hold', (assert) => {
    assert.strictEqual(
      insertHighlightMarkdown('Carbon has tokens and themes.', {
        ranges: [
          { start: 0, end: 6 },
          { start: 11, end: 17 },
        ],
      }),
      '==Carbon== has ==tokens== and themes.',
    );
  });

  test('insertHighlightMarkdown leaves the text alone without ranges, and skips blank ones', (assert) => {
    assert.strictEqual(insertHighlightMarkdown('Text'), 'Text');
    assert.strictEqual(insertHighlightMarkdown('Text', null), 'Text');
    assert.strictEqual(insertHighlightMarkdown('Text', { ranges: [] }), 'Text');
    assert.strictEqual(
      insertHighlightMarkdown('a   b', { ranges: [{ start: 1, end: 4 }] }),
      'a   b',
    );
  });

  test('sortCitations moves citations without ranges last, keeping each group in order', (assert) => {
    const ranges = [{ start: 0, end: 1 }];

    assert.deepEqual(
      sortCitations([
        { id: 'a' },
        { id: 'b', ranges },
        { id: 'c', ranges: [] },
        { id: 'd', ranges },
      ]),
      [
        { id: 'b', ranges },
        { id: 'd', ranges },
        { id: 'a' },
        { id: 'c', ranges: [] },
      ],
    );
    assert.strictEqual(sortCitations(null), null);
    assert.strictEqual(sortCitations(undefined), null);
  });

  test('citationHostname returns the hostname, or undefined for a bad URL', (assert) => {
    assert.strictEqual(
      citationHostname('https://carbondesignsystem.com/components/overview'),
      'carbondesignsystem.com',
    );
    assert.strictEqual(citationHostname('not a url'), undefined);
  });
});
