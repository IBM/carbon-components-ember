import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import modifierByValue from '#src/modifiers/modifier-by-value.ts';

module('Integration | Modifier | modifierByValue', (hooks) => {
  setupRenderingTest(hooks);

  test('it runs again, teardown first, only when a value changes', async function (assert) {
    class State {
      @tracked name = 'a';
      @tracked open = true;
    }

    const state = new State();
    const record = modifierByValue(
      (_element: HTMLElement, name: string, open: boolean) => {
        assert.step(`${name} ${open}`);

        return () => assert.step(`teardown ${name} ${open}`);
      },
    );

    await render(
      <template>
        <p {{record state.name state.open}}></p>
      </template>,
    );
    assert.verifySteps(['a true']);

    // eslint-disable-next-line no-self-assign -- marks it as changed
    state.name = state.name;
    await settled();
    assert.verifySteps([]);

    state.open = false;
    await settled();
    assert.verifySteps(['teardown a true', 'a false']);

    await clearRender();
    assert.verifySteps(['teardown a false']);
  });
});
