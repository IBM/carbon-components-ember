import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import CurrentTheme from '#src/components/current-theme.gts';
import Theme from '#src/components/theme.gts';

import type { CarbonTheme } from '#src/utils/theme.ts';

module('Integration | Component | CurrentTheme', (hooks) => {
  setupRenderingTest(hooks);

  test("yields the app's theme outside a Theme", async function (assert) {
    const globalTheme = this.owner.lookup('service:carbon.theme');

    globalTheme.theme = 'g90';

    await render(
      <template>
        <p><CurrentTheme as |current|>{{current.theme}}
            {{if current.isDark "dark" "light"}}</CurrentTheme></p>
      </template>,
    );

    assert.dom('p').hasText('g90 dark');
    assert.dom('p > *').doesNotExist('it renders no element');

    globalTheme.theme = 'g10';
    await settled();

    assert.dom('p').hasText('g10 light');
  });

  test('yields the theme of the nearest Theme that sets one', async function (assert) {
    const theme = tracked<CarbonTheme>('g100');

    await render(
      <template>
        <Theme @theme={{theme.value}}>
          <Theme>
            <section>
              <CurrentTheme as |current|><p>{{current.theme}}
                  {{if current.isDark "dark" "light"}}</p></CurrentTheme>
            </section>
          </Theme>
        </Theme>
      </template>,
    );

    assert.dom('p').hasText('g100 dark');

    theme.value = 'white';
    await settled();

    assert.dom('p').hasText('white light');
  });
});
