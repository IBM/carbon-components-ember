import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import InlineError from '#src/components/ai-chat/inline-error.gts';
import Markdown from '#src/components/ai-chat/markdown.gts';

module('Integration | Component | ai-chat/InlineError', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders an error icon followed by the default block', async function (assert) {
    await render(
      <template>
        <InlineError>Something broke</InlineError>
      </template>,
    );

    assert.dom('.cds-aichat-inline-error__icon svg').exists();
    assert.dom('.cds-aichat-inline-error__text').hasText('Something broke');
  });

  test('the default block can hold a Markdown', async function (assert) {
    await render(
      <template>
        <InlineError><Markdown @markdown="Try **again**" /></InlineError>
      </template>,
    );

    assert.dom('.cds-aichat-inline-error__text strong').hasText('again');
  });

  test('@iconLabel names the icon', async function (assert) {
    await render(
      <template>
        <InlineError @iconLabel="Error">Oops</InlineError>
      </template>,
    );

    assert
      .dom('.cds-aichat-inline-error__icon svg')
      .hasAttribute('role', 'img')
      .hasAttribute('aria-label', 'Error')
      .doesNotHaveAttribute('aria-hidden');
  });

  test('without @iconLabel the icon is hidden from assistive technology', async function (assert) {
    await render(
      <template>
        <InlineError>Oops</InlineError>
      </template>,
    );

    assert
      .dom('.cds-aichat-inline-error__icon svg')
      .hasAttribute('aria-hidden', 'true')
      .doesNotHaveAttribute('aria-label')
      .doesNotHaveAttribute('role');
  });

  test('the text is the error color', async function (assert) {
    await render(
      <template>
        <InlineError>Oops</InlineError>
      </template>,
    );

    const text = document.querySelector('.cds-aichat-inline-error__text')!;

    assert.notStrictEqual(
      getComputedStyle(text).color,
      getComputedStyle(document.body).color,
    );
  });

  test('...attributes land on the root', async function (assert) {
    await render(
      <template>
        <InlineError data-test-error class="extra">x</InlineError>
      </template>,
    );

    assert
      .dom('.cds-aichat-inline-error')
      .hasAttribute('data-test-error')
      .hasClass('extra');
  });
});
