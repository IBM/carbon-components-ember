import { module, test } from 'qunit';
import { destroy } from '@ember/destroyable';
import { TearsheetStack } from '#src/components/tearsheet/-tearsheet-stack.ts';
import { waitForAnimationFrame } from '../helpers';

module('Unit | Utility | TearsheetStack', function () {
  test('follows the width of the tearsheet on top, also once the top one closes', async function (assert) {
    const destroyable = {};
    const stack = new TearsheetStack(destroyable, () => 'lg');

    const sheet = (width: number) => {
      const element = document.createElement('div');

      element.style.width = `${width}px`;
      document.body.append(element);

      return element;
    };

    const sheets = [sheet(600), sheet(500), sheet(400)] as const;

    stack.notify('first', true, sheets[0]);
    stack.notify('second', true, sheets[1]);
    stack.notify('third', true, sheets[2]);
    await waitForAnimationFrame();
    assert.strictEqual(stack.width, 400);

    stack.notify('third', false, null);
    await waitForAnimationFrame();
    assert.strictEqual(stack.width, 500, 'the new one on top');

    sheets[1].style.width = '450px';
    await waitForAnimationFrame();
    assert.strictEqual(stack.width, 450, 'as it changes');

    destroy(destroyable);
    sheets.forEach((element) => element.remove());
  });
});
