import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import FluidForm from '#src/components/fluid-form.gts';
import FluidTextInput from '#src/components/fluid-text-input.gts';

module('Integration | Component | FluidForm', (hooks) => {
  setupRenderingTest(hooks);

  test('renders a form in the fluid style around its content', async function (assert) {
    await render(
      <template>
        <FluidForm class="my-form" aria-label="Profile">
          <FluidTextInput @labelText="Name" />
        </FluidForm>
      </template>,
    );

    assert
      .dom('form')
      .hasClass('cds--form')
      .hasClass('cds--form--fluid')
      .hasClass('my-form')
      .hasAria('label', 'Profile');
    assert.dom('form .cds--text-input--fluid').exists();
  });
});
