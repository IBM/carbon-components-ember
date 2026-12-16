import { module, test } from 'qunit';
import { serviceModules, serviceNames } from '#src/services.ts';
import LayersService from '#src/services/layers.ts';

module('Unit | services', function () {
  test('serviceModules keys each service as App#modules takes it', function (assert) {
    assert.strictEqual(
      serviceModules['./services/carbon/layers']?.default,
      LayersService,
    );
  });

  test('serviceNames name the services as the components look them up', function (assert) {
    assert.true(serviceNames.includes('carbon.layers'));
    assert.strictEqual(serviceNames.length, Object.keys(serviceModules).length);
  });
});
