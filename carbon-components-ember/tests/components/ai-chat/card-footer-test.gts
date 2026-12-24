import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  waitUntil,
  find,
  findAll,
  triggerEvent,
} from '@ember/test-helpers';
import CardFooter from '#src/components/ai-chat/card-footer.gts';
import Checkmark from '#src/components/icons/checkmark.ts';
import style from 'ember-style-modifier';

import type { CardFooterAction } from '#src/components/ai-chat/card-footer.gts';

module('Integration | Component | ai-chat/CardFooter', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders nothing when @actions is empty', async function (assert) {
    await render(<template><CardFooter /></template>);

    assert.dom('.cds-aichat-card-footer__actions').doesNotExist();
    assert.dom('.cds-aichat-card-footer__icon-actions').doesNotExist();
  });

  test('it renders a button per labeled action and calls @onAction on click', async function (assert) {
    const calls: string[] = [];
    const onAction = (action: CardFooterAction) => calls.push(action.id);
    const actions: CardFooterAction[] = [
      { id: 'a', label: 'Accept' },
      { id: 'b', label: 'Reject' },
    ];

    await render(
      <template>
        <CardFooter @actions={{actions}} @onAction={{onAction}} />
      </template>,
    );

    assert.dom('.cds-aichat-card-footer__actions button').exists({ count: 2 });
    assert
      .dom('.cds-aichat-card-footer__actions button:first-child')
      .hasText('Accept');

    await click('.cds-aichat-card-footer__actions button:first-child');
    assert.deepEqual(calls, ['a']);
  });

  test("its buttons are lg, as upstream's, unless @size says otherwise", async function (assert) {
    const labeled: CardFooterAction[] = [{ id: 'a', label: 'Accept' }];
    const icons: CardFooterAction[] = [
      { id: 'b', label: '', icon: Checkmark, tooltipText: 'Reject' },
    ];

    await render(
      <template>
        <CardFooter @actions={{labeled}} />
        <CardFooter @actions={{labeled}} @size="sm" />
        <CardFooter @actions={{icons}} />
        <CardFooter @actions={{icons}} @size="sm" />
      </template>,
    );

    const sizes = findAll('button').map((button) =>
      ['lg', 'sm'].find((size) =>
        button.classList.contains(`cds--layout--size-${size}`),
      ),
    );

    assert.deepEqual(sizes, ['lg', 'sm', 'lg', 'sm']);
  });

  test('it switches to icon-only buttons when every action lacks a label', async function (assert) {
    const actions: CardFooterAction[] = [
      { id: 'a', label: '', tooltipText: 'Copy' },
      { id: 'b', label: '', tooltipText: 'Delete' },
    ];

    await render(<template><CardFooter @actions={{actions}} /></template>);

    assert.dom('.cds-aichat-card-footer__icon-actions').exists();
    assert.dom('.cds-aichat-card-footer__actions').doesNotExist();
    assert
      .dom('.cds-aichat-card-footer__icon-actions button')
      .exists({ count: 2 });
  });

  test('the icon of an icon-only action keeps its own color', async function (assert) {
    const labeled: CardFooterAction[] = [
      { id: 'a', label: 'Copy', icon: Checkmark, kind: 'ghost' },
    ];
    const iconOnly: CardFooterAction[] = [
      { id: 'a', label: '', tooltipText: 'Copy', icon: Checkmark },
    ];

    await render(
      <template>
        <CardFooter @actions={{labeled}} />
        <CardFooter @actions={{iconOnly}} />
      </template>,
    );

    const colors = findAll('.cds-aichat-card-footer__action-icon').map(
      (icon) => getComputedStyle(icon).fill,
    );

    assert.deepEqual(colors, ['rgb(15, 98, 254)', 'rgb(22, 22, 22)']);
  });

  test('icon-only action tooltips are not clipped by the icon-actions container', async function (assert) {
    const actions: CardFooterAction[] = [
      { id: 'a', label: '', tooltipText: 'Copy' },
    ];

    await render(<template><CardFooter @actions={{actions}} /></template>);

    const container = find(
      '.cds-aichat-card-footer__icon-actions',
    ) as HTMLElement;

    assert.notStrictEqual(
      getComputedStyle(container).overflow,
      'hidden',
      'the container does not clip its own contents — a Tooltip popping up above one of its buttons (the default alignment) would otherwise be cut off',
    );

    await triggerEvent('.cds--tooltip', 'mouseenter');
    await waitUntil(() =>
      find('.cds--tooltip')?.classList.contains('cds--popover--open'),
    );

    const containerRect = container.getBoundingClientRect();
    const tooltipRect = find('.cds--popover-content')!.getBoundingClientRect();

    assert.true(
      tooltipRect.top < containerRect.top,
      "the open tooltip renders above the icon-actions container's own box (its default alignment), so it must not be clipped there",
    );
  });

  test('it stacks more than two actions', async function (assert) {
    const actions: CardFooterAction[] = [
      { id: 'a', label: 'One' },
      { id: 'b', label: 'Two' },
      { id: 'c', label: 'Three' },
    ];

    await render(<template><CardFooter @actions={{actions}} /></template>);

    assert
      .dom('.cds-aichat-card-footer__actions')
      .hasClass('cds-aichat-card-footer__actions--stacked');
  });

  test('its buttons fill the footer, side by side or stacked', async function (assert) {
    const two: CardFooterAction[] = [
      { id: 'a', label: 'One' },
      { id: 'b', label: 'Two' },
    ];
    const three: CardFooterAction[] = [...two, { id: 'c', label: 'Three' }];

    const widths = () => {
      const footer = find('.cds-aichat-card-footer__actions')!;

      return {
        footer: footer.getBoundingClientRect().width,
        buttons: [...footer.querySelectorAll('.cds--btn')].map(
          (button) => button.getBoundingClientRect().width,
        ),
      };
    };

    await render(
      <template>
        <div {{style width="500px"}}><CardFooter @actions={{two}} /></div>
      </template>,
    );
    let { footer, buttons } = widths();

    assert.true(
      Math.abs(buttons.reduce((sum, w) => sum + w, 0) + 1 - footer) < 1,
      'side by side, the buttons and the 1px gap between them fill the row',
    );

    await render(
      <template>
        <div {{style width="500px"}}><CardFooter @actions={{three}} /></div>
      </template>,
    );
    ({ footer, buttons } = widths());
    assert.true(
      buttons.every((w) => Math.abs(w - footer) < 1),
      'stacked, each button spans the footer',
    );
  });

  test('it renders each labeled action kind as exactly one Button variant', async function (assert) {
    const allKindClasses = [
      'cds--btn--primary',
      'cds--btn--secondary',
      'cds--btn--tertiary',
      'cds--btn--ghost',
      'cds--btn--danger',
    ];
    const actions: CardFooterAction[] = [
      { id: 'a', label: 'Primary', kind: 'primary' },
      { id: 'b', label: 'Secondary' },
      { id: 'c', label: 'Tertiary', kind: 'tertiary' },
      { id: 'd', label: 'Ghost', kind: 'ghost' },
      { id: 'e', label: 'Danger', kind: 'danger' },
    ];

    await render(<template><CardFooter @actions={{actions}} /></template>);

    const buttons = document.querySelectorAll(
      '.cds-aichat-card-footer__actions button',
    );
    const expectedClasses = [
      'cds--btn--primary',
      'cds--btn--secondary',
      'cds--btn--tertiary',
      'cds--btn--ghost',
      'cds--btn--danger',
    ];

    expectedClasses.forEach((expected, index) => {
      const present = allKindClasses.filter((kindClass) =>
        buttons[index]!.classList.contains(kindClass),
      );

      assert.deepEqual(
        present,
        [expected],
        `action ${index} (kind ${actions[index]!.kind ?? 'unset'}) renders exactly the ${expected} variant class`,
      );
    });
  });

  test('it defaults icon-only actions to ghost but respects an explicit kind', async function (assert) {
    const allKindClasses = [
      'cds--btn--primary',
      'cds--btn--secondary',
      'cds--btn--tertiary',
      'cds--btn--ghost',
      'cds--btn--danger',
    ];
    const actions: CardFooterAction[] = [
      { id: 'a', label: '', tooltipText: 'Default' },
      { id: 'b', label: '', tooltipText: 'Danger', kind: 'danger' },
    ];

    await render(<template><CardFooter @actions={{actions}} /></template>);

    const buttons = document.querySelectorAll(
      '.cds-aichat-card-footer__icon-actions button',
    );

    assert.deepEqual(
      allKindClasses.filter((kindClass) =>
        buttons[0]!.classList.contains(kindClass),
      ),
      ['cds--btn--ghost'],
      'icon-only action with no kind defaults to ghost',
    );
    assert.deepEqual(
      allKindClasses.filter((kindClass) =>
        buttons[1]!.classList.contains(kindClass),
      ),
      ['cds--btn--danger'],
      'icon-only action respects an explicit kind instead of always being ghost',
    );
  });

  test('it opts icon-only and labeled action icons out of the default icon margin', async function (assert) {
    const actions: CardFooterAction[] = [
      { id: 'a', label: '', tooltipText: 'Copy', icon: Checkmark },
    ];

    await render(<template><CardFooter @actions={{actions}} /></template>);

    assert
      .dom('.cds-aichat-card-footer__icon-actions svg')
      .hasClass('cds-aichat-card-footer__action-icon');

    const labeledActions: CardFooterAction[] = [
      { id: 'a', label: 'Accept', icon: Checkmark },
    ];

    await render(
      <template><CardFooter @actions={{labeledActions}} /></template>,
    );

    assert
      .dom('.cds-aichat-card-footer__actions svg')
      .hasClass('cds-aichat-card-footer__action-icon');
  });
});
