import { module, test } from 'qunit';
import { serviceModules, serviceNames } from '#src/services.ts';
import LayersService from '#src/services/layers.ts';
import pkg from '../../package.json';

module('Unit | services', function () {
  test('serviceModules keys each service as App#modules takes it', function (assert) {
    assert.strictEqual(
      serviceModules['./services/carbon/layers'],
      LayersService,
    );
  });

  test('serviceModules has every service the app tree gets', function (assert) {
    assert.deepEqual(
      Object.keys(serviceModules).sort(),
      Object.keys(pkg['ember-addon']['app-js'])
        .filter((path) => path.startsWith('./services/'))
        .map((path) => path.replace(/\.js$/, ''))
        .sort(),
    );
  });

  test('serviceNames name the services as the components look them up', function (assert) {
    assert.true(serviceNames.includes('carbon.layers'));
    assert.strictEqual(serviceNames.length, Object.keys(serviceModules).length);
  });
});
