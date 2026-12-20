import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import MessageItemShell from '#src/components/ai-chat/message-item-shell.gts';

module('Integration | Component | ai-chat/MessageItemShell', (hooks) => {
  setupRenderingTest(hooks);

  test('each block lands in its own area', async function (assert) {
    await render(
      <template>
        <MessageItemShell>
          <:byline as |Byline|><Byline @label="Assistant" /></:byline>
          <:default><p data-test-content>Hello</p></:default>
          <:attachment><i data-test-attachment></i></:attachment>
          <:footer><i data-test-footer></i></:footer>
        </MessageItemShell>
      </template>,
    );

    assert
      .dom(
        '.cds-aichat-message-item-shell__byline .cds-aichat-message-byline__label',
      )
      .hasText('Assistant');
    assert
      .dom('.cds-aichat-message-item-shell__content [data-test-content]')
      .hasText('Hello');
    assert
      .dom('.cds-aichat-message-item-shell__attachment [data-test-attachment]')
      .exists();
    assert
      .dom('.cds-aichat-message-item-shell__footer [data-test-footer]')
      .exists();
  });

  test('the byline block yields a MessageByline that follows @hideAvatar', async function (assert) {
    await render(
      <template>
        <MessageItemShell @hideAvatar={{true}}>
          <:byline as |Byline|>
            <Byline @label="A"><:avatar><i
                  data-test-avatar
                ></i></:avatar></Byline>
          </:byline>
        </MessageItemShell>
      </template>,
    );

    assert.dom('[data-test-avatar]').doesNotExist();
    assert.dom('.cds-aichat-message-byline__label').hasText('A');
  });

  test('the byline keeps its avatar without @hideAvatar', async function (assert) {
    await render(
      <template>
        <MessageItemShell>
          <:byline as |Byline|>
            <Byline @label="A"><:avatar><i
                  data-test-avatar
                ></i></:avatar></Byline>
          </:byline>
        </MessageItemShell>
      </template>,
    );

    assert.dom('[data-test-avatar]').exists();
  });

  test('@rowType lays a response out at the start of the column', async function (assert) {
    await render(
      <template>
        <MessageItemShell @rowType="response"><:default
          >x</:default></MessageItemShell>
      </template>,
    );

    const root = document.querySelector('.cds-aichat-message-item-shell')!;
    const content = root.querySelector(
      '.cds-aichat-message-item-shell__content',
    )!;

    assert.dom(root).hasClass('cds-aichat-message-item-shell--response');
    assert.true(
      content.getBoundingClientRect().right <
        root.getBoundingClientRect().right - 100,
    );
  });

  test('@rowType lays a request out at the end of the column', async function (assert) {
    await render(
      <template>
        <MessageItemShell @rowType="request"><:default
          >x</:default></MessageItemShell>
      </template>,
    );

    const root = document.querySelector('.cds-aichat-message-item-shell')!;
    const content = root.querySelector(
      '.cds-aichat-message-item-shell__content',
    )!;

    assert.dom(root).hasClass('cds-aichat-message-item-shell--request');
    assert.true(
      content.getBoundingClientRect().left >
        root.getBoundingClientRect().left + 100,
    );
  });

  test('without @rowType the row has neither layout', async function (assert) {
    await render(
      <template>
        <MessageItemShell><:default>x</:default></MessageItemShell>
      </template>,
    );

    assert
      .dom('.cds-aichat-message-item-shell')
      .doesNotHaveClass('cds-aichat-message-item-shell--response')
      .doesNotHaveClass('cds-aichat-message-item-shell--request');
  });

  test('@fullWidth breaks the row out of the inset column', async function (assert) {
    await render(
      <template>
        <MessageItemShell data-test-inset><:default
          >x</:default></MessageItemShell>
        <MessageItemShell @fullWidth={{true}} data-test-full><:default
          >x</:default></MessageItemShell>
      </template>,
    );

    assert.strictEqual(
      getComputedStyle(document.querySelector('[data-test-inset]')!).maxWidth,
      '672px',
    );
    assert.strictEqual(
      getComputedStyle(document.querySelector('[data-test-full]')!).maxWidth,
      'none',
    );
  });

  test('@hideAvatar on a response moves its content to the start', async function (assert) {
    await render(
      <template>
        <MessageItemShell @rowType="response" data-test-shown><:default
          >x</:default></MessageItemShell>
        <MessageItemShell
          @rowType="response"
          @hideAvatar={{true}}
          data-test-hidden
        ><:default>x</:default></MessageItemShell>
      </template>,
    );

    const padding = (selector: string) =>
      getComputedStyle(
        document.querySelector(
          `${selector} .cds-aichat-message-item-shell__body`,
        )!,
      ).paddingInlineStart;

    assert.strictEqual(padding('[data-test-shown]'), '48px');
    assert.strictEqual(padding('[data-test-hidden]'), '16px');
  });

  test('...attributes land on the root', async function (assert) {
    await render(
      <template>
        <MessageItemShell data-test-shell class="extra"><:default
          >x</:default></MessageItemShell>
      </template>,
    );

    assert
      .dom('.cds-aichat-message-item-shell')
      .hasAttribute('data-test-shell')
      .hasClass('extra');
  });
});
