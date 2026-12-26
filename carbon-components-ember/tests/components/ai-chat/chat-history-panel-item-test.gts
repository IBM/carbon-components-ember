import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  fillIn,
  find,
  focus,
  settled,
  triggerKeyEvent,
  waitUntil,
  findAll,
} from '@ember/test-helpers';
import ChatHistoryPanelItem from '#src/components/ai-chat/chat-history-panel-item.gts';
import { Delete } from '#src/icons.ts';
import { tracked } from '@glimmer/tracking';
import style from 'ember-style-modifier';

import type { ChatHistoryItemAction } from '#src/components/ai-chat/chat-history-panel-item.gts';

module('Integration | Component | ai-chat/ChatHistoryPanelItem', (hooks) => {
  setupRenderingTest(hooks);

  test('renders the name and calls @onSelect with itemId/itemName on click', async function (assert) {
    const calls: Array<{ itemId?: string; itemName?: string }> = [];
    const onSelect = (detail: { itemId?: string; itemName?: string }) =>
      calls.push(detail);

    await render(
      <template>
        <ChatHistoryPanelItem
          @id="chat-1"
          @name="My chat"
          @onSelect={{onSelect}}
        />
      </template>,
    );

    assert.dom('.cds--side-nav__link-text').hasText('My chat');

    await click('.cds--side-nav__link');
    assert.deepEqual(calls, [{ itemId: 'chat-1', itemName: 'My chat' }]);
  });

  test('renders a list item', async function (assert) {
    await render(
      <template>
        <ul><ChatHistoryPanelItem @name="My chat" /></ul>
      </template>,
    );

    assert.dom('li.cds-aichat-history-panel-item').exists();
  });

  test('an actions block replaces the overflow menu', async function (assert) {
    await render(
      <template>
        <ChatHistoryPanelItem @name="My chat">
          <:actions>
            <button type="button" data-test-action>Pin</button>
          </:actions>
        </ChatHistoryPanelItem>
      </template>,
    );

    assert.dom('.cds--overflow-menu').doesNotExist();
    assert
      .dom('[data-test-action]')
      .isVisible("it's shown without a hover, as upstream's slot is");
  });

  test('a long name leaves room for the actions, and the whole row selects it', async function (assert) {
    const selected: (string | undefined)[] = [];
    const onSelect = ({ itemId }: { itemId?: string }) => selected.push(itemId);

    await render(
      <template>
        <ul {{style inlineSize="12rem"}}>
          <ChatHistoryPanelItem
            @id="chat-1"
            @name="A chat whose name is far too long for the list it's in"
            @onSelect={{onSelect}}
          />
        </ul>
      </template>,
    );

    const row = find('.cds-aichat-history-panel-item')!.getBoundingClientRect();
    const menu = find('.cds--overflow-menu')!.getBoundingClientRect();

    assert.true(menu.right <= row.right, 'the menu is inside the row');

    // Beside the menu, past the button's own box.
    const y = row.top + row.height / 2;
    const edge = document.elementFromPoint(row.right - 4, y);

    assert.dom(edge).hasClass('cds--side-nav__link');
    await click(edge!);
    assert.deepEqual(selected, ['chat-1']);
  });

  test('the rename input is named "Chat name"', async function (assert) {
    await render(
      <template>
        <ul><ChatHistoryPanelItem @name="My chat" @rename={{true}} /></ul>
      </template>,
    );

    assert
      .dom('.cds-aichat-history-panel-item-input input')
      .hasAttribute('aria-label', 'Chat name');
  });

  test('@selected adds the current-link class', async function (assert) {
    await render(
      <template>
        <ChatHistoryPanelItem @name="My chat" @selected={{true}} />
      </template>,
    );

    assert.dom('.cds--side-nav__link').hasClass('cds--side-nav__link--current');
  });

  test('@rename swaps the row for a ChatHistoryPanelItemInput', async function (assert) {
    await render(
      <template>
        <ChatHistoryPanelItem @name="My chat" @rename={{true}} />
      </template>,
    );

    assert.dom('.cds--side-nav__link').doesNotExist();
    assert.dom('.cds-aichat-history-panel-item-input').exists();
    assert
      .dom('.cds-aichat-history-panel-item-input input')
      .hasValue('My chat');
  });

  test('canceling a rename exits rename mode locally and calls @onRenameCancel', async function (assert) {
    let cancelCalls = 0;
    const onRenameCancel = () => cancelCalls++;

    await render(
      <template>
        <ChatHistoryPanelItem
          @name="My chat"
          @rename={{true}}
          @onRenameCancel={{onRenameCancel}}
        />
      </template>,
    );

    await click('.cds-aichat-history-panel-item-input__cancel');
    assert
      .dom('.cds-aichat-history-panel-item-input')
      .doesNotExist('rename mode exits on its own');
    assert.dom('.cds--side-nav__link').exists();
    assert.strictEqual(cancelCalls, 1);
  });

  test('saving a rename (after changing the value) exits rename mode locally and calls @onRenameSave', async function (assert) {
    const saveCalls: string[] = [];
    const onSave = (value: string) => saveCalls.push(value);

    await render(
      <template>
        <ChatHistoryPanelItem
          @name="My chat"
          @rename={{true}}
          @onRenameSave={{onSave}}
        />
      </template>,
    );

    await fillIn('.cds-aichat-history-panel-item-input input', 'New name');
    await click('.cds-aichat-history-panel-item-input__save');
    assert
      .dom('.cds-aichat-history-panel-item-input')
      .doesNotExist('rename mode exits on its own');
    assert.dom('.cds--side-nav__link').exists();
    assert.deepEqual(saveCalls, ['New name']);
  });

  test("a falling edge on @rename (e.g. the host switched to renaming a different item) closes this item's rename UI too", async function (assert) {
    const rename = tracked(true);

    await render(
      <template>
        <ChatHistoryPanelItem @name="My chat" @rename={{rename.value}} />
      </template>,
    );
    assert
      .dom('.cds-aichat-history-panel-item-input')
      .exists('rename mode starts open per @rename');

    rename.value = false;
    await settled();
    assert
      .dom('.cds-aichat-history-panel-item-input')
      .doesNotExist('rename mode closes once @rename flips back to false');
    assert.dom('.cds--side-nav__link').exists();
  });

  test('renders one overflow-menu action per entry in @actions, and calls @onMenuAction with the clicked action', async function (assert) {
    const calls: Array<{
      action?: string;
      itemId?: string;
      itemName?: string;
    }> = [];
    const onMenuAction = (detail: {
      action?: string;
      itemId?: string;
      itemName?: string;
    }) => calls.push(detail);

    await render(
      <template>
        <ChatHistoryPanelItem
          @id="chat-1"
          @name="My chat"
          @actions={{array
            (hash text="Rename")
            (hash text="Delete" icon=Delete delete=true)
          }}
          @onMenuAction={{onMenuAction}}
        />
      </template>,
    );

    await click('.cds--overflow-menu');
    assert.dom('.cds--overflow-menu-options__option').exists({ count: 2 });
    assert
      .dom('.cds--overflow-menu-options__option--danger')
      .exists({ count: 1 });

    // The action's icon is its own `.option-icon` beside the text
    // `.option-content`, which the icon's auto margin keeps at the item's
    // end, as upstream's `cds-overflow-menu-item` lays it out.
    assert
      .dom(
        '.cds--overflow-menu-options__option:last-child .cds--overflow-menu-options__option-icon svg',
      )
      .exists();
    assert
      .dom(
        '.cds--overflow-menu-options__option:last-child .cds--overflow-menu-options__option-content svg',
      )
      .doesNotExist();
    // "Rename" passes no `icon`, so it has no `.option-icon`.
    assert
      .dom(
        '.cds--overflow-menu-options__option:first-child .cds--overflow-menu-options__option-icon',
      )
      .doesNotExist();
    assert
      .dom(
        '.cds--overflow-menu-options__option:first-child .cds--overflow-menu-options__option-content',
      )
      .hasText('Rename');

    await click('.cds--overflow-menu-options__option:last-child button');
    assert.deepEqual(calls, [
      { action: 'Delete', itemId: 'chat-1', itemName: 'My chat' },
    ]);
  });

  test('the overflow menu is flipped, so it opens back over the panel instead of past its end', async function (assert) {
    // The trigger sits against the end of a history panel that's usually
    // much narrower than the viewport, so the menu lines up with the
    // trigger's end edge rather than its start edge.
    await render(
      <template>
        <ChatHistoryPanelItem
          @id="chat-1"
          @name="My chat"
          @actions={{array
            (hash text="Rename")
            (hash text="Delete" delete=true)
          }}
        />
      </template>,
    );

    await click('.cds--overflow-menu');

    assert
      .dom('.cds--overflow-menu-options')
      .hasClass('cds--overflow-menu--flip');
  });

  test('the overflow menu is hidden by default and shown via @showActions', async function (assert) {
    await render(<template><ChatHistoryPanelItem @name="My chat" /></template>);
    assert
      .dom('.cds-aichat-history-panel-item__actions')
      .doesNotHaveClass('cds-aichat-history-panel-item__actions--always-show');

    await render(
      <template>
        <ChatHistoryPanelItem @name="My chat" @showActions={{true}} />
      </template>,
    );
    assert
      .dom('.cds-aichat-history-panel-item__actions')
      .hasClass('cds-aichat-history-panel-item__actions--always-show');
  });

  test('a disabled action stays in the menu, disabled, and focus starts on the first enabled one', async function (assert) {
    await render(
      <template>
        <ChatHistoryPanelItem
          @id="chat-1"
          @name="My chat"
          @actions={{array
            (hash text="Rename" disabled=true)
            (hash text="Share")
            (hash text="Delete")
          }}
        />
      </template>,
    );

    await click('.cds--overflow-menu');
    assert
      .dom(
        '.cds--overflow-menu-options__option:first-child .cds--overflow-menu-options__btn',
      )
      .isDisabled();
    assert
      .dom(
        '.cds--overflow-menu-options__option:nth-child(2) .cds--overflow-menu-options__btn',
      )
      .isFocused();
  });

  test('Escape closes the open menu, keeps the event from the page and focuses the trigger', async function (assert) {
    let reached = false;
    const spy = () => (reached = true);

    document.body.addEventListener('keydown', spy);

    await render(
      <template>
        <ChatHistoryPanelItem
          @id="chat-1"
          @name="My chat"
          @actions={{array (hash text="Rename") (hash text="Delete")}}
        />
      </template>,
    );

    await click('.cds--overflow-menu');
    assert.dom('.cds--overflow-menu-options').exists();
    await triggerKeyEvent(
      '.cds--overflow-menu-options__btn',
      'keydown',
      'Escape',
    );

    assert.dom('.cds--overflow-menu-options').doesNotExist();
    assert.dom('.cds--overflow-menu').isFocused();
    document.body.removeEventListener('keydown', spy);
    assert.false(reached, 'the Escape stops at the menu');
  });

  test('an action that becomes disabled under focus closes the menu and focuses the trigger', async function (assert) {
    class State {
      @tracked actions: ChatHistoryItemAction[] = [
        { text: 'Rename' },
        { text: 'Delete' },
      ];
    }
    const state = new State();

    await render(
      <template>
        <ChatHistoryPanelItem
          @id="chat-1"
          @name="My chat"
          @actions={{state.actions}}
        />
      </template>,
    );
    await click('.cds--overflow-menu');
    assert
      .dom(
        '.cds--overflow-menu-options__option:first-child .cds--overflow-menu-options__btn',
      )
      .isFocused();

    // Changed from outside the menu, as a host's own state would.
    state.actions = [{ text: 'Rename', disabled: true }, { text: 'Delete' }];
    await settled();

    assert.dom('.cds--overflow-menu-options').doesNotExist();
    assert.dom('.cds--overflow-menu').isFocused();
  });

  test('replacing the actions, or disabling a different one, leaves the open menu and its focus alone', async function (assert) {
    class State {
      @tracked actions: ChatHistoryItemAction[] = [
        { text: 'Rename' },
        { text: 'Share' },
        { text: 'Delete' },
      ];
    }
    const state = new State();

    await render(
      <template>
        <ChatHistoryPanelItem
          @id="chat-1"
          @name="My chat"
          @actions={{state.actions}}
        />
      </template>,
    );
    await click('.cds--overflow-menu');
    const first = () =>
      document.querySelector(
        '.cds--overflow-menu-options__option:first-child .cds--overflow-menu-options__btn',
      );

    assert.dom(first()).isFocused();

    state.actions = state.actions.map((action) => ({ ...action }));
    await settled();
    assert.dom('.cds--overflow-menu-options').exists('fresh objects');
    assert.dom(first()).isFocused();

    state.actions = [
      { text: 'Rename' },
      { text: 'Share', disabled: true },
      { text: 'Delete' },
    ];
    await settled();
    assert.dom('.cds--overflow-menu-options').exists('another action disabled');
    assert.dom(first()).isFocused();
  });

  test('the menu closes and the trigger takes focus when the focused action is replaced or removed', async function (assert) {
    class State {
      @tracked actions: ChatHistoryItemAction[] = [
        { text: 'Rename' },
        { text: 'Delete' },
      ];
    }
    const state = new State();

    await render(
      <template>
        <ChatHistoryPanelItem
          @id="chat-1"
          @name="My chat"
          @actions={{state.actions}}
        />
      </template>,
    );
    await click('.cds--overflow-menu');

    // Enter on the focused button would otherwise run Delete.
    state.actions = [{ text: 'Delete' }, { text: 'Rename' }];
    await settled();

    assert.dom('.cds--overflow-menu-options').doesNotExist();
    assert.dom('.cds--overflow-menu').isFocused();

    await click('.cds--overflow-menu');
    await focus('.cds--overflow-menu-options__option:last-child button');
    state.actions = [{ text: 'Delete' }];
    await settled();

    assert.dom('.cds--overflow-menu-options').doesNotExist();
    assert.dom('.cds--overflow-menu').isFocused();
  });

  test('entering rename mode while the menu is open does not reopen it afterwards', async function (assert) {
    class State {
      @tracked rename = false;
    }
    const state = new State();

    await render(
      <template>
        <ChatHistoryPanelItem
          @id="chat-1"
          @name="My chat"
          @rename={{state.rename}}
          @actions={{array (hash text="Rename")}}
        />
      </template>,
    );
    await click('.cds--overflow-menu');
    assert.dom('.cds--overflow-menu-options').exists();

    state.rename = true;
    await settled();
    state.rename = false;
    await settled();

    assert.dom('.cds--overflow-menu').exists();
    assert.dom('.cds--overflow-menu-options').doesNotExist();
  });

  test('ending a rename from the keyboard keeps the focus on the item', async function (assert) {
    const rename = tracked(false);
    const done = () => (rename.value = false);
    const prevented: boolean[] = [];
    const note = (event: KeyboardEvent) =>
      prevented.push(event.defaultPrevented);

    await render(
      <template>
        {{! eslint-disable-next-line ember/template-no-invalid-interactive -- records what reaches it }}
        <ul {{on "keydown" note}}>
          <ChatHistoryPanelItem
            @name="One"
            @rename={{rename.value}}
            @onRenameCancel={{done}}
            @onRenameSave={{done}}
          />
        </ul>
      </template>,
    );
    const input = '.cds-aichat-history-panel-item input';

    for (const key of ['Escape', 'Enter']) {
      rename.value = true;
      await settled();
      await waitUntil(() => find(input) === document.activeElement);
      await fillIn(input, 'Uno');
      await triggerKeyEvent(input, 'keydown', key);

      assert.dom('.cds--side-nav__link').isFocused(key);
    }

    // Or Enter would go on to click the row.
    assert.deepEqual(prevented, [true], 'Enter is prevented');
  });

  test('a rename saved as the focus leaves leaves the focus there', async function (assert) {
    const save = (name: string) => assert.step(name);

    await render(
      <template>
        <ul>
          <ChatHistoryPanelItem
            @name="One"
            @rename={{true}}
            @onRenameSave={{save}}
          />
        </ul>
        <button type="button" data-test-outside>Outside</button>
      </template>,
    );
    const input = '.cds-aichat-history-panel-item input';

    await waitUntil(() => find(input) === document.activeElement);
    await fillIn(input, 'Uno');
    await focus('[data-test-outside]');

    assert.verifySteps(['Uno']);
    assert.dom('[data-test-outside]').isFocused();
  });

  test('a collapsed group hides the menu buttons @showActions shows', async function (assert) {
    await render(
      <template>
        <ul>
          <ChatHistoryPanelItem
            @name="Shown"
            @showActions={{true}}
            @parentMenuExpanded={{true}}
          />
        </ul>
        <ul class="cds--side-nav__menu" {{style visibility="hidden"}}>
          <ChatHistoryPanelItem
            @name="Hidden"
            @showActions={{true}}
            @parentMenuExpanded={{false}}
          />
        </ul>
      </template>,
    );
    const [shown, hidden] = findAll('.cds--overflow-menu');

    assert.dom(shown).hasStyle({ visibility: 'visible' });
    assert.dom(hidden).hasStyle({ visibility: 'hidden' });
  });
});
