import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import CurrentLayer from '#src/components/current-layer.gts';
import Layer from '#src/components/layer.gts';
import Portal from '#src/components/portal.gts';
import Theme from '#src/components/theme.gts';

import type { LayerLevel } from '#src/components/layer.gts';

module('Integration | Component | CurrentLayer', (hooks) => {
  setupRenderingTest(hooks);

  test('yields the level a Layer in its place would have', async function (assert) {
    await render(
      <template>
        <CurrentLayer as |layer|><i
            data-test-page
          >{{layer.level}}</i></CurrentLayer>
        <Layer>
          <section>
            <CurrentLayer as |layer|><i
                data-test-second
              >{{layer.level}}</i></CurrentLayer>
          </section>
          <Layer>
            <Layer>
              <CurrentLayer as |layer|><i
                  data-test-deep
                >{{layer.level}}</i></CurrentLayer>
            </Layer>
          </Layer>
          <Theme>
            <CurrentLayer as |layer|><i
                data-test-theme
              >{{layer.level}}</i></CurrentLayer>
          </Theme>
          <Portal>
            <CurrentLayer as |layer|><i
                data-test-portal
              >{{layer.level}}</i></CurrentLayer>
          </Portal>
        </Layer>
      </template>,
    );

    assert.dom('[data-test-page]').hasText('1');
    assert.dom('[data-test-second]').hasText('2');
    assert.dom('[data-test-deep]').hasText('2');
    assert.dom('[data-test-theme]').hasText('1', 'a Theme starts again');
    assert.dom('[data-test-portal]', document.body).hasText('2');
  });

  test("follows the Layer's @level", async function (assert) {
    const level = tracked<LayerLevel>(1);

    await render(
      <template>
        <Layer @level={{level.value}}>
          <CurrentLayer as |layer|><i>{{layer.level}}</i></CurrentLayer>
        </Layer>
      </template>,
    );

    assert.dom('i').hasText('2');

    level.value = 0;
    await settled();

    assert.dom('i').hasText('1');
  });

  test('renders no element or whitespace of its own', async function (assert) {
    await render(
      <template>
        <p><CurrentLayer as |layer|>{{layer.level}}</CurrentLayer></p>
      </template>,
    );

    assert.dom('p > *').doesNotExist();
    assert.strictEqual(find('p')?.textContent, '1');
  });
});
