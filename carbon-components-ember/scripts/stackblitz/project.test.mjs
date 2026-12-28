import assert from 'node:assert/strict';
import path from 'node:path';
import { test } from 'node:test';

import { createExamples } from './project.mjs';

const root = path.resolve(import.meta.dirname, '../..');

test("it writes a page's stories as modules, with the files they need", async () => {
  const file = path.join(root, 'src/components/form.stories.gts');
  const { examples, files } = await createExamples()(file);

  assert.deepEqual(
    [...examples.keys()],
    [
      'components-form--default',
      'components-form--with-ai-label',
      'components-form--skeleton',
      'components-form--show-in-modal',
    ],
  );
  assert.match(
    examples.get('components-form--skeleton'),
    /^import .+ from 'carbon-components-ember\/components';/ms,
  );
  assert.match(
    examples.get('components-form--with-ai-label'),
    /^\/\/ app\/fixtures\/ai-label\.gts\nimport /m,
  );
  assert.ok(files.includes(file));
  assert.ok(
    files.includes(path.join(root, '.storybook/fixtures/ai-label.gts')),
  );
});

test('it leaves out the stories that the docs page hides', async () => {
  const file = path.join(root, 'src/components/button-set.stories.gts');
  const { examples } = await createExamples()(file);

  assert.deepEqual(
    [...examples.keys()],
    [
      'components-button-set-of-buttons--default',
      'components-button-set-of-buttons--fluid',
    ],
  );
});
