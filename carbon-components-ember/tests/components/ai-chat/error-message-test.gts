import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, find, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import ErrorMessage from '#src/components/ai-chat/error-message.gts';
import { findButton } from '../../helpers';

const TEXT = '.cds-aichat-error-message__text';

module('Integration | Component | ai-chat/ErrorMessage', (hooks) => {
  setupRenderingTest(hooks);

  test('it shows the title and the description after the icon', async function (assert) {
    await render(
      <template>
        <ErrorMessage
          role="alert"
          @title="Not sent."
          @description="Check your connection."
        />
      </template>,
    );

    assert.dom('.cds-aichat-error-message').hasAttribute('role', 'alert');
    assert.strictEqual(
      find(TEXT)?.innerHTML,
      'Not sent.<br>Check your connection.',
    );
    assert.dom('.cds-aichat-error-message__icon + ' + TEXT).exists();
    assert.dom('button').doesNotExist();
  });

  test('@fullscreen puts the icon after the text', async function (assert) {
    await render(
      <template>
        <ErrorMessage @title="Not sent." @fullscreen={{true}} />
      </template>,
    );

    assert.dom('.cds-aichat-error-message__icon').exists({ count: 1 });
    assert.dom(TEXT + ' + .cds-aichat-error-message__icon').exists();
  });

  test('@collapsible hides the description until the button shows it', async function (assert) {
    const collapsible = tracked(true);

    await render(
      <template>
        <ErrorMessage
          @title="Not sent."
          @description="Check your connection."
          @collapsible={{collapsible.value}}
        />
      </template>,
    );

    assert.dom(TEXT).hasText('Not sent.');

    await click(findButton('Expand error message'));
    assert.dom(TEXT).hasText('Not sent.Check your connection.');

    await click(findButton('Collapse error message'));
    assert.dom(TEXT).hasText('Not sent.');

    collapsible.value = false;
    await settled();
    assert.dom(TEXT).hasText('Not sent.Check your connection.');
    assert.dom('button').doesNotExist();

    collapsible.value = true;
    await settled();
    assert.dom(TEXT).hasText('Not sent.', 'it starts collapsed again');
  });

  test('@collapsible without a description has no button', async function (assert) {
    await render(
      <template>
        <ErrorMessage @title="Not sent." @collapsible={{true}} />
      </template>,
    );

    assert.dom('button').doesNotExist();
  });
});
