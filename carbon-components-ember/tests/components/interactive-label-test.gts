import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import CheckLabel from '#src/modifiers/check-label.ts';
import Checkbox from '#src/components/checkbox.gts';
import FeatureFlags from '#src/components/feature-flags.gts';
import TableHeader from '#src/components/table/table-header.gts';

module('Integration | interactive label content', (hooks) => {
  setupRenderingTest(hooks);

  test('warns for nested controls but leaves decorators and static headers alone', async function (assert) {
    const warnings: string[] = [];
    const original = console.warn;

    console.warn = (message: string) => warnings.push(message);

    try {
      await render(
        <template>
          <Checkbox>
            <:default>
              <span><button type="button">Action</button></span>
            </:default>
            <:decorator>
              <button type="button">Info</button>
            </:decorator>
          </Checkbox>
          <Checkbox>
            <button type="button" disabled>Unavailable</button>
          </Checkbox>
          <table>
            <thead>
              <tr>
                <TableHeader>
                  <button type="button">Menu</button>
                </TableHeader>
                <TableHeader @isSortable={{true}}>
                  <span tabindex="0">Action</span>
                </TableHeader>
              </tr>
            </thead>
          </table>
        </template>,
      );
    } finally {
      console.warn = original;
    }

    assert.strictEqual(warnings.length, 2);
    assert.true(warnings.some((message) => message.includes('Checkbox')));
    assert.true(warnings.some((message) => message.includes('TableHeader')));
  });

  test('the v12 service flag rejects interactive label content', function (assert) {
    this.owner
      .lookup('service:carbon.feature-flags')
      .enable('enable-v12-release');

    const check = new CheckLabel(this.owner, {
      positional: ['Checkbox'],
      named: {},
    });
    const label = document.createElement('label');

    label.append(document.createElement('button'));

    assert.throws(
      () => check.modify(label, ['Checkbox']),
      /Checkbox.*interactive/,
    );
  });

  test('a local opt-out overrides the application flag', async function (assert) {
    this.owner
      .lookup('service:carbon.feature-flags')
      .enable('enable-v12-release');

    await render(
      <template>
        <FeatureFlags @enableV12Release={{false}}>
          <Checkbox>
            <button type="button">Action</button>
          </Checkbox>
        </FeatureFlags>
      </template>,
    );

    assert.dom('button').hasText('Action');
  });
});
