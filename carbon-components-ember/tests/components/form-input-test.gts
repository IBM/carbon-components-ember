import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import FormInput from '#src/components/form-input.gts';

module('Integration | Component | FormInput', (hooks) => {
  setupRenderingTest(hooks);

  test('its root has only Carbon classes, and a caller adds their own', async function (assert) {
    const noop = () => {};

    await render(
      <template>
        <FormInput @label="Name" @onChange={{noop}} class="mine" />
      </template>,
    );

    assert.strictEqual(
      document.querySelector('.cds--form-item')?.className,
      'cds--form-item cds--text-input-wrapper mine',
    );
  });
});
