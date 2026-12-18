import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, rerender } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { trackedObject } from '@ember/reactive/collections';
import setAttributes from '#src/modifiers/set-attributes.ts';

module('Integration | Modifier | setAttributes', (hooks) => {
  setupRenderingTest(hooks);

  test("sets attributes, then puts back the element's own", async function (assert) {
    const attributes = tracked<Record<string, string> | undefined>({
      id: 'save',
      type: 'submit',
      'data-test-save': '',
      class: 'extra',
      title: 'Other',
    });
    const except = ['title'];

    await render(
      <template>
        <button
          type="button"
          class="own"
          title="Save"
          {{setAttributes attributes.value except}}
        >Save</button>
      </template>,
    );

    assert
      .dom('button')
      .hasAttribute('id', 'save')
      .hasAttribute('type', 'submit')
      .hasAttribute('data-test-save', '')
      .hasAttribute('class', 'own', 'class is for the template to bind')
      .hasAttribute('title', 'Save', "a name in except stays the element's");

    attributes.value = { 'aria-describedby': 'hint' };
    await rerender();
    assert
      .dom('button')
      .doesNotHaveAttribute('id')
      .doesNotHaveAttribute('data-test-save')
      .hasAttribute('type', 'button', 'its own type is back')
      .hasAttribute('aria-describedby', 'hint');

    attributes.value = undefined;
    await rerender();
    assert.dom('button').doesNotHaveAttribute('aria-describedby');
  });

  test('puts back what it found when the object it was given changes', async function (assert) {
    const attributes = trackedObject<Record<string, string>>({
      id: 'save',
      title: 'Saves it',
    });

    await render(
      <template>
        <button type="button" title="Save" {{setAttributes attributes}}>
          Save
        </button>
      </template>,
    );
    assert
      .dom('button')
      .hasAttribute('id', 'save')
      .hasAttribute('title', 'Saves it');

    delete attributes['id'];
    attributes['title'] = 'Saves the file';
    await rerender();
    assert
      .dom('button')
      .doesNotHaveAttribute('id', 'a deleted key goes')
      .hasAttribute('title', 'Saves the file');

    delete attributes['title'];
    await rerender();
    assert.dom('button').hasAttribute('title', 'Save', 'its own title is back');
  });
});
