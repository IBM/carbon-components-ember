import { module, test } from 'qunit';
import { hidesLines } from '#src/utils/truncation.ts';

module('Unit | Utility | truncation', function () {
  test('hidesLines counts a line, not the glyphs that overhang the last one', function (assert) {
    const element = document.createElement('div');
    const content = document.createElement('div');

    Object.assign(element.style, {
      height: '36px',
      lineHeight: '18px',
      overflow: 'hidden',
    });
    element.append(content);
    document.body.append(element);

    const hides = (height: number, lineHeight = '18px') => {
      element.style.lineHeight = lineHeight;
      content.style.height = `${height}px`;

      return hidesLines(element);
    };

    try {
      assert.false(hides(36), 'everything fits');
      assert.false(hides(37), "Firefox's overhang");
      assert.true(hides(54), 'a third line');
      assert.true(hides(54, 'normal'));
    } finally {
      element.remove();
    }
  });
});
