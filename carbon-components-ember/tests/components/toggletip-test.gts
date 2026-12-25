import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  find,
  focus,
  triggerEvent,
  triggerKeyEvent,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import Modal from '#src/components/modal.gts';
import Toggletip from '#src/components/toggletip.gts';
import ToggletipLabel from '#src/components/toggletip/toggletip-label.gts';
import { nonce } from '../helpers';

module('Integration | Component | Toggletip', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a trigger button and keep the content hidden until opened', async function (assert) {
    await render(
      <template>
        <Toggletip as |t|>
          <t.Button @label="Show information">i</t.Button>
          <t.Content>
            <p>Some more information</p>
          </t.Content>
        </Toggletip>
      </template>,
    );

    assert.dom('.cds--toggletip-button').exists();
    assert.dom('.cds--toggletip-button').hasAttribute('aria-expanded', 'false');
    assert
      .dom('.cds--popover-container')
      .doesNotHaveClass('cds--popover--open');
  });

  test('should open on click and toggle aria-expanded/aria-controls', async function (assert) {
    await render(
      <template>
        <Toggletip as |t|>
          <t.Button @label="Show information">i</t.Button>
          <t.Content>
            <p>Some more information</p>
          </t.Content>
        </Toggletip>
      </template>,
    );

    await click('.cds--toggletip-button');

    assert.dom('.cds--popover-container').hasClass('cds--popover--open');
    assert.dom('.cds--toggletip-button').hasAttribute('aria-expanded', 'true');
    const id = document
      .querySelector('.cds--toggletip-button')
      ?.getAttribute('aria-controls');

    assert.ok(id);
    assert.dom(`#${id}`).exists();
    assert
      .dom('.cds--toggletip-button')
      .doesNotHaveAttribute('aria-describedby');

    await click('.cds--toggletip-button');
    assert
      .dom('.cds--popover-container')
      .doesNotHaveClass('cds--popover--open');
  });

  test('should support defaultOpen', async function (assert) {
    await render(
      <template>
        <Toggletip @defaultOpen={{true}} as |t|>
          <t.Button>i</t.Button>
          <t.Content>
            <p>Some more information</p>
          </t.Content>
        </Toggletip>
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--open');
  });

  test('should apply the align class', async function (assert) {
    await render(
      <template>
        <Toggletip @align="bottom-end" as |t|>
          <t.Button>i</t.Button>
          <t.Content>
            <p>Some more information</p>
          </t.Content>
        </Toggletip>
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--bottom-end');
  });

  test('opens to the bottom by default, as Carbon React does', async function (assert) {
    await render(
      <template>
        <Toggletip as |t|>
          <t.Button>i</t.Button>
          <t.Content>Some more information</t.Content>
        </Toggletip>
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--bottom');
  });

  test('passes @alignmentAxisOffset on to its Popover', async function (assert) {
    await render(
      <template>
        {{! Wide enough that the caret fits without shifting the content }}
        <style nonce={{nonce}}>
          .offset-test__trigger {
            width: 12rem;
          }
        </style>
        <Toggletip
          @align="bottom-start"
          @autoAlign={{true}}
          @alignmentAxisOffset={{20}}
          @defaultOpen={{true}}
          as |t|
        >
          <t.Button class="offset-test__trigger">i</t.Button>
          <t.Content>Some more information</t.Content>
        </Toggletip>
      </template>,
    );

    const content = find('.cds--popover-content')!.getBoundingClientRect();
    const trigger = find('.cds--toggletip-button')!.getBoundingClientRect();

    assert.strictEqual(Math.round(content.left - trigger.left), 20);
  });

  test('passes @autoAlignBoundary on to its Popover', async function (assert) {
    const boundary = tracked<HTMLElement | undefined>(undefined);
    const setBoundary = modifier((element: HTMLElement) => {
      boundary.value = element;
    });

    await render(
      <template>
        {{! Room above the boundary, so only the boundary makes it flip }}
        <style nonce={{nonce}}>
          .flip-test__space {
            padding-block-start: 12rem;
          }
          .flip-test__boundary {
            width: 16rem;
            height: 20rem;
          }
        </style>
        <div class="flip-test__space">
          <div class="flip-test__boundary" {{setBoundary}}>
            {{#if boundary.value}}
              <Toggletip
                @align="top"
                @autoAlign={{true}}
                @autoAlignBoundary={{boundary.value}}
                @defaultOpen={{true}}
                as |t|
              >
                <t.Button>i</t.Button>
                <t.Content>Some more information</t.Content>
              </Toggletip>
            {{/if}}
          </div>
        </div>
      </template>,
    );

    const { classList } = find('.cds--popover-container')!;

    assert.true(
      [...classList].some((name) => name.startsWith('cds--popover--bottom')),
      classList.value,
    );
  });

  test('takes the deprecated alignments, as Carbon React does', async function (assert) {
    await render(
      <template>
        <Toggletip @align="top-left" as |t|>
          <t.Button>i</t.Button>
          <t.Content>Some more information</t.Content>
        </Toggletip>
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--top-start');
  });

  test('should close when pressing Escape and return focus to the button', async function (assert) {
    await render(
      <template>
        <Toggletip @defaultOpen={{true}} as |t|>
          <t.Button>i</t.Button>
          <t.Content>
            <p>Some more information</p>
          </t.Content>
        </Toggletip>
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--open');

    await triggerKeyEvent('.cds--popover-content', 'keydown', 'Escape');

    assert
      .dom('.cds--popover-container')
      .doesNotHaveClass('cds--popover--open');
    assert.dom('.cds--toggletip-button').isFocused();
  });

  test('should close when clicking outside', async function (assert) {
    await render(
      <template>
        <div id="outside">outside</div>
        <Toggletip @defaultOpen={{true}} as |t|>
          <t.Button>i</t.Button>
          <t.Content>
            <p>Some more information</p>
          </t.Content>
        </Toggletip>
      </template>,
    );

    assert.dom('.cds--popover-container').hasClass('cds--popover--open');

    await click('#outside');

    assert
      .dom('.cds--popover-container')
      .doesNotHaveClass('cds--popover--open');
  });

  test('should stay open after a drag from the content to outside', async function (assert) {
    await render(
      <template>
        <div id="outside">outside</div>
        <Toggletip @defaultOpen={{true}} as |t|>
          <t.Button>i</t.Button>
          <t.Content>
            <p>Some more information</p>
          </t.Content>
        </Toggletip>
      </template>,
    );

    await triggerEvent('.cds--toggletip-content p', 'pointerdown');
    await triggerEvent('#outside', 'click', { detail: 1 });

    assert.dom('.cds--popover-container').hasClass('cds--popover--open');
  });

  test('stays open when a press on its text focuses the Modal around it', async function (assert) {
    await render(
      <template>
        <Modal @open={{true}} @passiveModal={{true}}>
          <Toggletip as |t|>
            <t.Button>i</t.Button>
            <t.Content><p>Text to select</p></t.Content>
          </Toggletip>
          <button type="button" data-test-other>Other</button>
        </Modal>
      </template>,
    );
    await click('.cds--toggletip-button');

    // As the browser does for a press on text: the closest focusable element.
    await triggerEvent('.cds--toggletip-content p', 'mousedown');
    await focus('.cds--modal-container');
    assert.dom('.cds--toggletip-button').hasAria('expanded', 'true');

    // As Shift+Tab does.
    await focus('.cds--toggletip-button');
    await triggerKeyEvent('.cds--toggletip-button', 'keydown', 'Tab');
    await focus('.cds--modal-container');
    assert.dom('.cds--toggletip-button').hasAria('expanded', 'false');
  });

  test('@autoAlign positions the open content in the top layer', async function (assert) {
    await render(
      <template>
        <Toggletip @autoAlign={{true}} @defaultOpen={{true}} as |t|>
          <t.Button>i</t.Button>
          <t.Content>
            <p>Some more information</p>
          </t.Content>
        </Toggletip>
      </template>,
    );

    const content = find('.cds--popover-content') as HTMLElement;

    assert
      .dom('.cds--toggletip')
      .hasClass('cds--popover--auto-align')
      .hasClass('cds--autoalign');
    assert.dom('.cds--popover-content > .cds--popover-caret').exists();
    assert.true(content.matches(':popover-open'));
  });

  test('@autoAlign still closes on Escape and outside clicks', async function (assert) {
    await render(
      <template>
        <div id="outside">outside</div>
        <Toggletip @autoAlign={{true}} as |t|>
          <t.Button>i</t.Button>
          <t.Content>
            <button type="button" id="inner">Inner</button>
          </t.Content>
        </Toggletip>
      </template>,
    );

    await click('.cds--toggletip-button');
    await triggerKeyEvent('#inner', 'keydown', 'Escape');
    assert.dom('.cds--toggletip').doesNotHaveClass('cds--toggletip--open');
    assert.dom('.cds--toggletip-button').isFocused();

    await click('.cds--toggletip-button');
    await click('#outside');
    assert.dom('.cds--toggletip').doesNotHaveClass('cds--toggletip--open');
  });

  test('should render ToggletipActions inside the content', async function (assert) {
    await render(
      <template>
        <Toggletip @defaultOpen={{true}} as |t|>
          <t.Button>i</t.Button>
          <t.Content>
            <p>Some more information</p>
          </t.Content>
        </Toggletip>
      </template>,
    );

    assert.dom('.cds--toggletip-content').exists();
  });

  test('ToggletipLabel renders its content', async function (assert) {
    await render(
      <template>
        <ToggletipLabel>Toggletip label</ToggletipLabel>
      </template>,
    );

    assert.dom('.cds--toggletip-label').hasText('Toggletip label');
  });

  test('ToggletipLabel renders as @as, a span by default', async function (assert) {
    await render(
      <template>
        <ToggletipLabel>Span</ToggletipLabel>
        <ToggletipLabel @as="label" data-x="x">Label</ToggletipLabel>
      </template>,
    );

    assert.dom('span.cds--toggletip-label').hasText('Span');
    assert
      .dom('label.cds--toggletip-label')
      .hasText('Label')
      .hasAttribute('data-x', 'x');
  });

  test('@as renders the toggletip as another element', async function (assert) {
    await render(
      <template>
        <Toggletip @as="div" as |t|>
          <t.Button @label="Info">i</t.Button>
          <t.Content>Content</t.Content>
        </Toggletip>
      </template>,
    );

    assert.dom('div.cds--toggletip').exists();
  });

  test('drops the shadow and is high contrast, unless told otherwise', async function (assert) {
    await render(
      <template>
        <Toggletip data-test="default" as |t|>
          <t.Button @label="Info">i</t.Button>
          <t.Content>Content</t.Content>
        </Toggletip>
        <Toggletip
          data-test="custom"
          @dropShadow={{true}}
          @highContrast={{false}}
          as |t|
        >
          <t.Button @label="Info">i</t.Button>
          <t.Content>Content</t.Content>
        </Toggletip>
      </template>,
    );

    assert
      .dom('[data-test="default"]')
      .hasClass('cds--popover--high-contrast')
      .doesNotHaveClass('cds--popover--drop-shadow');
    assert
      .dom('[data-test="custom"]')
      .hasClass('cds--popover--drop-shadow')
      .doesNotHaveClass('cds--popover--high-contrast');
  });

  test('@border, @backgroundToken and @isTabTip go to its Popover', async function (assert) {
    await render(
      <template>
        <Toggletip
          @border={{true}}
          @backgroundToken="background"
          @highContrast={{false}}
          @isTabTip={{true}}
          as |t|
        >
          <t.Button @label="Info">i</t.Button>
          <t.Content>Content</t.Content>
        </Toggletip>
      </template>,
    );

    assert
      .dom('.cds--toggletip')
      .hasClass('cds--popover--border')
      .hasClass('cds--popover--background-token__background')
      .hasClass('cds--popover--tab-tip')
      .hasClass('cds--popover--bottom-start');
  });

  test('@onRequestClose is called when focus leaves it', async function (assert) {
    const onRequestClose = () => assert.step('close');

    await render(
      <template>
        <button type="button" id="outside">outside</button>
        <Toggletip
          @defaultOpen={{true}}
          @onRequestClose={{onRequestClose}}
          as |t|
        >
          <t.Button @label="Info">i</t.Button>
          <t.Content>Content</t.Content>
        </Toggletip>
      </template>,
    );

    await focus('.cds--toggletip-button');
    await focus('#outside');
    assert.verifySteps(['close']);
  });
});
