import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, find, findAll, render, rerender } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import IconButton from '#src/components/icon-button.gts';
import Edit from '#src/components/icons/edit.ts';
import Notification from '#src/components/icons/notification.ts';

module('Integration | Component | IconButton', function (hooks) {
  setupRenderingTest(hooks);

  test('shows its icon in a tooltip that names it', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <IconButton
          @label="Edit"
          @wrapperClasses="my-tooltip"
          class="my-button"
          data-test-edit
          {{on "click" onClick}}
        ><Edit /></IconButton>
      </template>,
    );

    assert
      .dom('.cds--icon-tooltip.my-tooltip button')
      .hasClass('cds--btn--icon-only')
      .hasClass('cds--btn--primary')
      .hasClass('my-button')
      .hasAttribute('data-test-edit')
      .hasAttribute('type', 'button');
    const label = find('button')?.getAttribute('aria-labelledby');

    assert.dom(`[id="${label}"]`).hasText('Edit', 'the tooltip names it');
    assert.dom('button svg').exists();

    await click('button');
    assert.strictEqual(clicks, 1, 'clicks reach the caller');
  });

  test('@badgeCount shows a badge that describes the button', async function (assert) {
    const count = tracked<number | undefined>(4);

    await render(
      <template>
        <IconButton
          @label="Notifications"
          @kind="ghost"
          @size="lg"
          @badgeCount={{count.value}}
        ><Notification /></IconButton>
      </template>,
    );

    assert
      .dom('button .cds--badge-indicator')
      .hasClass('cds--badge-indicator--count')
      .hasText('4');
    const badge = find('.cds--badge-indicator')?.id;

    assert.dom('button').hasAttribute('aria-describedby', badge ?? '');

    count.value = 1000;
    await rerender();
    assert.dom('.cds--badge-indicator').hasText('999+');

    count.value = 0;
    await rerender();
    assert
      .dom('.cds--badge-indicator')
      .doesNotHaveClass('cds--badge-indicator--count', '0 is a dot')
      .hasText('');
    assert
      .dom('button')
      .doesNotHaveAttribute('aria-describedby', 'a dot describes nothing');

    count.value = undefined;
    await rerender();
    assert.dom('.cds--badge-indicator').doesNotExist();
  });

  test('a disabled button shows no badge', async function (assert) {
    await render(
      <template>
        <IconButton
          @label="Notifications"
          @kind="ghost"
          @size="lg"
          @badgeCount={{4}}
          @disabled={{true}}
        ><Notification /></IconButton>
      </template>,
    );

    assert.dom('.cds--icon-tooltip').hasClass('cds--icon-tooltip--disabled');
    assert.dom('button').isDisabled().doesNotHaveAttribute('aria-describedby');
    assert.dom('.cds--badge-indicator').doesNotExist();
  });

  test("a caller's aria-describedby wins over the badge", async function (assert) {
    await render(
      <template>
        <p id="hint">New messages</p>
        <IconButton
          @label="Notifications"
          @kind="ghost"
          @size="lg"
          @badgeCount={{4}}
          aria-describedby="hint"
        ><Notification /></IconButton>
      </template>,
    );

    assert.dom('button').hasAttribute('aria-describedby', 'hint');
  });

  test('@dangerDescription describes every danger kind', async function (assert) {
    await render(
      <template>
        <IconButton
          @label="Delete"
          @kind="danger--primary"
          @dangerDescription="Permanently deletes this item"
        ><Edit /></IconButton>
      </template>,
    );

    const description = find('button')?.getAttribute('aria-describedby');

    assert
      .dom(`[id="${description}"]`)
      .hasText('Permanently deletes this item');
  });

  test('@isSelected marks a ghost button as pressed', async function (assert) {
    const kind = tracked<'ghost' | 'primary'>('ghost');

    await render(
      <template>
        <IconButton @label="Edit" @kind={{kind.value}} @isSelected={{true}}>
          <Edit />
        </IconButton>
      </template>,
    );

    assert
      .dom('button')
      .hasClass('cds--btn--selected')
      .hasAttribute('aria-pressed', 'true');

    kind.value = 'primary';
    await rerender();
    assert
      .dom('button')
      .doesNotHaveClass('cds--btn--selected')
      .doesNotHaveAttribute('aria-pressed');
  });

  test('activating it closes the tooltip unless @closeOnActivation is false', async function (assert) {
    const closeOnActivation = tracked(true);

    await render(
      <template>
        <IconButton
          @label="Edit"
          @defaultOpen={{true}}
          @closeOnActivation={{closeOnActivation.value}}
        ><Edit /></IconButton>
      </template>,
    );

    assert.dom('.cds--icon-tooltip').hasClass('cds--popover--open');
    await click('button');
    assert.dom('.cds--icon-tooltip').doesNotHaveClass('cds--popover--open');

    closeOnActivation.value = false;
    await render(
      <template>
        <IconButton
          @label="Edit"
          @defaultOpen={{true}}
          @closeOnActivation={{closeOnActivation.value}}
        ><Edit /></IconButton>
      </template>,
    );
    await click('button');
    assert.dom('.cds--icon-tooltip').hasClass('cds--popover--open');
  });

  test('@href renders a link styled as the button', async function (assert) {
    await render(
      <template>
        <IconButton @label="Docs" @href="#docs"><Edit /></IconButton>
      </template>,
    );

    assert
      .dom('.cds--icon-tooltip a.cds--btn--icon-only')
      .hasAttribute('href', '#docs');
  });

  test('a link that becomes a button while disabled stays named by its tooltip', async function (assert) {
    const disabled = tracked(false);

    await render(
      <template>
        <IconButton @label="Docs" @href="#docs" @disabled={{disabled.value}}>
          <Edit />
        </IconButton>
      </template>,
    );
    const id = find('.cds--tooltip-content')!.id;

    assert.dom('a.cds--btn').hasAttribute('aria-labelledby', id);

    disabled.value = true;
    await rerender();
    assert.dom('button.cds--btn').hasAttribute('aria-labelledby', id);

    disabled.value = false;
    await rerender();
    assert.dom('a.cds--btn').hasAttribute('aria-labelledby', id);
  });

  test('a link is described by its badge', async function (assert) {
    await render(
      <template>
        <IconButton
          @label="Notifications"
          @href="#inbox"
          @kind="ghost"
          @size="lg"
          @badgeCount={{4}}
        ><Notification /></IconButton>
      </template>,
    );

    const badge = find('a .cds--badge-indicator');

    assert.dom(badge).hasText('4');
    assert.dom('a').hasAttribute('aria-describedby', badge?.id ?? '');
  });

  test('@renderIcon renders an icon after the content, as Button does', async function (assert) {
    await render(
      <template>
        <IconButton @label="Notify" @renderIcon={{Notification}}>
          <Edit />
        </IconButton>
      </template>,
    );

    const icons = findAll('button svg');

    assert.strictEqual(icons.length, 2);
    assert
      .dom(icons[1] ?? null)
      .hasClass('cds--btn__icon', 'after the content');
  });
});
