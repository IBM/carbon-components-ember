import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, select as pick, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import readOnlySelect from '#src/modifiers/read-only-select.ts';

module('Integration | Modifier | readOnlySelect', (hooks) => {
  setupRenderingTest(hooks);

  test('keeps its own select while read-only, and only that one', async function (assert) {
    const readOnly = tracked(true);
    const heard: string[] = [];
    const hear = (event: Event) =>
      void heard.push((event.target as HTMLSelectElement).id);

    await render(
      <template>
        <div {{readOnlySelect readOnly.value}}>
          <select id="own" {{on "change" hear}}>
            <option value="a">A</option>
            <option value="b">B</option>
          </select>
          <div>
            <select id="other" {{on "change" hear}}>
              <option value="a">A</option>
              <option value="b">B</option>
            </select>
          </div>
        </div>
      </template>,
    );

    await pick('#own', 'b');
    assert.dom('#own').hasValue('a');
    await pick('#other', 'b');
    assert.dom('#other').hasValue('b');
    assert.deepEqual(heard, ['other']);

    readOnly.value = false;
    await settled();
    await pick('#own', 'b');
    assert.dom('#own').hasValue('b');
    assert.deepEqual(heard, ['other', 'own']);

    // Read-only again, it keeps the option it has now.
    readOnly.value = true;
    await settled();
    await pick('#own', 'a');
    assert.dom('#own').hasValue('b');
    assert.deepEqual(heard, ['other', 'own']);
  });
});
