import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render } from '@ember/test-helpers';
import FluidPasswordInput from '#src/components/fluid-password-input.gts';

module('Integration | Component | FluidPasswordInput', (hooks) => {
  setupRenderingTest(hooks);

  test('renders a password input in the fluid style, as Carbon React does', async function (assert) {
    await render(
      <template>
        <FluidPasswordInput
          @id="secret"
          @labelText="Password"
          @className="my-password"
        />
      </template>,
    );

    assert
      .dom('input#secret')
      .hasClass('cds--text-input--fluid')
      .hasClass('my-password')
      .hasAttribute('type', 'password');
    assert.dom('label[for="secret"]').hasText('Password');
  });

  test('shows and hides the password', async function (assert) {
    await render(
      <template>
        <FluidPasswordInput @labelText="Password" @showPasswordLabel="Show" />
      </template>,
    );

    await click('button');
    assert.dom('input').hasAttribute('type', 'text');
  });
});
