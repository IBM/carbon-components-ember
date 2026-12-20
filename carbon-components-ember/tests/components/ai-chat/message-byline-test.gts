import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import MessageByline from '#src/components/ai-chat/message-byline.gts';

module('Integration | Component | ai-chat/MessageByline', (hooks) => {
  setupRenderingTest(hooks);

  test('@label and @timestamp share the label, separated by a space', async function (assert) {
    await render(
      <template>
        <MessageByline @label="Assistant" @timestamp="10:42 AM" />
      </template>,
    );

    assert
      .dom('.cds-aichat-message-byline__label')
      .hasText('Assistant 10:42 AM');
  });

  test('@label alone and @timestamp alone leave no stray space', async function (assert) {
    await render(<template><MessageByline @label="Assistant" /></template>);
    assert.dom('.cds-aichat-message-byline__label').hasText('Assistant');
    assert.strictEqual(
      document.querySelector('.cds-aichat-message-byline__label')!.textContent,
      'Assistant',
    );

    await render(<template><MessageByline @timestamp="10:42 AM" /></template>);
    assert.strictEqual(
      document.querySelector('.cds-aichat-message-byline__label')!.textContent,
      '10:42 AM',
    );
  });

  test('the avatar block renders in a box', async function (assert) {
    await render(
      <template>
        <MessageByline @label="A"><:avatar><i
              data-test-avatar
            ></i></:avatar></MessageByline>
      </template>,
    );

    assert
      .dom('.cds-aichat-message-byline__avatar [data-test-avatar]')
      .exists();
  });

  test('without an avatar block there is no box', async function (assert) {
    await render(<template><MessageByline @label="A" /></template>);

    assert.dom('.cds-aichat-message-byline__avatar').doesNotExist();
  });

  test('@hideAvatar renders no box, and keeps the label', async function (assert) {
    await render(
      <template>
        <MessageByline @label="A" @hideAvatar={{true}}>
          <:avatar><i data-test-avatar></i></:avatar>
        </MessageByline>
      </template>,
    );

    assert.dom('.cds-aichat-message-byline__avatar').doesNotExist();
    assert.dom('[data-test-avatar]').doesNotExist();
    assert.dom('.cds-aichat-message-byline__label').hasText('A');
  });

  test('the reasoning block follows a separator', async function (assert) {
    await render(
      <template>
        <MessageByline @label="A">
          <:reasoning><button type="button">Show</button></:reasoning>
        </MessageByline>
      </template>,
    );

    assert.dom('.cds-aichat-message-byline__reasoning').isVisible();
    assert
      .dom('.cds-aichat-message-byline__reasoning-separator')
      .hasText('|')
      .hasAttribute('aria-hidden', 'true');
    assert.dom('.cds-aichat-message-byline__reasoning button').isVisible();
  });

  test('a reasoning block that renders no element hides its group', async function (assert) {
    const show = false;

    await render(
      <template>
        <MessageByline @label="Assistant">
          <:reasoning>{{#if show}}<button
                type="button"
              >Show</button>{{/if}}</:reasoning>
        </MessageByline>
      </template>,
    );

    assert.dom('.cds-aichat-message-byline__reasoning').isNotVisible();
    assert
      .dom('.cds-aichat-message-byline__reasoning-separator')
      .isNotVisible();
  });

  test('without a reasoning block nothing shows for it', async function (assert) {
    await render(<template><MessageByline @label="A" /></template>);

    assert.dom('.cds-aichat-message-byline__reasoning').isNotVisible();
  });

  test('...attributes land on the root', async function (assert) {
    await render(
      <template><MessageByline data-test-byline class="extra" /></template>,
    );

    assert
      .dom('.cds-aichat-message-byline')
      .hasAttribute('data-test-byline')
      .hasClass('extra');
  });
});
