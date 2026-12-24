import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, render } from '@ember/test-helpers';
import Card from '#src/components/ai-chat/card.gts';

module('Integration | Component | ai-chat/Card', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders the header/body/footer named blocks', async function (assert) {
    await render(
      <template>
        <Card>
          <:header>Header content</:header>
          <:body>Body content</:body>
          <:footer>Footer content</:footer>
        </Card>
      </template>,
    );

    assert
      .dom('.cds-aichat-card')
      .hasText('Header content Body content Footer content');
  });

  test('it applies is-layered/is-flush modifier classes', async function (assert) {
    await render(
      <template>
        <Card @isLayered={{true}} @isFlush={{true}}>
          <:body>Content</:body>
        </Card>
      </template>,
    );

    assert.dom('.cds-aichat-card').hasClass('cds-aichat-card--layered');
    assert.dom('.cds-aichat-card').hasClass('cds-aichat-card--flush');
  });

  test('it applies neither modifier class by default', async function (assert) {
    await render(
      <template>
        <Card>
          <:body>Content</:body>
        </Card>
      </template>,
    );

    assert.dom('.cds-aichat-card').doesNotHaveClass('cds-aichat-card--layered');
    assert.dom('.cds-aichat-card').doesNotHaveClass('cds-aichat-card--flush');
  });

  test('data-rounded gives what fills the card its corners', async function (assert) {
    await render(
      <template>
        <Card @isFlush={{true}}>
          <:media>
            <div class="all" data-rounded><img alt="" /></div>
            <div class="top" data-rounded="top">
              <span class="first"></span>
              <span class="last"></span>
            </div>
            <div class="corner" data-rounded="bottom-right"></div>
            <div class="none"></div>
          </:media>
        </Card>
        <div class="outside" data-rounded></div>
      </template>,
    );

    const corners = (selector: string) => {
      const style = getComputedStyle(find(selector)!);

      return [
        style.borderTopLeftRadius,
        style.borderTopRightRadius,
        style.borderBottomRightRadius,
        style.borderBottomLeftRadius,
      ].join(' ');
    };

    assert.strictEqual(corners('.all'), '7px 7px 7px 7px');
    assert.strictEqual(corners('.all img'), '7px 7px 7px 7px');
    assert.strictEqual(corners('.top'), '7px 7px 0px 0px');
    assert.strictEqual(corners('.first'), '7px 0px 0px 0px');
    assert.strictEqual(corners('.last'), '0px 7px 0px 0px');
    assert.strictEqual(corners('.corner'), '0px 0px 7px 0px');
    assert.strictEqual(corners('.none'), '0px 0px 0px 0px');
    assert.strictEqual(corners('.outside'), '0px 0px 0px 0px');
  });
});
