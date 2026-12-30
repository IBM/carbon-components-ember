import { click, visit, waitFor } from '@ember/test-helpers';
import { setupApplicationTest } from 'ember-qunit';
import ThemeService from 'carbon-components-ember/services/theme';
import { setupCarbon } from 'carbon-components-ember/test-support';
import { module, test } from 'qunit';

module('carbon-components-ember', function (hooks) {
  setupApplicationTest(hooks);
  setupCarbon(hooks);

  test('an app can use every entry point', async function (assert) {
    await visit('/');

    assert.true(
      this.owner.lookup('service:carbon.theme') instanceof ThemeService,
      'a service',
    );
    assert.dom(document.documentElement).hasClass('cds--g100', 'the theme');
    assert
      .dom('#save')
      .hasStyle({ backgroundColor: 'rgb(15, 98, 254)' }, "Carbon's styles");
    assert.dom('#save svg').exists('an icon');
    assert.dom('#message').hasText('Close');
    assert.dom('[role="tab"]').exists({ count: 2 });
    assert.dom('.c4p--empty-state').exists('Carbon for IBM Products');
    assert.dom('.cds-aichat-shell [role="textbox"]').exists('Carbon AI Chat');

    await waitFor('path.bar', { count: 2 });
    assert.dom('path.bar').exists({ count: 2 }, 'a chart');

    await click('#save');
    assert.dom('.cds--toast-notification').includesText('Saved');

    await click('#open');
    assert.dom('dialog[open]').includesText('A modal');
    assert
      .dom('dialog[open] .cds--modal-close-button')
      .hasText('Fermer', 'a translation');
  });
});
