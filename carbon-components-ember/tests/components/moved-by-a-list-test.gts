import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, focus, render, settled } from '@ember/test-helpers';
import { trackedArray, trackedObject } from '@ember/reactive/collections';
import Dialog from '#src/components/dialog.gts';
import Modal from '#src/components/modal.gts';
import Popover from '#src/components/popover.gts';

const isFirst = (row: string) => row === 'a';

// A keyed `{{#each}}` moves a row by taking it off the page and putting it
// back, and the browser takes what's in the top layer out of it for good.
module('Integration | Component | Moved by a list', function (hooks) {
  setupRenderingTest(hooks);

  // Which rows Glimmer moves is up to it, so each is tried in both places.
  for (const [open, order] of [
    ['a', 'bca'],
    ['c', 'cab'],
    ['b', 'cba'],
  ] as const) {
    test(`an open Modal in row ${open} stays modal as the rows go to ${order}`, async function (assert) {
      const rows = trackedArray(['a', 'b', 'c']);
      const closes: Event[] = [];
      const requestClose = (event: Event) => void closes.push(event);
      const isOpen = (row: string) => row === open;

      await render(
        <template>
          {{#each rows key="@identity" as |row|}}
            <Modal
              @open={{isOpen row}}
              @modalHeading={{row}}
              @onRequestClose={{requestClose}}
              data-test-modal={{row}}
            >
              <input aria-label="Name" value="A long name" />
            </Modal>
          {{/each}}
        </template>,
      );

      const dialog = find(`[data-test-modal="${open}"]`) as HTMLDialogElement;
      const field = dialog.querySelector('input')!;

      await focus(field);
      field.setSelectionRange(2, 6);
      rows.splice(0, 3, ...order);
      await settled();

      assert.dom(dialog).matchesSelector(':modal');
      assert.dom(field).isFocused();
      assert.deepEqual([field.selectionStart, field.selectionEnd], [2, 6]);
      assert.deepEqual(closes, [], 'it does not ask to close');
    });
  }

  test('closing a Modal a list moved returns focus to what opened it', async function (assert) {
    const rows = trackedArray(['a', 'b', 'c']);
    const state = trackedObject({ open: false });

    await render(
      <template>
        <button type="button" data-test-opener>Open</button>
        {{#each rows key="@identity" as |row|}}
          {{#if (isFirst row)}}
            <Modal @open={{state.open}} data-test-modal />
          {{else}}
            <p>{{row}}</p>
          {{/if}}
        {{/each}}
      </template>,
    );
    await focus('[data-test-opener]');
    state.open = true;
    await settled();
    rows.splice(0, 3, 'c', 'b', 'a');
    await settled();

    assert.dom('[data-test-modal]').matchesSelector(':modal');

    state.open = false;
    await settled();

    assert.dom('[data-test-opener]').isFocused();
  });

  test('a Modal under another becomes modal again once that one closes', async function (assert) {
    const rows = trackedArray(['a', 'b', 'c']);
    const state = trackedObject({ above: false });

    await render(
      <template>
        {{#each rows key="@identity" as |row|}}
          {{#if (isFirst row)}}
            <Modal @open={{true}} data-test-under>
              <input aria-label="Name" data-test-name />
            </Modal>
          {{else}}
            <p>{{row}}</p>
          {{/if}}
        {{/each}}
        <Modal @open={{state.above}} data-test-above />
      </template>,
    );
    await focus('[data-test-name]');
    state.above = true;
    await settled();
    rows.splice(0, 3, 'c', 'b', 'a');
    await settled();

    assert.dom('[data-test-above]').matchesSelector(':modal');
    assert.true(
      find('[data-test-above]')!.contains(document.activeElement),
      'the one above keeps the focus',
    );

    state.above = false;
    await settled();

    assert.dom('[data-test-under]').matchesSelector(':modal');
    assert.dom('[data-test-name]').isFocused();
  });

  test('an open modal Dialog stays modal, and does not report a close', async function (assert) {
    const rows = trackedArray(['a', 'b', 'c']);
    const state = trackedObject({ open: false });
    const closes: Event[] = [];
    const noteClose = (event: Event) => void closes.push(event);

    await render(
      <template>
        <button type="button" data-test-opener>Open</button>
        {{#each rows key="@identity" as |row|}}
          {{#if (isFirst row)}}
            <Dialog
              @open={{state.open}}
              @modal={{true}}
              {{on "close" noteClose}}
              data-test-dialog
            >
              <input aria-label="Name" data-test-name />
            </Dialog>
          {{else}}
            <p>{{row}}</p>
          {{/if}}
        {{/each}}
      </template>,
    );
    await focus('[data-test-opener]');
    state.open = true;
    await settled();
    await focus('[data-test-name]');
    rows.splice(0, 3, 'c', 'b', 'a');
    await settled();

    assert.dom('[data-test-dialog]').matchesSelector(':modal');
    assert.dom('[data-test-name]').isFocused();
    assert.deepEqual(closes, []);

    state.open = false;
    await settled();

    assert.dom('[data-test-opener]').isFocused();
    assert.strictEqual(closes.length, 1);
  });

  test('an open Popover in it stays shown, over the Modal it is in', async function (assert) {
    const rows = trackedArray(['a', 'b', 'c']);

    await render(
      <template>
        {{#each rows key="@identity" as |row|}}
          {{#if (isFirst row)}}
            <Modal @open={{true}} data-test-modal>
              <Popover
                @open={{true}}
                @autoAlign={{true}}
                as |PopoverContent trigger|
              >
                <button type="button" {{trigger}}>Trigger</button>
                <PopoverContent data-test-content>Content</PopoverContent>
              </Popover>
            </Modal>
          {{else}}
            <p>{{row}}</p>
          {{/if}}
        {{/each}}
      </template>,
    );

    const popover = find('[data-test-content]')!.closest('[popover]');

    assert.dom(popover).matchesSelector(':popover-open');

    rows.splice(0, 3, 'c', 'b', 'a');
    await settled();

    assert.dom('[data-test-modal]').matchesSelector(':modal');
    assert.dom(popover).matchesSelector(':popover-open');
  });

  test('an open Popover in a Modal under another comes back with it', async function (assert) {
    const rows = trackedArray(['a', 'b', 'c']);
    const state = trackedObject({ above: false });

    await render(
      <template>
        {{#each rows key="@identity" as |row|}}
          {{#if (isFirst row)}}
            <Modal @open={{true}} data-test-under>
              <Popover
                @open={{true}}
                @autoAlign={{true}}
                as |PopoverContent trigger|
              >
                <button type="button" {{trigger}}>Trigger</button>
                <PopoverContent data-test-content>Content</PopoverContent>
              </Popover>
            </Modal>
          {{else}}
            <p>{{row}}</p>
          {{/if}}
        {{/each}}
        <Modal @open={{state.above}} data-test-above />
      </template>,
    );

    const popover = find('[data-test-content]')!.closest('[popover]');

    state.above = true;
    await settled();
    rows.splice(0, 3, 'c', 'b', 'a');
    await settled();

    assert
      .dom(popover)
      .doesNotMatchSelector(':popover-open', 'not over the one above');

    state.above = false;
    await settled();

    assert.dom('[data-test-under]').matchesSelector(':modal');
    assert.dom(popover).matchesSelector(':popover-open');
  });
});
