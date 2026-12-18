import { module, test } from 'qunit';
import { fieldState } from '#src/components/-private/field.gts';

module('Unit | Utility | fieldState', function () {
  test('gives the texts ids from the control id', function (assert) {
    const field = fieldState('name', {});

    assert.strictEqual(field.invalidId, 'name-error-msg');
    assert.strictEqual(field.warnId, 'name-warn-msg');
    assert.strictEqual(field.helperId, 'name-helper-text');
  });

  test('works out the state as Carbon React does', function (assert) {
    const state = (args: Parameters<typeof fieldState>[1]) => {
      const { disabled, readOnly, invalid, warn } = fieldState('name', args);

      return { disabled, readOnly, invalid, warn };
    };

    assert.deepEqual(
      state({ invalid: true, warn: true }),
      { disabled: false, readOnly: false, invalid: true, warn: false },
      'invalid beats warn',
    );
    assert.deepEqual(
      state({ disabled: true, invalid: true, warn: true }),
      { disabled: true, readOnly: false, invalid: false, warn: false },
      'disabled clears both',
    );
    assert.deepEqual(
      state({ readOnly: true, invalid: true, warn: true }),
      { disabled: false, readOnly: true, invalid: false, warn: false },
      'read-only clears both too',
    );
    assert.deepEqual(
      state({ readOnly: true, disabled: true }),
      { disabled: true, readOnly: false, invalid: false, warn: false },
      'disabled beats read-only',
    );
  });
});
