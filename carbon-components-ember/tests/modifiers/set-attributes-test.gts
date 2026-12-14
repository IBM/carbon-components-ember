import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, rerender } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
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
});
