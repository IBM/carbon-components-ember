import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  find,
  findAll,
  focus,
  render,
  settled,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Button from '#src/components/button.gts';
import ButtonSet from '#src/components/button-set.gts';
import Help from '#src/components/icons/help.ts';
import { waitForAnimationFrame } from '../helpers';

import type { ButtonSignature } from '#src/components/button.gts';

type Kind = ButtonSignature['Args']['kind'];

const labels = () =>
  findAll('.cds--btn-set__fluid-inner > .cds--btn').map((button) =>
    button.textContent?.trim(),
  );

module('Integration | Component | ButtonSet', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders its buttons side by side', async function (assert) {
    await render(
      <template>
        <ButtonSet class="extra">
          <Button @kind="secondary">Cancel</Button>
          <Button>Save</Button>
        </ButtonSet>
      </template>,
    );

    assert
      .dom('div.cds--btn-set')
      .hasClass('extra')
      .doesNotHaveClass('cds--btn-set--stacked')
      .doesNotHaveClass('cds--btn-set--fluid');
    assert.dom('.cds--btn-set > .cds--btn').exists({ count: 2 });
  });

  test('@stacked stacks them', async function (assert) {
    await render(
      <template>
        <ButtonSet @stacked={{true}}><Button>Save</Button></ButtonSet>
      </template>,
    );

    assert.dom('.cds--btn-set').hasClass('cds--btn-set--stacked');
  });

  test('a fluid set stacks when its container is too narrow', async function (assert) {
    await render(
      <template>
        <div id="container">
          <ButtonSet @fluid={{true}} @stacked={{true}}>
            <Button @kind="secondary">Cancel</Button>
            <Button>Save</Button>
          </ButtonSet>
        </div>
      </template>,
    );
    const container = find('#container') as HTMLElement;

    const resize = async (width: string) => {
      container.style.inlineSize = width;
      await waitForAnimationFrame();
      await settled();
    };

    await resize('800px');
    assert
      .dom('.cds--btn-set')
      .hasClass('cds--btn-set--fluid')
      .doesNotHaveClass('cds--btn-set--stacked', 'ignores @stacked');
    assert.dom('.cds--btn-set__fluid-inner > .cds--btn').exists({ count: 2 });

    await resize('200px');
    assert.dom('.cds--btn-set').hasClass('cds--btn-set--stacked');
  });

  test('a fluid set sorts the buttons it yields by kind, primary first when stacked, and keeps focus', async function (assert) {
    await render(
      <template>
        <div id="container">
          <ButtonSet @fluid={{true}} as |SetButton|>
            <SetButton>Primary</SetButton>
            <SetButton @kind="ghost">Ghost</SetButton>
            <SetButton @kind="danger">Danger</SetButton>
            <SetButton @kind="secondary">Secondary</SetButton>
          </ButtonSet>
        </div>
      </template>,
    );
    const container = find('#container') as HTMLElement;

    const resize = async (width: string) => {
      container.style.inlineSize = width;
      await waitForAnimationFrame();
      await settled();
    };

    await resize('1000px');
    assert.deepEqual(labels(), ['Ghost', 'Secondary', 'Danger', 'Primary']);

    await focus('.cds--btn--secondary');
    await resize('200px');
    assert.dom('.cds--btn-set').hasClass('cds--btn-set--stacked');
    assert.deepEqual(labels(), ['Primary', 'Danger', 'Secondary', 'Ghost']);
    assert.dom('.cds--btn--secondary').isFocused();
  });

  test('a fluid set sorts buttons as they come, go and change kind', async function (assert) {
    const state = { ghost: tracked(false), kind: tracked<Kind>('secondary') };
    let clicks = 0;
    const save = () => clicks++;

    await render(
      <template>
        <div id="container">
          <ButtonSet @fluid={{true}} as |SetButton|>
            {{#if state.ghost.value}}
              <SetButton @kind="ghost">Help</SetButton>
            {{/if}}
            <SetButton class="save" {{on "click" save}}>Save</SetButton>
            <SetButton @kind={{state.kind.value}}>Cancel</SetButton>
          </ButtonSet>
        </div>
      </template>,
    );
    (find('#container') as HTMLElement).style.inlineSize = '1000px';
    await waitForAnimationFrame();
    await settled();
    assert.deepEqual(labels(), ['Cancel', 'Save']);

    state.ghost.value = true;
    await settled();
    assert.deepEqual(labels(), ['Help', 'Cancel', 'Save']);

    state.kind.value = 'ghost';
    await settled();
    assert.deepEqual(
      labels(),
      ['Help', 'Cancel', 'Save'],
      'a tie keeps the order the buttons are written in',
    );

    state.ghost.value = false;
    await settled();
    assert.deepEqual(labels(), ['Cancel', 'Save']);

    await click('.save');
    assert.strictEqual(clicks, 1, "the caller's {{on}} reaches the button");
  });

  test('a fluid set moves an icon-only button with its tooltip', async function (assert) {
    await render(
      <template>
        <div id="container">
          <ButtonSet @fluid={{true}} as |SetButton|>
            <SetButton>Save</SetButton>
            <SetButton
              @kind="ghost"
              @hasIconOnly={{true}}
              @iconDescription="Help"
              @renderIcon={{Help}}
            />
          </ButtonSet>
        </div>
      </template>,
    );
    (find('#container') as HTMLElement).style.inlineSize = '1000px';
    await waitForAnimationFrame();
    await settled();

    const [first, last] = find('.cds--btn-set__fluid-inner')!.children;

    assert.dom('.cds--btn--ghost', first).exists('the tooltip moved first');
    assert.dom(last).hasText('Save');
  });

  test('a fluid set keeps its other buttons when a moved icon-only button goes', async function (assert) {
    const shown = tracked(true);

    await render(
      <template>
        <div id="container">
          <ButtonSet @fluid={{true}} as |SetButton|>
            {{#if shown.value}}
              <SetButton
                @hasIconOnly={{true}}
                @iconDescription="Help"
                @renderIcon={{Help}}
              />
            {{/if}}
            <SetButton @kind="ghost">Cancel</SetButton>
          </ButtonSet>
        </div>
      </template>,
    );
    (find('#container') as HTMLElement).style.inlineSize = '1000px';
    await waitForAnimationFrame();
    await settled();

    const inner = find('.cds--btn-set__fluid-inner')!;

    assert.dom('.cds--btn--primary', inner.lastElementChild).exists();

    shown.value = false;
    await settled();

    assert.strictEqual(inner.children.length, 1);
    assert.dom(inner.firstElementChild).hasText('Cancel');
  });

  test('a fluid set in a shadow root gives focus back to the button it moves', async function (assert) {
    const showHelp = tracked(false);
    const host = document.createElement('div');

    document.body.append(host);
    const root = host.attachShadow({ mode: 'open' });

    try {
      await render(
        <template>
          {{#in-element root insertBefore=null}}
            <ButtonSet @fluid={{true}} as |SetButton|>
              <SetButton class="save">Save</SetButton>
              {{#if showHelp.value}}
                <SetButton @kind="ghost">Help</SetButton>
              {{/if}}
            </ButtonSet>
          {{/in-element}}
        </template>,
      );
      const save = root.querySelector<HTMLElement>('.save')!;

      save.focus();

      showHelp.value = true;
      await settled();
      assert.deepEqual(
        [...root.querySelectorAll('.cds--btn')].map((button) =>
          button.textContent?.trim(),
        ),
        ['Help', 'Save'],
      );
      assert.strictEqual(root.activeElement, save);
    } finally {
      host.remove();
    }
  });

  test('a set that is not fluid keeps its buttons in the order they are written', async function (assert) {
    await render(
      <template>
        <ButtonSet as |SetButton|>
          <SetButton>Primary</SetButton>
          <SetButton @kind="ghost">Ghost</SetButton>
        </ButtonSet>
      </template>,
    );

    assert.deepEqual(
      findAll('.cds--btn-set > .cds--btn').map((button) =>
        button.textContent?.trim(),
      ),
      ['Primary', 'Ghost'],
    );
  });
});
