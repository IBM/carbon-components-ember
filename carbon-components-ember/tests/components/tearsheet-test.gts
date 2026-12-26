import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  find,
  findAll,
  focus,
  render,
  rerender,
  settled,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
} from '@ember/test-helpers';
import { trackedObject } from '@ember/reactive/collections';
import AILabel from '#src/components/ai-label.gts';
import Button from '#src/components/button.gts';
import StackProvider from '#src/components/tearsheet/stack-provider.gts';
import Tearsheet from '#src/components/tearsheet.gts';
import Launch from '#src/components/icons/launch.ts';
import { waitForAnimationFrame } from '../helpers';

import type { RenderingTestContext } from '@ember/test-helpers';

const ROOT = 'dialog.cds--tearsheet';
const LINES = Array.from({ length: 120 }, (_, i) => i);
const ACTIONS = [1, 2, 3, 4, 5, 6, 7, 8];
const TITLES = ['First', 'Second'];
const FOOTER = [
  { kind: 'ghost' as const, label: 'Cancel' },
  { kind: 'primary' as const, label: 'Submit' },
];

const MENU_BUTTON = '.cds--tearsheet__header-actions-menuButton';
const HIDDEN_MENU_BUTTON = 'cds--tearsheet__header-actions-menuButton--hidden';

const root = () => find(ROOT) as HTMLDialogElement;
const menuButtonShown = () =>
  find(MENU_BUTTON)?.classList.contains(HIDDEN_MENU_BUTTON) === false;

// A click on the overlay, around the tearsheet's box.
function clickOutside() {
  root().dispatchEvent(new PointerEvent('pointerdown', { bubbles: true }));
  root().dispatchEvent(
    new MouseEvent('click', { bubbles: true, cancelable: true, detail: 1 }),
  );

  return settled();
}

// What the browser fires on Escape: no synthetic keydown triggers it.
function cancel() {
  root().dispatchEvent(new Event('cancel', { cancelable: true }));

  return settled();
}

module('Integration | Component | Tearsheet', function (hooks) {
  setupRenderingTest(hooks);

  module('opening and closing', function () {
    test('renders its parts in a dialog, wide by default', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}} class="custom-class">
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent
                  @label="Label"
                  @title="Title"
                  @description="Description"
                />
              </Header>
            </:header>
            <:body as |Body|>
              <Body as |MainContent SummaryContent|>
                <MainContent>Main</MainContent>
                <SummaryContent>Summary</SummaryContent>
              </Body>
            </:body>
            <:footer as |Footer|><Footer @actions={{FOOTER}} /></:footer>
          </Tearsheet>
        </template>,
      );

      assert.true(root().open, 'the dialog is open');
      assert.dom(root()).hasClass('cds--tearsheet--wide');
      assert.dom(root()).hasClass('custom-class');
      assert.dom('.cds--tearsheet__header-label').hasText('Label');
      assert.dom('.cds--tearsheet__content__title').hasText('Title');
      assert.dom('.cds--tearsheet__header-description').hasText('Description');
      assert.dom('.cds--tearsheet__main-content').hasText('Main');
      assert.dom('.cds--tearsheet__summary-content').hasText('Summary');
      assert.dom('.cds--tearsheet__footer button').exists({ count: 2 });
    });

    test('names the dialog by its title, or by @ariaLabel', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent @title="Title" />
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      const titleId = find('.cds--tearsheet__header-title')?.id;

      assert.ok(titleId, 'the title has an id');
      assert
        .dom('.cds--tearsheet__header-title')
        .hasAttribute('id', root().getAttribute('aria-labelledby') as string);

      await render(
        <template>
          <Tearsheet @open={{true}} @ariaLabel="Customer data" />
        </template>,
      );

      assert.dom(root()).hasAttribute('aria-label', 'Customer data');
    });

    test('asks to close from the close button and Escape, and stays open until @open is false', async function (assert) {
      const state = trackedObject({ open: true });
      const closes: string[] = [];

      const onClose = (event: Event) => {
        closes.push(event.type);
      };

      await render(
        <template>
          <Tearsheet @open={{state.open}} @onClose={{onClose}}>
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent @title="Title" />
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      await click('.cds--tearsheet__close-button button');
      assert.strictEqual(closes.length, 1, 'the close button asks to close');
      assert.true(root().open, 'it stays open: @open decides');

      await cancel();
      assert.strictEqual(closes.length, 2, 'Escape asks to close');
      assert.dom(ROOT).exists('it stays open');

      state.open = false;
      await settled();
      assert.dom(ROOT).doesNotExist('@open false removes it');
    });

    test('a click outside asks to close, unless @preventCloseOnClickOutside', async function (assert) {
      const state = trackedObject({ prevent: false });
      const closes: string[] = [];

      const onClose = (event: Event) => {
        closes.push(event.type);
      };

      await render(
        <template>
          <Tearsheet
            @open={{true}}
            @onClose={{onClose}}
            @preventCloseOnClickOutside={{state.prevent}}
          >
            <:footer as |Footer|><Footer @actions={{FOOTER}} /></:footer>
          </Tearsheet>
        </template>,
      );

      await clickOutside();
      assert.deepEqual(closes, ['click'], 'with a footer too');

      state.prevent = true;
      await settled();
      await clickOutside();
      assert.deepEqual(
        closes,
        ['click'],
        'not with @preventCloseOnClickOutside',
      );
    });

    test('@keepMounted leaves it in the page while it is closed', async function (assert) {
      const state = trackedObject({ open: false });

      await render(
        <template>
          <Tearsheet @open={{state.open}} @keepMounted={{true}} />
        </template>,
      );

      assert.dom(ROOT).exists();
      assert.dom(ROOT).hasClass('cds--tearsheet--keep-mounted');
      assert.false(root().open, 'closed');

      state.open = true;
      await settled();
      assert.true(root().open, 'open');

      state.open = false;
      await rerender();
      assert.false(root().open, 'closed at once');
      assert.dom(ROOT).doesNotHaveAttribute('data-tearsheet-exiting');

      await settled();
      assert.dom(ROOT).exists('and still there');
    });

    test('stays through its exit animation, and focus goes back once it goes', async function (assert) {
      const state = trackedObject({ open: false });

      await render(
        <template>
          <button type="button">Open</button>
          <Tearsheet @open={{state.open}}>
            <:body as |Body|><Body as |MainContent|>
                <MainContent><button type="button">Inside</button></MainContent>
              </Body></:body>
          </Tearsheet>
        </template>,
      );

      await focus('button');
      state.open = true;
      await settled();

      assert.dom(ROOT).doesNotHaveAttribute('data-tearsheet-exiting');
      assert.dom('dialog button').isFocused();

      state.open = false;
      await rerender();

      assert.true(root().open, 'it stays open as it leaves');
      assert.dom(ROOT).hasAttribute('data-tearsheet-exiting', 'true');
      assert.deepEqual(
        root()
          .getAnimations({ subtree: true })
          .map((animation) => (animation as CSSAnimation).animationName)
          .filter((name) => name?.endsWith('__exit'))
          .sort(),
        [
          'cds--tearsheet--presence-tearsheet--container__exit',
          'cds--tearsheet--presence-tearsheet__exit',
        ],
        "it plays Carbon's exit animations",
      );

      await settled();

      assert.dom(ROOT).doesNotExist('it goes once they end');
      assert.dom('button').isFocused();
    });

    test('opening it again as it leaves keeps it', async function (assert) {
      const state = trackedObject({ open: true });

      await render(<template><Tearsheet @open={{state.open}} /></template>);

      const element = root();

      state.open = false;
      await rerender();
      assert.dom(ROOT).hasAttribute('data-tearsheet-exiting');

      state.open = true;
      await settled();

      assert.strictEqual(root(), element);
      assert.true(element.open);
      assert.dom(ROOT).doesNotHaveAttribute('data-tearsheet-exiting');

      state.open = false;
      await rerender();
      assert
        .dom(ROOT)
        .hasAttribute(
          'data-tearsheet-exiting',
          'true',
          'the next close plays its exit',
        );

      await settled();
      assert.dom(ROOT).doesNotExist();
    });

    test('renders nothing while closed, without @keepMounted', async function (assert) {
      await render(<template><Tearsheet @open={{false}} /></template>);

      assert.dom(ROOT).doesNotExist();
    });

    test('@selectorPrimaryFocus focuses what it matches', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}} @selectorPrimaryFocus="[data-test-focus]">
            <:body as |Body|>
              <Body as |MainContent|>
                <MainContent><button
                    type="button"
                    data-test-focus
                  >Focus</button></MainContent>
              </Body>
            </:body>
          </Tearsheet>
        </template>,
      );

      await waitUntil(() =>
        document.activeElement?.matches('[data-test-focus]'),
      );
      assert.dom('[data-test-focus]').isFocused();
    });
  });

  module('variants', function () {
    test('a narrow tearsheet has the narrow class and its summary and influencer are side panels', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}} @variant="narrow">
            <:influencer as |Influencer|>
              <Influencer @influencerPanelOpen={{true}}>Influencer</Influencer>
            </:influencer>
            <:body as |Body|>
              <Body as |MainContent SummaryContent|>
                <MainContent>Main</MainContent>
                <SummaryContent
                  @summaryPanelOpen={{true}}
                >Summary</SummaryContent>
              </Body>
            </:body>
            <:footer as |Footer|><Footer @actions={{FOOTER}} /></:footer>
          </Tearsheet>
        </template>,
      );

      assert.dom(root()).hasClass('cds--tearsheet--narrow');
      assert.dom(root()).doesNotHaveClass('cds--tearsheet--wide');
      assert.dom('.cds--tearsheet__summary-content').doesNotExist();
      await waitUntil(() => find('.cds--tearsheet__side-panel'));
      assert.dom('.cds--tearsheet__side-panel').exists({ count: 2 });
      assert
        .dom('.cds--tearsheet__body-layout')
        .doesNotHaveClass('cds--tearsheet__body-layout--has-influencer');
      assert
        .dom('.cds--tearsheet__footer .cds--btn--xl')
        .exists({ count: 2 }, 'the footer buttons are xl');
    });

    test('a wide tearsheet shows its influencer and summary beside the main content', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:influencer as |Influencer|><Influencer
              >Influencer</Influencer></:influencer>
            <:body as |Body|>
              <Body as |MainContent SummaryContent|>
                <MainContent>Main</MainContent>
                <SummaryContent>Summary</SummaryContent>
              </Body>
            </:body>
            <:footer as |Footer|><Footer @actions={{FOOTER}} /></:footer>
          </Tearsheet>
        </template>,
      );

      assert
        .dom('.cds--tearsheet__body-layout')
        .hasClass('cds--tearsheet__body-layout--has-influencer');
      assert.dom('.cds--tearsheet__influencer').hasText('Influencer');
      assert.dom('.cds--tearsheet__summary-content').hasText('Summary');
      assert
        .dom('.cds--tearsheet__footer .cds--btn--2xl')
        .exists({ count: 2 }, 'the footer buttons are 2xl');
    });

    test('@buttonSize sets the size of the footer buttons', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:footer as |Footer|>
              <Footer @actions={{FOOTER}} @buttonSize="lg" />
            </:footer>
          </Tearsheet>
        </template>,
      );

      assert.dom('.cds--tearsheet__footer .cds--btn--lg').exists({ count: 2 });
    });
  });

  module('named blocks', function () {
    test('HeaderContent renders its blocks', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent @title="Title">
                  <:label>Block label</:label>
                  <:description>Block description</:description>
                  <:titleStart>Start</:titleStart>
                  <:titleEnd>End</:titleEnd>
                  <:default>Extra</:default>
                </HeaderContent>
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      assert.dom('.cds--tearsheet__header-label').hasText('Block label');
      assert
        .dom('.cds--tearsheet__header-description')
        .hasText('Block description');
      assert.dom('.cds--tearsheet__title-start').hasText('Start');
      assert.dom('.cds--tearsheet__title-end').hasText('End');
      assert.dom('.cds--tearsheet__header-content--extra').hasText('Extra');
    });

    test('the title block replaces @title', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent>
                  <:title>Block title</:title>
                </HeaderContent>
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      assert.dom('.cds--tearsheet__content__title').hasText('Block title');
    });

    test('@hideCloseButton hides the close button', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header @hideCloseButton={{true}} as |HeaderContent|>
                <HeaderContent @title="Title" />
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      assert.dom('.cds--tearsheet__close-button').doesNotExist();
      assert
        .dom('.cds--tearsheet__header')
        .doesNotHaveClass('cds--tearsheet__header--with-close-icon');
    });

    test('the decorator block yields an AILabel and marks the tearsheet', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent @title="Title">
                  <:decorator as |AILabel|>
                    <AILabel as |AI|><AI.Content
                      >Explained</AI.Content></AILabel>
                  </:decorator>
                </HeaderContent>
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      assert.dom('.cds--tearsheet__decorator .cds--ai-label').exists();
      assert.dom(root()).hasClass('cds--tearsheet--has-ai-label');
    });

    test('another decorator marks it as having one', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent @title="Title">
                  <:decorator><span
                      data-test-decorator
                    >Other</span></:decorator>
                </HeaderContent>
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      assert.dom('[data-test-decorator]').exists();
      assert.dom(root()).hasClass('cds--tearsheet--has-decorator');
      assert.dom(root()).doesNotHaveClass('cds--tearsheet--has-ai-label');
    });

    test('a header content that replaces another in one render keeps its decorator', async function (assert) {
      const state = trackedObject({ second: false });

      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent|>
                {{#if state.second}}
                  <HeaderContent @title="Second">
                    <:decorator as |AILabel|>
                      <AILabel as |AI|><AI.Content>B</AI.Content></AILabel>
                    </:decorator>
                  </HeaderContent>
                {{else}}
                  <HeaderContent @title="First">
                    <:decorator as |AILabel|>
                      <AILabel as |AI|><AI.Content>A</AI.Content></AILabel>
                    </:decorator>
                  </HeaderContent>
                {{/if}}
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      assert.dom(ROOT).hasClass('cds--tearsheet--has-ai-label');

      state.second = true;
      await settled();

      assert.dom(ROOT).hasClass('cds--tearsheet--has-ai-label');
    });

    test('the navigation bar yields its content and a scroller', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent NavigationBar|>
                <HeaderContent @title="Title" />
                <NavigationBar>
                  <:default><p data-test-nav>Tabs</p></:default>
                  <:scroller as |ScrollButton|>
                    <ScrollButton data-test-scroll />
                  </:scroller>
                </NavigationBar>
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      assert.dom('[data-test-nav]').exists();
      assert
        .dom('[data-test-scroll]')
        .hasAttribute('aria-label', 'Collapse header');
    });

    test('the footer block replaces the actions, and an action calls its onClick', async function (assert) {
      const clicks: string[] = [];
      const actions = [
        {
          kind: 'primary' as const,
          label: 'Save',
          onClick: () => clicks.push('save'),
        },
      ];

      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:footer as |Footer|><Footer @actions={{actions}} /></:footer>
          </Tearsheet>
        </template>,
      );

      await click('.cds--tearsheet__footer button');
      assert.deepEqual(clicks, ['save']);

      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:footer as |Footer|>
              <Footer><Button data-test-custom>Custom</Button></Footer>
            </:footer>
          </Tearsheet>
        </template>,
      );

      assert.dom('.cds--tearsheet__footer [data-test-custom]').exists();
    });

    test("an action takes Button's @href and @renderIcon, and its attributes' class, as Carbon React's do", async function (assert) {
      const actions = [
        {
          kind: 'ghost' as const,
          label: 'Docs',
          href: '#docs',
          renderIcon: Launch,
        },
        {
          label: 'Save',
          className: 'own',
          attributes: { class: 'extra', 'data-test-save': '' },
        },
      ];

      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:footer as |Footer|><Footer @actions={{actions}} /></:footer>
          </Tearsheet>
        </template>,
      );

      assert
        .dom('.cds--tearsheet__footer a.cds--btn')
        .hasAttribute('href', '#docs')
        .hasText('Docs');
      assert.dom('.cds--tearsheet__footer a.cds--btn svg').exists();
      assert.dom('[data-test-save]').hasClass('own').hasClass('extra');
    });

    test('the header actions that do not fit move into a menu', async function (assert) {
      const clicks: number[] = [];
      const record = (number: number) => clicks.push(number);

      await render(
        <template>
          <Tearsheet @open={{true}} @variant="narrow">
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent @title="Title">
                  <:headerActions as |HeaderActions|>
                    <HeaderActions as |HeaderActionItem|>
                      {{#each ACTIONS as |number|}}
                        <HeaderActionItem
                          @overflowItemLabel="Action {{number}}"
                        >
                          <Button
                            @kind="tertiary"
                            @size="sm"
                            data-test-action={{number}}
                            {{on "click" (fn record number)}}
                          >Action {{number}}</Button>
                        </HeaderActionItem>
                      {{/each}}
                    </HeaderActions>
                  </:headerActions>
                </HeaderContent>
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      await waitUntil(menuButtonShown);
      await click(`${MENU_BUTTON} button`);

      const items = findAll('.cds--menu-item');

      assert.true(
        items.length > 0,
        'the menu lists the actions that are hidden',
      );

      const last = items[items.length - 1] as HTMLElement;

      assert.dom(last).hasText('Action 8');
      await click(last);
      assert.deepEqual(clicks, [8], "choosing one clicks the action's button");
    });

    test('actions that fit again leave the menu', async function (assert) {
      const state = trackedObject({ actions: ACTIONS });

      await render(
        <template>
          <Tearsheet @open={{true}} @variant="narrow">
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent @title="Title">
                  <:headerActions as |HeaderActions|>
                    <HeaderActions as |HeaderActionItem|>
                      {{#each state.actions as |number|}}
                        <HeaderActionItem
                          @overflowItemLabel="Action {{number}}"
                        >
                          <Button @kind="tertiary" @size="sm">Action
                            {{number}}</Button>
                        </HeaderActionItem>
                      {{/each}}
                    </HeaderActions>
                  </:headerActions>
                </HeaderContent>
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      await waitUntil(menuButtonShown);

      const gridWidth = () =>
        root().style.getPropertyValue('--tearsheet-header-title-grid-width');

      assert.notStrictEqual(gridWidth(), '', "the title's grid makes room");

      // The last action, which was in the menu, fits on its own.
      state.actions = [8];
      await settled();
      await waitForAnimationFrame();

      assert.dom(MENU_BUTTON).hasClass(HIDDEN_MENU_BUTTON);
      // Which gives Carbon's default.
      assert.strictEqual(gridWidth(), 'initial', 'and gives it back');
    });

    test('the menu lists the hidden actions in the order they are in', async function (assert) {
      const state = trackedObject({ actions: ACTIONS });

      await render(
        <template>
          <Tearsheet @open={{true}} @variant="narrow">
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent @title="Title">
                  <:headerActions as |HeaderActions|>
                    <HeaderActions as |HeaderActionItem|>
                      {{#each state.actions as |number|}}
                        <HeaderActionItem
                          @overflowItemLabel="Action {{number}}"
                        >
                          <Button @kind="tertiary" @size="sm">Action
                            {{number}}</Button>
                        </HeaderActionItem>
                      {{/each}}
                    </HeaderActions>
                  </:headerActions>
                </HeaderContent>
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      await waitUntil(menuButtonShown);

      // Added before the last action, it registers after it.
      state.actions = [...ACTIONS.slice(0, -1), 9, 8];
      await settled();
      await waitForAnimationFrame();
      await settled();
      await click(`${MENU_BUTTON} button`);

      const labels = findAll('.cds--menu-item').map((item) =>
        item.textContent.trim(),
      );

      assert.deepEqual(labels.slice(-2), ['Action 9', 'Action 8']);
    });
  });

  module('collapsing the header', function () {
    async function renderTall(collapses: boolean[]) {
      const onHeaderCollapse = (collapsed: boolean) =>
        collapses.push(collapsed);

      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header @onHeaderCollapse={{onHeaderCollapse}} as |HeaderContent|>
                <HeaderContent @title="Title" @description="Description" />
              </Header>
            </:header>
            <:body as |Body|>
              <Body as |MainContent|>
                <MainContent data-test-main>
                  {{#each LINES as |line|}}<p>Line {{line}}</p>{{/each}}
                </MainContent>
              </Body>
            </:body>
          </Tearsheet>
        </template>,
      );
    }

    test('scrolling down collapses it and scrolling back up expands it', async function (this: RenderingTestContext, assert) {
      const collapses: boolean[] = [];

      await renderTall(collapses);
      assert
        .dom('.cds--tearsheet__header')
        .doesNotHaveClass('cds--tearsheet__header-collapsed');

      // One flick of the wheel is many events.
      await triggerEvent('[data-test-main]', 'wheel', { deltaY: 100 });
      await triggerEvent('[data-test-main]', 'wheel', { deltaY: 100 });
      assert
        .dom('.cds--tearsheet__header')
        .hasClass('cds--tearsheet__header-collapsed');

      await triggerEvent('[data-test-main]', 'wheel', { deltaY: -100 });
      await triggerEvent('[data-test-main]', 'wheel', { deltaY: -100 });
      assert
        .dom('.cds--tearsheet__header')
        .doesNotHaveClass('cds--tearsheet__header-collapsed');
      assert.deepEqual(
        collapses,
        [false, true, false],
        '@onHeaderCollapse follows it',
      );
    });

    test('dragging up collapses it and dragging back down expands it', async function (assert) {
      await renderTall([]);

      await triggerEvent('[data-test-main]', 'pointerdown', { clientY: 300 });
      await triggerEvent('[data-test-main]', 'pointermove', { clientY: 280 });
      assert
        .dom('.cds--tearsheet__header')
        .hasClass('cds--tearsheet__header-collapsed');

      await triggerEvent('[data-test-main]', 'pointermove', { clientY: 320 });
      await triggerEvent('[data-test-main]', 'pointerup');
      assert
        .dom('.cds--tearsheet__header')
        .doesNotHaveClass('cds--tearsheet__header-collapsed');
    });

    test('a press that ends outside it, or is cancelled, stops the drag', async function (assert) {
      await renderTall([]);

      for (const end of ['pointerup', 'pointercancel']) {
        await triggerEvent('[data-test-main]', 'pointerdown', { clientY: 300 });
        await triggerEvent(document.body, end);
        await triggerEvent('[data-test-main]', 'pointermove', { clientY: 200 });
        assert
          .dom('.cds--tearsheet__header')
          .doesNotHaveClass('cds--tearsheet__header-collapsed', end);
      }
    });

    test('it opens again expanded', async function (assert) {
      const state = trackedObject({ open: true });

      await render(
        <template>
          <Tearsheet @open={{state.open}}>
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent @title="Title" @description="Description" />
              </Header>
            </:header>
            <:body as |Body|>
              <Body as |MainContent|>
                <MainContent data-test-main>
                  {{#each LINES as |line|}}<p>Line {{line}}</p>{{/each}}
                </MainContent>
              </Body>
            </:body>
          </Tearsheet>
        </template>,
      );

      await triggerEvent('[data-test-main]', 'wheel', { deltaY: 100 });
      assert
        .dom('.cds--tearsheet__header')
        .hasClass('cds--tearsheet__header-collapsed');

      state.open = false;
      await settled();
      state.open = true;
      await settled();

      assert
        .dom('.cds--tearsheet__header')
        .doesNotHaveClass('cds--tearsheet__header-collapsed');
    });

    test('content that fits does not collapse it', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent|><HeaderContent
                  @title="Title"
                /></Header>
            </:header>
            <:body as |Body|>
              <Body as |MainContent|>
                <MainContent data-test-main>Short</MainContent>
              </Body>
            </:body>
          </Tearsheet>
        </template>,
      );

      await triggerEvent('[data-test-main]', 'wheel', { deltaY: 100 });
      assert
        .dom('.cds--tearsheet__header')
        .doesNotHaveClass('cds--tearsheet__header-collapsed');
    });

    test('the scroll button collapses and expands it', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent NavigationBar|>
                <HeaderContent @title="Title" />
                <NavigationBar>
                  <:default>Tabs</:default>
                  <:scroller as |ScrollButton|>
                    <ScrollButton data-test-scroll />
                  </:scroller>
                </NavigationBar>
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      await click('[data-test-scroll]');
      assert
        .dom('.cds--tearsheet__header')
        .hasClass('cds--tearsheet__header-collapsed');
      assert
        .dom('[data-test-scroll]')
        .hasAttribute('aria-label', 'Expand header');

      await click('[data-test-scroll]');
      assert
        .dom('.cds--tearsheet__header')
        .doesNotHaveClass('cds--tearsheet__header-collapsed');
      assert
        .dom('[data-test-scroll]')
        .hasAttribute('aria-label', 'Collapse header');
    });

    test('@disableHeaderCollapse keeps it', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header @disableHeaderCollapse={{true}} as |HeaderContent|>
                <HeaderContent @title="Title" />
              </Header>
            </:header>
            <:body as |Body|>
              <Body as |MainContent|>
                <MainContent data-test-main>
                  {{#each LINES as |line|}}<p>Line {{line}}</p>{{/each}}
                </MainContent>
              </Body>
            </:body>
          </Tearsheet>
        </template>,
      );

      await triggerEvent('[data-test-main]', 'wheel', { deltaY: 100 });
      assert
        .dom('.cds--tearsheet__header')
        .doesNotHaveClass('cds--tearsheet__header-collapsed');
    });
  });

  module('stacking', function () {
    test('tearsheets in a StackProvider stack, the earlier ones behind the last', async function (assert) {
      const state = trackedObject({ second: false });

      await render(
        <template>
          <StackProvider>
            <Tearsheet @open={{true}} data-test-first />
            {{#if state.second}}
              <Tearsheet @open={{true}} data-test-second />
            {{/if}}
          </StackProvider>
        </template>,
      );

      assert
        .dom('[data-test-first]')
        .doesNotHaveClass('cds--tearsheet--stacked');
      assert
        .dom('[data-test-first]')
        .doesNotHaveClass('cds--tearsheet--stack-activated');

      state.second = true;
      await settled();

      assert.dom('[data-test-first]').hasClass('cds--tearsheet--stacked');
      assert
        .dom('[data-test-first]')
        .hasClass('cds--tearsheet--stack-activated');
      assert
        .dom('[data-test-second]')
        .doesNotHaveClass('cds--tearsheet--stacked');
      assert
        .dom('[data-test-second]')
        .hasClass('cds--tearsheet--stack-activated');

      state.second = false;
      await settled();

      assert
        .dom('[data-test-first]')
        .doesNotHaveClass('cds--tearsheet--stacked');
      assert
        .dom('[data-test-first]')
        .doesNotHaveClass('cds--tearsheet--stack-activated');
    });

    test('the one behind comes forward as the last leaves', async function (assert) {
      const state = trackedObject({ second: true });

      await render(
        <template>
          <StackProvider>
            <Tearsheet @open={{true}} data-test-first />
            <Tearsheet @open={{state.second}} data-test-second />
          </StackProvider>
        </template>,
      );

      assert.dom('[data-test-first]').hasClass('cds--tearsheet--stacked');

      state.second = false;
      await rerender();
      await rerender();

      assert
        .dom('[data-test-second]')
        .hasAttribute('data-tearsheet-exiting', 'true');
      assert
        .dom('[data-test-first]')
        .doesNotHaveClass('cds--tearsheet--stacked');

      await settled();

      assert.dom('[data-test-second]').doesNotExist();
    });

    test('one keeps its place while what its @open reads changes', async function (assert) {
      const state = trackedObject({ flip: false, second: false });

      await render(
        <template>
          <StackProvider>
            {{! @open reads state.flip, but stays true }}
            <Tearsheet
              @open={{if state.flip true true}}
              @keepMounted={{true}}
              data-test-first
            />
            <Tearsheet
              @open={{state.second}}
              @keepMounted={{true}}
              data-test-second
            />
          </StackProvider>
        </template>,
      );

      state.second = true;
      await settled();
      assert.dom('[data-test-first]').hasClass('cds--tearsheet--stacked');

      state.flip = true;
      await settled();

      assert
        .dom('[data-test-first]')
        .hasClass('cds--tearsheet--stacked', 'the first stays behind');
      assert
        .dom('[data-test-second]')
        .doesNotHaveClass('cds--tearsheet--stacked', 'the second on top');
    });

    test("each one's title has an id of its own", async function (assert) {
      await render(
        <template>
          <StackProvider>
            {{#each TITLES as |title|}}
              <Tearsheet @open={{true}}>
                <:header as |Header|>
                  <Header as |HeaderContent|>
                    <HeaderContent @title={{title}} />
                  </Header>
                </:header>
              </Tearsheet>
            {{/each}}
          </StackProvider>
        </template>,
      );

      const ids = findAll(
        '[id^="cds--tearsheet__header-title__truncatedText"]',
      ).map((element) => element.id);

      assert.strictEqual(ids.length, 2);
      assert.notStrictEqual(ids[0], ids[1]);
    });

    test('one behind shrinks and moves up by the step size', async function (assert) {
      const state = trackedObject<{ stepSize?: 'sm' | 'md' | 'lg' }>({});

      await render(
        <template>
          <StackProvider @stackStepSize={{state.stepSize}}>
            <Tearsheet @open={{true}} data-test-first />
            <Tearsheet @open={{true}} data-test-second />
          </StackProvider>
        </template>,
      );
      await waitForAnimationFrame();

      const first = find('[data-test-first]') as HTMLElement;
      const second = find('[data-test-second]') as HTMLElement;
      const rem = parseFloat(
        getComputedStyle(document.documentElement).fontSize,
      );
      const width = second.offsetWidth;
      const property = (element: HTMLElement, name: string) =>
        element.style.getPropertyValue(name);

      assert.strictEqual(property(first, '--stack-depth'), '1');
      assert.strictEqual(property(first, '--block-size-change'), `${rem}px`);
      assert.strictEqual(
        Number(property(first, '--scale-factor')),
        (width - rem * 2) / width,
        '1rem in from each side, by default',
      );
      assert.strictEqual(property(second, '--stack-depth'), '0');
      assert.strictEqual(property(second, '--block-size-change'), '0px');
      assert.strictEqual(property(second, '--scale-factor'), '1');

      state.stepSize = 'sm';
      await settled();
      assert.strictEqual(
        property(first, '--block-size-change'),
        `${rem * 0.5}px`,
      );
      assert.strictEqual(
        Number(property(first, '--scale-factor')),
        (width - rem * 0.5 * 2) / width,
        'half a rem with @stackStepSize sm',
      );
    });
  });

  module('side panels', function () {
    test("closing the influencer's or the summary's panel calls its callback", async function (assert) {
      const closes: string[] = [];
      const closeInfluencer = () => closes.push('influencer');
      const closeSummary = () => closes.push('summary');

      await render(
        <template>
          <Tearsheet @open={{true}} @variant="narrow">
            <:influencer as |Influencer|>
              <Influencer
                @influencerPanelOpen={{true}}
                @onInfluencerPanelClose={{closeInfluencer}}
              >Influencer</Influencer>
            </:influencer>
            <:body as |Body|>
              <Body as |MainContent SummaryContent|>
                <MainContent>Main</MainContent>
                <SummaryContent
                  @summaryPanelOpen={{true}}
                  @onSummaryPanelClose={{closeSummary}}
                >Summary</SummaryContent>
              </Body>
            </:body>
          </Tearsheet>
        </template>,
      );

      await waitUntil(
        () => findAll('.cds--tearsheet__side-panel').length === 2,
      );
      await click(
        '[aria-label="Influencer panel"] .cds--side-panel__close-button',
      );
      await click(
        '[aria-label="Summary panel"] .cds--side-panel__close-button',
      );
      assert.deepEqual(closes, ['influencer', 'summary']);
    });

    test("Escape in the influencer's or the summary's panel closes only that panel", async function (assert) {
      const closes: string[] = [];
      const closeInfluencer = () => closes.push('influencer');
      const closeSummary = () => closes.push('summary');
      const closeTearsheet = () => closes.push('tearsheet');

      await render(
        <template>
          <Tearsheet
            @open={{true}}
            @variant="narrow"
            @onClose={{closeTearsheet}}
          >
            <:influencer as |Influencer|>
              <Influencer
                @influencerPanelOpen={{true}}
                @onInfluencerPanelClose={{closeInfluencer}}
              ><button
                  type="button"
                  data-test-influencer
                >Influencer</button></Influencer>
            </:influencer>
            <:body as |Body|>
              <Body as |MainContent SummaryContent|>
                <MainContent>Main</MainContent>
                <SummaryContent
                  @summaryPanelOpen={{true}}
                  @onSummaryPanelClose={{closeSummary}}
                ><button
                    type="button"
                    data-test-summary
                  >Summary</button></SummaryContent>
              </Body>
            </:body>
          </Tearsheet>
        </template>,
      );

      await waitUntil(
        () => findAll('.cds--tearsheet__side-panel').length === 2,
      );
      await triggerKeyEvent('[data-test-influencer]', 'keydown', 'Escape');
      await cancel();
      await triggerKeyEvent('[data-test-summary]', 'keydown', 'Escape');
      await cancel();

      assert.deepEqual(closes, ['influencer', 'summary']);
    });
  });

  module('custom properties', function () {
    test("sets the widths and the gap that Carbon's styles read, and resets them", async function (assert) {
      const state = trackedObject<{ size?: string }>({ size: '20rem' });

      await render(
        <template>
          <Tearsheet
            @open={{true}}
            @influencerWidth={{state.size}}
            @summaryContentWidth={{state.size}}
            @verticalGap={{state.size}}
          />
        </template>,
      );

      const properties = [
        '--tearsheet-influencer-width',
        '--tearsheet-summary-content-width',
        '--tearsheet-vertical-gap',
      ];
      const values = () =>
        properties.map((name) => root().style.getPropertyValue(name));

      assert.deepEqual(values(), ['20rem', '20rem', '20rem']);

      state.size = undefined;
      await settled();
      // Which gives Carbon's defaults.
      assert.deepEqual(values(), ['initial', 'initial', 'initial']);
    });

    test("one inside another takes Carbon's defaults, not the outer one's values", async function (assert) {
      await render(
        <template>
          <Tearsheet
            @open={{true}}
            @influencerWidth="20rem"
            @verticalGap="5rem"
          >
            <:body as |Body|>
              <Body as |MainContent|>
                <MainContent>
                  <Tearsheet @open={{true}} data-test-inner />
                </MainContent>
              </Body>
            </:body>
          </Tearsheet>
        </template>,
      );

      const inner = getComputedStyle(find('[data-test-inner]')!);

      assert.strictEqual(
        inner.getPropertyValue('--tearsheet-influencer-width'),
        '',
      );
      assert.strictEqual(
        inner.getPropertyValue('--tearsheet-vertical-gap'),
        '',
      );
      assert.strictEqual(
        inner.getPropertyValue('--tearsheet-header-title-grid-width'),
        '',
      );
    });

    test("an AI label in the body doesn't count as the header's", async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}} @variant="narrow">
            <:body as |Body|>
              <Body as |MainContent|>
                <MainContent>
                  <AILabel as |AI|><AI.Content>Explained</AI.Content></AILabel>
                </MainContent>
              </Body>
            </:body>
          </Tearsheet>
        </template>,
      );

      assert.strictEqual(
        root().style.getPropertyValue('--tearsheet-header-action-offset'),
        '32px',
      );
    });

    test("follows the size of the header's AI label", async function (assert) {
      const state = trackedObject({ text: 'Text' });

      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent @title="Title">
                  <:decorator as |AILabel|>
                    <AILabel
                      @kind="inline"
                      @textLabel={{state.text}}
                      as |AI|
                    ><AI.Content>Explained</AI.Content></AILabel>
                  </:decorator>
                </HeaderContent>
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      const width = () =>
        find('.cds--tearsheet__decorator .cds--ai-label')?.clientWidth ?? 0;
      // The offset past the label: the close button's, whatever the width.
      const rest = () =>
        parseFloat(
          root().style.getPropertyValue('--tearsheet-header-action-offset'),
        ) - width();

      // After the observers' first callbacks, which measure anyway.
      await waitForAnimationFrame();
      await waitForAnimationFrame();
      const before = { width: width(), rest: rest() };

      state.text = 'A much longer text';
      await settled();
      await waitUntil(() => rest() === before.rest, { timeout: 1000 });

      assert.notStrictEqual(width(), before.width, 'the label changed size');
      assert.strictEqual(rest(), before.rest);
    });

    test('leaves room for the close button as it renders', async function (assert) {
      await render(
        <template><Tearsheet @open={{true}} @variant="narrow" /></template>,
      );

      // The close button's 24px, and 8 more in a narrow tearsheet.
      assert.strictEqual(
        root().style.getPropertyValue('--tearsheet-header-action-offset'),
        '32px',
      );
    });

    test('with @keepMounted, it has room for the AI label as it opens', async function (assert) {
      const state = trackedObject({ open: false });

      await render(
        <template>
          <Tearsheet
            @open={{state.open}}
            @keepMounted={{true}}
            @variant="narrow"
          >
            <:header as |Header|>
              <Header as |HeaderContent|>
                <HeaderContent @title="Title">
                  <:decorator as |AILabel|>
                    <AILabel as |AI|><AI.Content
                      >Explained</AI.Content></AILabel>
                  </:decorator>
                </HeaderContent>
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      state.open = true;
      // Right away: Carbon's styles keep a closed modal laid out, so it
      // measured the label as it rendered.
      await rerender();

      const aiLabel = find('.cds--tearsheet__decorator .cds--ai-label');

      assert.true((aiLabel?.clientWidth ?? 0) > 0, 'the AI label has a size');
      assert.strictEqual(
        root().style.getPropertyValue('--tearsheet-header-action-offset'),
        `${(aiLabel?.clientWidth ?? 0) + 32}px`,
      );
    });
  });

  module('text', function () {
    test('the close button is labelled Close, or by @closeIconDescription', async function (assert) {
      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent|><HeaderContent
                  @title="Title"
                /></Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      assert
        .dom('.cds--tearsheet__close-button .cds--popover-content')
        .hasText('Close');

      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header @closeIconDescription="Dismiss" as |HeaderContent|>
                <HeaderContent @title="Title" />
              </Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      assert
        .dom('.cds--tearsheet__close-button .cds--popover-content')
        .hasText('Dismiss');
    });

    test("the app's translations apply", async function (this: RenderingTestContext, assert) {
      this.owner.lookup('service:carbon.i18n').configure({
        translate: (id) =>
          id === 'carbon.tearsheet-header-content.close-icon-description'
            ? 'Schließen'
            : undefined,
      });

      await render(
        <template>
          <Tearsheet @open={{true}}>
            <:header as |Header|>
              <Header as |HeaderContent|><HeaderContent
                  @title="Title"
                /></Header>
            </:header>
          </Tearsheet>
        </template>,
      );

      assert
        .dom('.cds--tearsheet__close-button .cds--popover-content')
        .hasText('Schließen');
    });
  });
});
