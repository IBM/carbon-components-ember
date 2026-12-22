import { module, test } from 'qunit';
import { settled } from '@ember/test-helpers';
import { Throttle } from '#src/utils/throttle.ts';

const MS = 20;

module('Unit | Utility | Throttle', function () {
  test('the first call runs at once, then the latest of the rest when the time is up', async function (assert) {
    const calls: number[] = [];
    const throttle = new Throttle((value: number) => calls.push(value), MS);

    throttle.run(1);
    assert.deepEqual(calls, [1], 'the first call runs at once');

    throttle.run(2);
    throttle.run(3);
    assert.deepEqual(calls, [1], 'the rest wait');

    await settled();
    assert.deepEqual(calls, [1, 3], 'the latest runs once');
  });

  test('with leading: false, the first call waits too', async function (assert) {
    const calls: number[] = [];
    const throttle = new Throttle((value: number) => calls.push(value), MS, {
      leading: false,
    });

    throttle.run(1);
    throttle.run(2);
    assert.deepEqual(calls, []);

    await settled();
    assert.deepEqual(calls, [2]);
  });

  test('a call from inside the function waits for the next turn', async function (assert) {
    const calls: number[] = [];
    const throttle: Throttle<[number]> = new Throttle((value: number) => {
      calls.push(value);

      if (value < 3) {
        throttle.run(value + 1);
      }
    }, MS);

    throttle.run(1);
    assert.deepEqual(calls, [1]);

    await settled();
    assert.deepEqual(calls, [1, 2, 3]);
  });

  test('cancel() drops the call that is waiting', async function (assert) {
    const calls: number[] = [];
    const throttle = new Throttle((value: number) => calls.push(value), MS);

    throttle.run(1);
    throttle.run(2);
    throttle.cancel();

    await settled();
    assert.deepEqual(calls, [1]);
  });

  test('after cancel(), the next call runs at once, as with lodash', async function (assert) {
    const calls: number[] = [];
    const throttle = new Throttle((value: number) => calls.push(value), MS);

    throttle.run(1);
    throttle.run(2);
    throttle.cancel();
    throttle.run(3);
    assert.deepEqual(calls, [1, 3]);

    await settled();
    assert.deepEqual(calls, [1, 3]);
  });

  test('with leading: false, a call right after cancel() still runs', async function (assert) {
    const calls: number[] = [];
    const throttle = new Throttle((value: number) => calls.push(value), MS, {
      leading: false,
    });

    throttle.run(1);
    throttle.cancel();
    throttle.run(2);

    await settled();
    assert.deepEqual(calls, [2]);
  });
});
