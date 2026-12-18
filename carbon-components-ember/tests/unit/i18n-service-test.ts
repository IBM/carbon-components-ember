import { module, test } from 'qunit';
import { setupTest } from 'ember-qunit';

module('Unit | Service | i18n', function (hooks) {
  setupTest(hooks);

  test('keeps the English until the app translates', function (assert) {
    const i18n = this.owner.lookup('service:carbon.i18n');

    assert.strictEqual(i18n.locale, undefined);
    assert.strictEqual(i18n.translate('carbon.a', undefined, 'A'), 'A');

    i18n.configure({
      locale: () => 'de-DE',
      translate: (id, values, defaultMessage) =>
        id === 'carbon.a'
          ? `${defaultMessage} (${JSON.stringify(values)})`
          : undefined,
    });
    assert.strictEqual(i18n.locale, 'de-DE');
    assert.strictEqual(
      i18n.translate('carbon.a', { count: 2 }, 'A'),
      'A ({"count":2})',
    );
    assert.strictEqual(
      i18n.translate('carbon.b', undefined, 'B'),
      'B',
      'undefined keeps the English',
    );

    i18n.configure({});
    assert.strictEqual(i18n.locale, undefined, 'configure replaces');
    assert.strictEqual(i18n.translate('carbon.a', undefined, 'A'), 'A');
  });
});
