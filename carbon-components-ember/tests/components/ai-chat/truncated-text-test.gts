import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  find,
  findAll,
  focus,
  rerender,
  settled,
  triggerKeyEvent,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import TruncatedText from '#src/components/ai-chat/truncated-text.gts';
import Layer from '#src/components/layer.gts';
import { hidesLines } from '#src/utils/truncation.ts';
import { waitForAnimationFrame } from '../../helpers';
import style from 'ember-style-modifier';

module('Integration | Component | ai-chat/TruncatedText', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders @value as plain text when short', async function (assert) {
    await render(
      <template>
        <div {{style width="200px"}}>
          <TruncatedText @value="Short text" @lines={{2}} />
        </div>
      </template>,
    );
    await waitForAnimationFrame();

    assert.dom('.cds-aichat-truncated-text__content').hasText('Short text');
    assert.dom('.cds--tooltip-trigger__wrapper').doesNotExist();
  });

  test('it shows a tooltip with the full @value once the content overflows', async function (assert) {
    const longValue = Array.from({ length: 40 }, () => 'word').join(' ');

    await render(
      <template>
        <div {{style width="100px"}}>
          <TruncatedText @value={{longValue}} @lines={{1}} />
        </div>
      </template>,
    );
    await waitForAnimationFrame();
    await waitForAnimationFrame();

    assert.dom('.cds--tooltip-trigger__wrapper').exists();
    assert.dom('.cds--tooltip-content').hasText(longValue);
  });

  test('it keeps watching the content after the tooltip replaces it', async function (assert) {
    const longValue = Array.from({ length: 40 }, () => 'word').join(' ');
    const width = tracked('100px');

    await render(
      <template>
        <div {{style width=width.value}}>
          <TruncatedText @value={{longValue}} @lines={{1}} />
        </div>
      </template>,
    );
    await waitUntil(() =>
      document.querySelector('.cds--tooltip-trigger__wrapper'),
    );

    width.value = '4000px';
    await waitUntil(
      () => !document.querySelector('.cds--tooltip-trigger__wrapper'),
      { timeout: 2000 },
    );

    assert.dom('.cds--tooltip-trigger__wrapper').doesNotExist();
  });

  test('it toggles expanded state on click when @type is expand', async function (assert) {
    const longValue = Array.from({ length: 40 }, () => 'word').join(' ');

    await render(
      <template>
        <div {{style width="100px"}}>
          <TruncatedText
            @value={{longValue}}
            @lines={{1}}
            @type="expand"
            @expandLabel="Show more"
            @collapseLabel="Show less"
          />
        </div>
      </template>,
    );
    await waitForAnimationFrame();
    await waitForAnimationFrame();

    assert.dom('.cds-aichat-truncated-text__toggle').hasText('Show more');
    assert
      .dom('.cds-aichat-truncated-text__toggle')
      .hasAttribute('aria-expanded', 'false');

    await click('.cds-aichat-truncated-text__toggle');
    assert.dom('.cds-aichat-truncated-text__toggle').hasText('Show less');
    assert
      .dom('.cds-aichat-truncated-text__toggle')
      .hasAttribute('aria-expanded', 'true');
    assert
      .dom('.cds-aichat-truncated-text__content')
      .hasClass('cds-aichat-truncated-text__content--expanded');

    await triggerKeyEvent(
      '.cds-aichat-truncated-text__toggle',
      'keydown',
      'Enter',
    );
    assert.dom('.cds-aichat-truncated-text__toggle').hasText('Show more');
  });

  test('its toggle has the background of the layer it is in', async function (assert) {
    const longValue = Array.from({ length: 40 }, () => 'word').join(' ');

    await render(
      <template>
        <div {{style width="100px"}}>
          <TruncatedText
            @value={{longValue}}
            @lines={{1}}
            @type="expand"
            @expandLabel="Show more"
            data-test-outside
          />
          <Layer>
            <TruncatedText
              @value={{longValue}}
              @lines={{1}}
              @type="expand"
              @expandLabel="Show more"
              data-test-inside
            />
          </Layer>
        </div>
      </template>,
    );
    await waitUntil(
      () => findAll('.cds-aichat-truncated-text__toggle').length === 2,
    );

    const layered = 'cds-aichat-truncated-text__toggle--layered';

    assert.dom('[data-test-outside] [role="button"]').doesNotHaveClass(layered);
    assert.dom('[data-test-inside] [role="button"]').hasClass(layered);
  });

  test('its toggle keeps focus as the text collapses', async function (assert) {
    const longValue = Array.from({ length: 40 }, () => 'word').join(' ');

    await render(
      <template>
        <div {{style width="100px"}}>
          <TruncatedText
            @value={{longValue}}
            @lines={{1}}
            @type="expand"
            @expandLabel="Show more"
            @collapseLabel="Show less"
          />
        </div>
      </template>,
    );
    await waitUntil(() => find('[role="button"]'));
    await focus('[role="button"]');

    for (const label of ['Show less', 'Show more']) {
      await triggerKeyEvent('[role="button"]', 'keydown', 'Enter');
      // The text is measured again in the frames after it resizes.
      await waitForAnimationFrame();
      await waitForAnimationFrame();
      await settled();
      assert.dom('[role="button"]').hasText(label).isFocused();
    }
  });

  test('its height animates once it has been toggled', async function (assert) {
    const longValue = Array.from({ length: 40 }, () => 'word').join(' ');
    const content = '.cds-aichat-truncated-text__content';

    await render(
      <template>
        <div {{style width="100px"}}>
          <TruncatedText
            @value={{longValue}}
            @lines={{1}}
            @type="expand"
            @expandLabel="Show more"
            @collapseLabel="Show less"
          />
        </div>
      </template>,
    );
    await waitUntil(() => find('[role="button"]'));
    assert.dom(content).doesNotHaveClass(`${content.slice(1)}--animated`);

    await click('[role="button"]');
    assert.dom(content).hasClass(`${content.slice(1)}--animated`);

    void click('[role="button"]');
    await waitUntil(() => find(`${content}--closing`));
    assert.dom(content).hasStyle({ webkitLineClamp: 'none' });

    await settled();
    assert.dom(content).hasStyle({ webkitLineClamp: '1' });
  });

  test('it renders default block content instead of @value when passed', async function (assert) {
    await render(
      <template>
        <div {{style width="200px"}}>
          <TruncatedText @value="Tooltip text" @lines={{2}}>
            <strong>Rich content</strong>
          </TruncatedText>
        </div>
      </template>,
    );
    await waitForAnimationFrame();

    assert
      .dom('.cds-aichat-truncated-text__content strong')
      .hasText('Rich content');
  });

  test('it notices clamped block content growing past the last line, and shrinking back', async function (assert) {
    const text = tracked('one two');

    await render(
      <template>
        <div {{style width="40px"}}>
          <TruncatedText @type="expand" @lines={{2}} @expandLabel="Show more">
            {{text.value}}
          </TruncatedText>
        </div>
      </template>,
    );
    await waitForAnimationFrame();
    assert
      .dom('.cds-aichat-truncated-text__toggle')
      .doesNotExist('two lines fit');

    text.value = 'one two three four';
    await rerender();
    await waitForAnimationFrame();
    assert.dom('.cds-aichat-truncated-text__toggle').hasText('Show more');

    text.value = 'one two';
    await rerender();
    await waitForAnimationFrame();
    assert
      .dom('.cds-aichat-truncated-text__toggle')
      .doesNotExist('two lines fit again');
  });

  test('@lines={{0}} removes the clamp in expand mode, for @value and for block content', async function (assert) {
    const lines = tracked(2);
    const value = Array.from({ length: 60 }, () => 'word').join(' ');

    await render(
      <template>
        <div {{style width="200px"}}>
          <TruncatedText
            @value={{value}}
            @lines={{lines.value}}
            @type="expand"
            @expandLabel="Show more"
          />
          <TruncatedText
            @lines={{lines.value}}
            @type="expand"
            @expandLabel="Show more"
          >{{value}}</TruncatedText>
        </div>
      </template>,
    );
    await waitUntil(() => findAll('[role="button"]').length === 2);

    lines.value = 0;
    await settled();
    await waitForAnimationFrame();

    for (const content of findAll('.cds-aichat-truncated-text__content')) {
      assert.false(
        hidesLines(content as HTMLElement),
        `all of the text shows: ${content.clientHeight} of ${content.scrollHeight}px`,
      );
    }

    assert.dom('[role="button"]').doesNotExist();
  });
});
