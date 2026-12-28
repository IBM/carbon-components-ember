import assert from 'node:assert/strict';
import { test } from 'node:test';

import { withoutRepeats } from './examples.mjs';

const text = 'x'.repeat(300);
const main = (...declarations) =>
  [
    "import { Button } from 'carbon-components-ember/components';",
    ...declarations,
    '<template><Button>{{LONG}}</Button></template>',
  ].join('\n\n');

test('it lists a long declaration once a page', () => {
  const shown = new Map();
  const first = main(`// The text.\nconst LONG = '${text}';`, 'const a = 1;');

  assert.equal(withoutRepeats(first, shown), first);
  assert.equal(
    withoutRepeats(first, shown),
    `// As in an example above: LONG.\n\n${main('const a = 1;')}`,
  );
});

test('it keeps one that differs, and short ones', () => {
  const shown = new Map();
  const example = main(`const LONG = '${text}';`);
  const other = main(`const LONG = '${text}y';`, 'const a = 1;');

  withoutRepeats(example, shown);

  assert.equal(withoutRepeats(other, shown), other);
});

test('it keeps one that the page has in more than one version', () => {
  const shown = new Map();
  const example = main(`const args = '${text}';`);

  withoutRepeats(example, shown);
  withoutRepeats(main("const args = 'short';"), shown);

  assert.equal(withoutRepeats(example, shown), example);
});

test('it leaves out a file that the page has already', () => {
  const shown = new Map();
  const example = `${main()}\n\n// app/fixtures/data.ts\nexport const ROWS = [];`;

  assert.equal(withoutRepeats(example, shown), example);
  assert.equal(
    withoutRepeats(example, shown),
    `// As in an example above: app/fixtures/data.ts.\n\n${main()}`,
  );
});

test("it keeps a file's path, and the comment on the line before", () => {
  const shown = new Map();
  const first = `const LONG = '${text}';`;
  const last = `const LAST = '${text}';`;
  const file = (...rest) =>
    [main(), `// app/fixtures/data.ts\n${rest.join('\n\n')}`].join('\n\n');

  withoutRepeats(file(first, last), shown);

  assert.equal(
    withoutRepeats(file(first, 'const a = 1; // One.', last), shown),
    `// As in an example above: LONG, LAST.\n\n${file('const a = 1; // One.')}`,
  );
});
