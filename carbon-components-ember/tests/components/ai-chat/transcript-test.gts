import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Transcript from '#src/components/ai-chat/transcript.gts';

module('Integration | Component | ai-chat/Transcript', (hooks) => {
  setupRenderingTest(hooks);

  test('the toggle shows and hides the transcript', async function (assert) {
    await render(
      <template>
        <Transcript
          @text="I am a **teapot**."
          @label="English Transcript"
          @language="en"
          data-test-transcript
        />
      </template>,
    );

    assert.dom('[data-test-transcript]').hasClass('cds-aichat-transcript');
    assert
      .dom('.cds-aichat-transcript__toggle')
      .hasAria('expanded', 'false')
      .hasAria('label', 'Show English Transcript');
    assert
      .dom('.cds-aichat-transcript__toggle-label')
      .hasText('English Transcript (en)');
    assert.dom('[role="region"]').doesNotExist();

    await click('.cds-aichat-transcript__toggle');

    assert
      .dom('.cds-aichat-transcript__toggle')
      .hasAria('expanded', 'true')
      .hasAria('label', 'Hide English Transcript');
    assert
      .dom('[role="region"]')
      .hasAria('label', 'English Transcript')
      .hasText('I am a teapot.');
    assert.dom('[role="region"] strong').hasText('teapot');
    assert.strictEqual(
      document
        .querySelector('.cds-aichat-transcript__toggle')
        ?.getAttribute('aria-controls'),
      document.querySelector('[role="region"]')?.id,
      'the toggle controls the region',
    );

    await click('.cds-aichat-transcript__toggle');

    assert.dom('[role="region"]').doesNotExist();
  });

  test('its labels default to the English, and the arguments replace it', async function (assert) {
    const showLabel = tracked<string | undefined>(undefined);

    await render(
      <template>
        <Transcript @text="Hi" @showLabel={{showLabel.value}} />
      </template>,
    );

    assert
      .dom('.cds-aichat-transcript__toggle')
      .hasAria('label', 'Show Transcript');
    assert.dom('.cds-aichat-transcript__language').doesNotExist();

    showLabel.value = 'Afficher';
    await settled();

    assert
      .dom('.cds-aichat-transcript__toggle')
      .hasAria('label', 'Afficher Transcript');
  });

  test('without @onToggle, @expanded only sets where it starts', async function (assert) {
    const expanded = tracked(true);

    await render(
      <template>
        <Transcript @text="Hi" @expanded={{expanded.value}} />
      </template>,
    );

    assert.dom('[role="region"]').exists();

    expanded.value = false;
    await settled();

    assert
      .dom('[role="region"]')
      .exists('it keeps its own state when @expanded changes');

    await click('.cds-aichat-transcript__toggle');

    assert.dom('[role="region"]').doesNotExist();
  });

  test('with @onToggle, @expanded is the only source of truth', async function (assert) {
    const expanded = tracked(false);
    const calls: boolean[] = [];
    const onToggle = (next: boolean) => calls.push(next);

    await render(
      <template>
        <Transcript
          @text="Hi"
          @expanded={{expanded.value}}
          @onToggle={{onToggle}}
        />
      </template>,
    );

    await click('.cds-aichat-transcript__toggle');

    assert.deepEqual(calls, [true]);
    assert
      .dom('[role="region"]')
      .doesNotExist('it waits for the caller to expand it');

    expanded.value = true;
    await settled();

    assert.dom('[role="region"]').exists();
    assert
      .dom('.cds-aichat-transcript__toggle')
      .hasAria('label', 'Hide Transcript');

    await click('.cds-aichat-transcript__toggle');

    assert.deepEqual(calls, [true, false]);
  });
});
