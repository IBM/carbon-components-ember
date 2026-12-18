import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, waitUntil, find } from '@ember/test-helpers';
import WorkspaceShellFooter from '#src/components/ai-chat/workspace-shell-footer.gts';
import style from 'ember-style-modifier';
import Add from '#src/components/icons/add.ts';

module('Integration | Component | ai-chat/WorkspaceShellFooter', (hooks) => {
  setupRenderingTest(hooks);

  test('renders one button per action, ghost/tertiary before primary', async function (assert) {
    const actions = [
      { label: 'Confirm', kind: 'primary' as const },
      { label: 'Cancel', kind: 'ghost' as const },
    ];

    await render(
      <template><WorkspaceShellFooter @actions={{actions}} /></template>,
    );

    const buttons = document.querySelectorAll(
      '.cds-aichat-workspace-shell__footer button',
    );

    assert.strictEqual(buttons.length, 2);
    assert.dom(buttons[0]).hasText('Cancel');
    assert.dom(buttons[1]).hasText('Confirm');
  });

  test('@onClick receives the clicked action', async function (assert) {
    const calls: string[] = [];
    const actions = [{ label: 'Confirm', kind: 'primary' as const }];
    const onClick = (action: { label: string }) => calls.push(action.label);

    await render(
      <template>
        <WorkspaceShellFooter @actions={{actions}} @onClick={{onClick}} />
      </template>,
    );

    await click('.cds-aichat-workspace-shell__footer button');
    assert.deepEqual(calls, ['Confirm']);
  });

  test('three actions get the three-buttons class', async function (assert) {
    const actions = [
      { label: 'A', kind: 'ghost' as const },
      { label: 'B', kind: 'tertiary' as const },
      { label: 'C', kind: 'primary' as const },
    ];

    await render(
      <template><WorkspaceShellFooter @actions={{actions}} /></template>,
    );

    assert
      .dom('.cds-aichat-workspace-shell__footer')
      .hasClass('cds-aichat-workspace-shell__footer--three-buttons');
  });

  test('kind: secondary renders the secondary Button variant class', async function (assert) {
    const actions = [{ label: 'Secondary', kind: 'secondary' as const }];

    await render(
      <template><WorkspaceShellFooter @actions={{actions}} /></template>,
    );

    assert
      .dom('.cds-aichat-workspace-shell__footer button')
      .hasClass('cds--btn--secondary');
  });

  test('kind: danger renders the danger Button variant class', async function (assert) {
    const actions = [{ label: 'Danger', kind: 'danger' as const }];

    await render(
      <template><WorkspaceShellFooter @actions={{actions}} /></template>,
    );

    assert
      .dom('.cds-aichat-workspace-shell__footer button')
      .hasClass('cds--btn--danger');
  });

  test('reverses order once the shell narrows below 671px', async function (assert) {
    const actions = [
      { label: 'Cancel', kind: 'ghost' as const },
      { label: 'Confirm', kind: 'primary' as const },
    ];

    await render(
      <template>
        <div {{style maxInlineSize="400px"}}>
          <WorkspaceShellFooter @actions={{actions}} />
        </div>
      </template>,
    );

    await waitUntil(() =>
      find('.cds-aichat-workspace-shell__footer[data-stacked]'),
    );

    const buttons = document.querySelectorAll(
      '.cds-aichat-workspace-shell__footer button',
    );

    assert.strictEqual(buttons.length, 2);
    assert.dom(buttons[0]).hasText('Confirm');
    assert.dom(buttons[1]).hasText('Cancel');
  });

  test('preserves the relative order of same-kind (tied-rank) actions once stacked', async function (assert) {
    const actions = [
      { label: 'A', kind: 'ghost' as const },
      { label: 'B', kind: 'ghost' as const },
      { label: 'C', kind: 'primary' as const },
    ];

    await render(
      <template>
        <div {{style maxInlineSize="400px"}}>
          <WorkspaceShellFooter @actions={{actions}} />
        </div>
      </template>,
    );

    await waitUntil(() =>
      find('.cds-aichat-workspace-shell__footer[data-stacked]'),
    );

    const buttons = document.querySelectorAll(
      '.cds-aichat-workspace-shell__footer button',
    );

    assert.strictEqual(buttons.length, 3);
    assert.dom(buttons[0]).hasText('C');
    assert.dom(buttons[1]).hasText('A');
    assert.dom(buttons[2]).hasText('B');
  });

  test('its 2xl buttons fill their columns, and the whole width once stacked', async function (assert) {
    const actions = [
      { label: 'Cancel', kind: 'ghost' as const },
      { label: 'Back', kind: 'secondary' as const },
      { label: 'Confirm', kind: 'primary' as const },
    ];
    const widths = () =>
      Array.from(
        document.querySelectorAll<HTMLElement>(
          '.cds-aichat-workspace-shell__footer .cds--btn',
        ),
        (button) => button.offsetWidth,
      );

    await render(
      <template>
        <div {{style inlineSize="800px"}}>
          <WorkspaceShellFooter @actions={{actions}} />
        </div>
      </template>,
    );
    assert.dom('.cds--btn').hasClass('cds--btn--2xl');
    assert.deepEqual(widths(), [400, 200, 200]);

    await render(
      <template>
        <div {{style inlineSize="400px"}}>
          <WorkspaceShellFooter @actions={{actions}} />
        </div>
      </template>,
    );
    await waitUntil(() =>
      find('.cds-aichat-workspace-shell__footer[data-stacked]'),
    );
    assert.deepEqual(widths(), [400, 400, 400]);
  });

  test('an action icon follows its label, as in a Carbon button', async function (assert) {
    const actions = [{ label: 'Add', kind: 'primary' as const, icon: Add }];

    await render(
      <template><WorkspaceShellFooter @actions={{actions}} /></template>,
    );
    assert.dom('.cds--btn').hasText('Add');
    assert.dom('.cds--btn > svg:last-child').hasClass('cds--btn__icon');
  });

  test('a danger--ghost action comes before tertiary ones', async function (assert) {
    const actions = [
      { label: 'Save', kind: 'primary' as const },
      { label: 'Back', kind: 'tertiary' as const },
      { label: 'Delete', kind: 'danger--ghost' as const },
    ];

    await render(
      <template><WorkspaceShellFooter @actions={{actions}} /></template>,
    );
    assert.deepEqual(
      Array.from(document.querySelectorAll('.cds--btn'), (button) =>
        button.textContent?.trim(),
      ),
      ['Delete', 'Back', 'Save'],
    );
  });
});
