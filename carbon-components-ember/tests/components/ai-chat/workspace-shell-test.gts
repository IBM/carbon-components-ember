import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, waitUntil, find, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import WorkspaceShell from '#src/components/ai-chat/workspace-shell.gts';
import style from 'ember-style-modifier';
import { waitForAnimationFrame } from '../../helpers';

module('Integration | Component | ai-chat/WorkspaceShell', (hooks) => {
  setupRenderingTest(hooks);

  test('renders all five blocks in a single composition', async function (assert) {
    await render(
      <template>
        <WorkspaceShell>
          <:toolbar><div class="tb">Toolbar</div></:toolbar>
          <:notification><div class="nt">Notification</div></:notification>
          <:header as |Header|><Header @titleText="Order" /></:header>
          <:body><div class="bd">Body</div></:body>
          <:footer><div class="ft">Footer</div></:footer>
        </WorkspaceShell>
      </template>,
    );

    assert.dom('.cds-aichat-workspace-shell__toolbar .tb').exists();
    assert.dom('.cds-aichat-workspace-shell__notification .nt').exists();
    assert.dom('.cds-aichat-workspace-shell__header').exists();
    assert
      .dom('.cds-aichat-workspace-shell__header-title')
      .containsText('Order');
    assert.dom('.cds-aichat-workspace-shell__body-wrapper .bd').exists();
    assert.dom('.ft').exists();
  });

  test('the yielded header is not collapsible by default (@autoCollapsibleHeader unset)', async function (assert) {
    await render(
      <template>
        <WorkspaceShell>
          <:header as |Header|><Header @titleText="Order" /></:header>
        </WorkspaceShell>
      </template>,
    );

    assert.dom('details').doesNotExist();
    assert.dom('.cds-aichat-workspace-shell__header').exists();
  });

  test('@autoCollapsibleHeader collapses the header once the shell is too short for it', async function (assert) {
    await render(
      <template>
        <WorkspaceShell
          @autoCollapsibleHeader={{true}}
          {{style blockSize="40px" overflow="hidden"}}
        >
          <:header as |Header|><Header @titleText="Order" /></:header>
          <:body><div class="bd">Body</div></:body>
        </WorkspaceShell>
      </template>,
    );

    await waitUntil(() => find('.cds-aichat-workspace-shell__header-details'));

    assert.dom('.cds-aichat-workspace-shell__header-details').exists();
    assert
      .dom('.cds-aichat-workspace-shell__header-title')
      .containsText('Order');
  });

  test('@autoCollapsibleHeader measures a replaced header anew', async function (assert) {
    const tall = tracked(true);

    await render(
      <template>
        <WorkspaceShell
          @autoCollapsibleHeader={{true}}
          {{style blockSize="240px"}}
        >
          <:header as |Header|>
            {{#if tall.value}}
              <Header @titleText="A">
                <:headerDescription>
                  <div {{style blockSize="150px"}}>tall</div>
                </:headerDescription>
              </Header>
            {{else}}
              <Header @titleText="B" />
            {{/if}}
          </:header>
          <:body>body</:body>
        </WorkspaceShell>
      </template>,
    );
    await waitUntil(() => find('.cds-aichat-workspace-shell__header-details'));

    tall.value = false;
    await settled();
    await waitUntil(() => find('.cds-aichat-workspace-shell__header'));
    await waitForAnimationFrame();
    await settled();

    assert.dom('.cds-aichat-workspace-shell__header-details').doesNotExist();
  });

  test('hides the toolbar and notification it has no blocks for', async function (assert) {
    await render(
      <template>
        <WorkspaceShell>
          <:body><div class="bd">Body</div></:body>
        </WorkspaceShell>
      </template>,
    );

    // Its CSS hides them while they're :empty.
    for (const slot of ['toolbar', 'notification']) {
      const element = find(`.cds-aichat-workspace-shell__${slot}`)!;

      assert.true(element.matches(':empty'), slot);
      assert.strictEqual(getComputedStyle(element).display, 'none', slot);
    }
  });
});
