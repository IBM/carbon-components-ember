import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import ChatButtonSkeleton from '#src/components/chat-button-skeleton.gts';

module('Integration | Component | ChatButtonSkeleton', (hooks) => {
  setupRenderingTest(hooks);

  test('renders a chat button placeholder, with the caller’s attributes', async function (assert) {
    await render(
      <template>
        <ChatButtonSkeleton class="custom" data-test-skeleton />
      </template>,
    );

    assert
      .dom('div[data-test-skeleton]')
      .hasClass('cds--skeleton')
      .hasClass('cds--btn')
      .hasClass('cds--chat-btn')
      .hasClass('custom')
      .doesNotHaveClass('cds--layout--size-lg');
  });

  test('takes @size', async function (assert) {
    await render(<template><ChatButtonSkeleton @size="md" /></template>);

    assert.dom('.cds--chat-btn').hasClass('cds--layout--size-md');
  });
});
