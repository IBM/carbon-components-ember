import { module, test } from 'qunit';
import { setupApplicationTest, setupRenderingTest } from 'ember-qunit';
import {
  click,
  render,
  rerender,
  settled,
  triggerKeyEvent,
} from '@ember/test-helpers';
import { trackedObject } from '@ember/reactive/collections';
import Tile from '#src/components/tile.gts';
import ClickableTile from '#src/components/tile/clickable-tile.gts';
import ExpandableTile from '#src/components/tile/expandable-tile.gts';
import TileAboveTheFoldContent from '#src/components/tile/tile-above-the-fold-content.gts';
import TileBelowTheFoldContent from '#src/components/tile/tile-below-the-fold-content.gts';
import SelectableTile from '#src/components/tile/selectable-tile.gts';
import style from 'ember-style-modifier';
import ArrowRight from '#src/components/icons/arrow-right.ts';
import ErrorIcon from '#src/components/icons/error.ts';
import Add from '#src/components/icons/add.ts';
import FeatureFlags from '#src/components/feature-flags.gts';
import { setupRoutes, visitWith } from '../helpers';

import type { RenderingTestContext } from '@ember/test-helpers/setup-rendering-context';

module('Integration | Component | Tile', (hooks) => {
  setupRenderingTest(hooks);

  test('plain Tile renders content', async function (assert) {
    await render(
      <template>
        <Tile>Plain content</Tile>
      </template>,
    );

    assert.dom('.cds--tile').exists();
    assert.dom('.cds--tile').hasText('Plain content');
  });

  test('a plain Tile takes attributes on its div', async function (assert) {
    await render(
      <template>
        <Tile id="plain" class="mine" data-test-tile>Plain</Tile>
      </template>,
    );

    assert
      .dom('div.cds--tile[data-test-tile]')
      .hasAttribute('id', 'plain')
      .hasClass('mine');
  });

  test('a clicked clickable tile has the clicked class', async function (assert) {
    await render(
      <template>
        <ClickableTile @clicked={{true}}>Clicked</ClickableTile>
        <ClickableTile data-test-other>Other</ClickableTile>
      </template>,
    );

    assert.dom('a.cds--tile--clickable').hasClass('cds--tile--is-clicked');
    assert.dom('[data-test-other]').doesNotHaveClass('cds--tile--is-clicked');
  });

  test('a clickable tile draws @renderIcon with the tile icon class', async function (assert) {
    await render(
      <template>
        <ClickableTile @renderIcon={{ArrowRight}}>Go</ClickableTile>
      </template>,
    );

    assert.dom('a.cds--tile--clickable svg.cds--tile--icon').exists();
    assert.dom('a.cds--tile--clickable').hasText('Go');
  });

  test('with enable-v12-tile-default-icons, a clickable tile draws an arrow, or an error icon while disabled, as Carbon React', async function (assert) {
    const state = trackedObject({ disabled: false });

    await render(
      <template>
        <FeatureFlags @enableV12TileDefaultIcons={{true}}>
          <ClickableTile
            @href="#"
            @disabled={{state.disabled}}
            data-test-flagged
          >
            Go
          </ClickableTile>
          <ClickableTile
            @href="#"
            @renderIcon={{Add}}
            @disabled={{state.disabled}}
            data-test-own-icon
          >
            Go
          </ClickableTile>
        </FeatureFlags>
        <ClickableTile @href="#" data-test-unflagged>Go</ClickableTile>
        <ClickableTile
          @href="#"
          @renderIcon={{Add}}
          @disabled={{state.disabled}}
          data-test-unflagged-own-icon
        >
          Go
        </ClickableTile>
        <div hidden>
          <span data-test-arrow><ArrowRight /></span>
          <span data-test-error><ErrorIcon /></span>
          <span data-test-add><Add /></span>
        </div>
      </template>,
    );

    const icon = (name: string) =>
      document.querySelector(`[data-test-${name}] svg`)?.innerHTML;

    assert.dom('[data-test-flagged] svg').hasClass('cds--tile--icon');
    assert.strictEqual(icon('flagged'), icon('arrow'));
    assert.dom('[data-test-own-icon] svg').hasClass('cds--tile--icon');
    assert.strictEqual(icon('own-icon'), icon('add'));
    assert.dom('[data-test-unflagged] svg').doesNotExist();

    state.disabled = true;
    await settled();

    assert
      .dom('[data-test-flagged] svg')
      .hasClass('cds--tile--disabled-icon')
      .doesNotHaveClass('cds--tile--icon');
    assert.strictEqual(icon('flagged'), icon('error'));
    assert
      .dom('[data-test-own-icon] svg')
      .hasClass('cds--tile--disabled-icon')
      .doesNotHaveClass('cds--tile--icon');
    assert.strictEqual(icon('own-icon'), icon('error'));
    assert
      .dom('[data-test-unflagged-own-icon] svg')
      .hasClass('cds--tile--icon');
    assert.strictEqual(icon('unflagged-own-icon'), icon('add'));
  });

  test('a selectable tile calls @onChange with the event, selected and id', async function (assert) {
    const calls: unknown[][] = [];
    const onChange = (event: Event, selected?: boolean, id?: string) =>
      calls.push([event.type, selected, id]);

    await render(
      <template>
        <SelectableTile @id="pick" @onChange={{onChange}}>Pick</SelectableTile>
      </template>,
    );

    await click('#pick');
    await triggerKeyEvent('#pick', 'keydown', 'Enter');
    await triggerKeyEvent('#pick', 'keydown', ' ');
    assert.deepEqual(calls, [
      ['click', true, 'pick'],
      ['keydown', false, 'pick'],
      ['keydown', true, 'pick'],
    ]);
    assert.dom('#pick').hasAria('checked', 'true');
  });

  test('a selectable tile seeds its state from @selected, and keeps toggling without @onChange', async function (assert) {
    await render(
      <template>
        <SelectableTile @selected={{true}}>Seeded</SelectableTile>
      </template>,
    );

    assert.dom('.cds--tile--selectable').hasAria('checked', 'true');
    await click('.cds--tile--selectable');
    assert.dom('.cds--tile--selectable').hasAria('checked', 'false');
  });

  test('a selectable tile with @selected and @onChange follows @selected', async function (assert) {
    const state = trackedObject({ selected: false });

    const onChange = (_event: Event, selected?: boolean) => {
      assert.step(`change ${selected}`);
    };

    await render(
      <template>
        <SelectableTile @selected={{state.selected}} @onChange={{onChange}}>
          Controlled
        </SelectableTile>
      </template>,
    );

    await click('.cds--tile--selectable');
    assert.verifySteps(['change true']);
    assert
      .dom('.cds--tile--selectable')
      .hasAria(
        'checked',
        'false',
        'it waits for the caller to update @selected',
      );
    state.selected = true;
    await settled();
    assert.dom('.cds--tile--selectable').hasAria('checked', 'true');
    assert.dom('.cds--tile--selectable').hasClass('cds--tile--is-selected');
  });

  test('a selectable tile whose @selected goes back to undefined is deselected', async function (assert) {
    const state = trackedObject<{ selected?: boolean }>({});

    const onChange = (_event: Event, selected?: boolean) => {
      state.selected = selected;
    };

    await render(
      <template>
        <SelectableTile @selected={{state.selected}} @onChange={{onChange}} />
      </template>,
    );

    await click('.cds--tile--selectable');
    assert.dom('.cds--tile--selectable').hasAria('checked', 'true');
    state.selected = undefined;
    await rerender();
    assert.dom('.cds--tile--selectable').hasAria('checked', 'false');
  });

  test('a disabled selectable tile cannot be focused or selected, and calls no handler', async function (assert) {
    const onChange = () => assert.step('change');
    const onClick = () => assert.step('click');
    const onKeyDown = () => assert.step('keydown');

    await render(
      <template>
        <SelectableTile
          @disabled={{true}}
          @onChange={{onChange}}
          {{on "click" onClick}}
          {{on "keydown" onKeyDown}}
        >
          Disabled
        </SelectableTile>
      </template>,
    );

    assert
      .dom('.cds--tile--selectable')
      .hasClass('cds--tile--disabled')
      .hasAria('disabled', 'true')
      .doesNotHaveAttribute('tabindex');
    await click('.cds--tile--selectable');
    await triggerKeyEvent('.cds--tile--selectable', 'keydown', 'Enter');
    assert.verifySteps([]);
    assert.dom('.cds--tile--selectable').hasAria('checked', 'false');
  });

  test('a selectable tile takes @tabIndex and @title', async function (assert) {
    await render(
      <template>
        <SelectableTile @tabIndex={{-1}} @title="Selectable tile">
          Tab
        </SelectableTile>
      </template>,
    );

    assert
      .dom('.cds--tile--selectable')
      .hasAttribute('tabindex', '-1')
      .hasAttribute('title', 'Selectable tile');
  });

  test('a clickable tile takes attributes and {{on "click"}} on its link', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <ClickableTile class="my-tile" {{on "click" onClick}}>
          Go
        </ClickableTile>
      </template>,
    );

    assert.dom('a.cds--tile--clickable').hasClass('my-tile');
    await click('a.cds--tile--clickable');
    assert.strictEqual(clicks, 1);
  });

  test('a clickable tile links to @href, as Carbon React', async function (assert) {
    await render(
      <template>
        <ClickableTile @href="/docs">Docs</ClickableTile>
      </template>,
    );
    assert
      .dom('a.cds--tile--clickable')
      .hasClass('cds--link')
      .hasAttribute('href', '/docs')
      .doesNotHaveAttribute('tabindex');
  });

  test('a clickable tile without a link is focusable, and Enter and Space click it', async function (assert) {
    const onClick = () => assert.step('click');

    await render(
      <template>
        <ClickableTile {{on "click" onClick}}>
          Open
        </ClickableTile>
      </template>,
    );
    assert
      .dom('a.cds--tile--clickable')
      .doesNotHaveAttribute('href')
      .hasAttribute('tabindex', '0');
    await triggerKeyEvent('a.cds--tile--clickable', 'keydown', 'Enter');
    await triggerKeyEvent('a.cds--tile--clickable', 'keydown', ' ');
    assert.verifySteps(['click', 'click']);
  });

  test('a disabled clickable tile is no link and ignores clicks', async function (assert) {
    const onClick = () => assert.step('click');

    await render(
      <template>
        <ClickableTile @href="/docs" @disabled={{true}} {{on "click" onClick}}>
          Docs
        </ClickableTile>
      </template>,
    );
    assert
      .dom('a.cds--tile--clickable')
      .doesNotHaveAttribute('href')
      .doesNotHaveAttribute('tabindex')
      .hasClass('cds--link--disabled');
    await triggerKeyEvent('a.cds--tile--clickable', 'keydown', 'Enter');
    await click('a.cds--tile--clickable');
    assert.verifySteps([]);
  });

  test('a clickable tile renders an anchor', async function (assert) {
    await render(
      <template>
        <ClickableTile>Click me</ClickableTile>
      </template>,
    );

    assert.dom('a.cds--tile--clickable').exists();
    assert.dom('a.cds--tile--clickable').hasText('Click me');
  });

  test('a selectable tile renders a role=checkbox div with its checkmark icon carrying the tile-specific class, not the default icon margin class', async function (assert) {
    await render(
      <template>
        <SelectableTile>Selectable</SelectableTile>
      </template>,
    );

    assert.dom('.cds--tile--selectable').exists();
    assert.dom('.cds--tile--selectable').hasAttribute('role', 'checkbox');
    assert.dom('.cds--tile--selectable').hasAttribute('aria-checked', 'false');
    assert.dom('.cds--tile--selectable').hasAttribute('tabindex', '0');
    assert.dom('.cds--tile-input').doesNotExist();
    assert.dom('.cds--tile__checkmark svg').exists();
  });

  test('a selectable tile toggles selection on click, without a native checkbox input', async function (assert) {
    await render(
      <template>
        <SelectableTile>Selectable</SelectableTile>
      </template>,
    );

    assert
      .dom('.cds--tile--selectable')
      .doesNotHaveClass('cds--tile--is-selected');
    await click('.cds--tile--selectable');
    assert.dom('.cds--tile--selectable').hasClass('cds--tile--is-selected');
    assert.dom('.cds--tile--selectable').hasAttribute('aria-checked', 'true');
  });

  test("a selectable tile renders @id on its root and matches the content label's `for`, and renders neither when omitted", async function (assert) {
    await render(
      <template>
        <SelectableTile @id="my-tile">Selectable</SelectableTile>
      </template>,
    );

    assert.dom('.cds--tile--selectable').hasAttribute('id', 'my-tile');
    assert.dom('label.cds--tile-content').hasAttribute('for', 'my-tile');

    await render(
      <template>
        <SelectableTile>Selectable</SelectableTile>
      </template>,
    );

    assert.dom('.cds--tile--selectable').doesNotHaveAttribute('id');
    assert.dom('label.cds--tile-content').doesNotHaveAttribute('for');
  });

  test('an expandable tile renders its chevron icon', async function (assert) {
    await render(
      <template>
        <ExpandableTile>
          <:above>Above the fold</:above>
          <:below>
            <TileBelowTheFoldContent>Below the fold</TileBelowTheFoldContent>
          </:below>
        </ExpandableTile>
      </template>,
    );

    assert.dom('.cds--tile--expandable').exists();
    assert.dom('.cds--tile__chevron svg').exists();
  });

  test('an expandable tile always renders the below-the-fold content, toggling visibility and aria-expanded on click', async function (assert) {
    await render(
      <template>
        <ExpandableTile>
          <:above>Above the fold</:above>
          <:below>
            <TileBelowTheFoldContent>Below the fold</TileBelowTheFoldContent>
          </:below>
        </ExpandableTile>
      </template>,
    );

    // Matches @carbon/react's ExpandableTile: the below-the-fold content is
    // always in the DOM (clipped via CSS), not only once @expanded is true.
    assert.dom('.cds--tile-content__below-the-fold').hasText('Below the fold');
    assert
      .dom('.cds--tile__chevron--interactive')
      .hasAttribute('aria-expanded', 'false');
    await click('.cds--tile__chevron');
    assert.dom('.cds--tile--is-expanded').exists();
    assert.dom('.cds--tile-content__below-the-fold').hasText('Below the fold');
    assert
      .dom('.cds--tile__chevron--interactive')
      .hasAttribute('aria-expanded', 'true');
  });

  test('an expandable tile puts aria-expanded/aria-controls on the chevron button, not the root', async function (assert) {
    await render(
      <template>
        <ExpandableTile>
          <:above>Above the fold</:above>
          <:below>
            <TileBelowTheFoldContent>Below the fold</TileBelowTheFoldContent>
          </:below>
        </ExpandableTile>
      </template>,
    );

    assert.dom('.cds--tile--expandable').doesNotHaveAttribute('aria-expanded');
    assert.dom('.cds--tile--expandable').doesNotHaveAttribute('aria-controls');
    const chevron = document.querySelector('.cds--tile__chevron--interactive');
    const belowFold = document.querySelector('.cds--tile-content[id]');

    assert.dom(chevron).hasAttribute('aria-controls', belowFold?.id ?? '');
  });

  test("an expandable tile takes ExpandableTile's text arguments", async function (assert) {
    await render(
      <template>
        <ExpandableTile
          @tileCollapsedIconText="Show more"
          @tileExpandedIconText="Show less"
          data-test-icon-text
        >
          <:above>Above</:above>
          <:below>Below</:below>
        </ExpandableTile>
        <ExpandableTile
          @tileCollapsedIconText="Show more"
          @tileExpandedIconText="Show less"
          @tileCollapsedLabel="More"
          @tileExpandedLabel="Less"
          data-test-label
        >
          <:above>Above</:above>
          <:below>Below</:below>
        </ExpandableTile>
      </template>,
    );

    const ICON_TEXT = '[data-test-icon-text] .cds--tile__chevron';
    const LABEL = '[data-test-label] .cds--tile__chevron';

    assert.dom(ICON_TEXT).hasAria('label', 'Show more');
    assert.dom(ICON_TEXT).doesNotHaveAttribute('title');
    assert.dom(`${ICON_TEXT} span`).doesNotExist();
    assert.dom(`${LABEL} span`).hasText('More');
    assert
      .dom(LABEL)
      .doesNotHaveAria('label', 'the visible label names it')
      .hasAttribute('title', 'Show more');

    await click(ICON_TEXT);
    await click(LABEL);
    assert.dom(ICON_TEXT).hasAria('label', 'Show less');
    assert.dom(`${LABEL} span`).hasText('Less');
    assert
      .dom(LABEL)
      .doesNotHaveAria('label')
      .hasAttribute('title', 'Show less');
  });

  test('the above and below the fold components render their classes', async function (assert) {
    await render(
      <template>
        <TileAboveTheFoldContent>Above</TileAboveTheFoldContent>
        <TileBelowTheFoldContent>Below</TileBelowTheFoldContent>
      </template>,
    );

    assert.dom('div.cds--tile-content__above-the-fold').hasText('Above');
    assert.dom('div.cds--tile-content__below-the-fold').hasText('Below');
  });

  test('an expandable tile wraps nothing around what its blocks yield', async function (assert) {
    await render(
      <template>
        <ExpandableTile>
          <:above>Above</:above>
          <:below>Below</:below>
        </ExpandableTile>
      </template>,
    );

    assert.dom('.cds--tile-content__below-the-fold').doesNotExist();
    assert.dom('.cds--tile-content[id]').hasText('Below');
  });

  test('an expandable tile takes @id, @expanded and @tabIndex', async function (assert) {
    const state = trackedObject({ expanded: true, tabIndex: -1 });

    await render(
      <template>
        <ExpandableTile
          @id="mine"
          @expanded={{state.expanded}}
          @tabIndex={{state.tabIndex}}
        >
          <:above>Above</:above>
          <:below>Below</:below>
        </ExpandableTile>
      </template>,
    );

    assert.dom('.cds--tile--expandable').hasAttribute('id', 'mine');
    assert.dom('.cds--tile--expandable').hasClass('cds--tile--is-expanded');
    assert.dom('.cds--tile__chevron').hasAttribute('tabindex', '-1');
    await click('.cds--tile__chevron');
    assert
      .dom('.cds--tile--expandable')
      .doesNotHaveClass('cds--tile--is-expanded');
    state.tabIndex = 0;
    await settled();
    assert
      .dom('.cds--tile--expandable')
      .doesNotHaveClass(
        'cds--tile--is-expanded',
        'a toggle holds while @expanded stays',
      );
    state.expanded = false;
    await settled();
    state.expanded = true;
    await settled();
    assert
      .dom('.cds--tile--expandable')
      .hasClass(
        'cds--tile--is-expanded',
        'a change to @expanded wins, and the toggle stays forgotten',
      );
  });

  test('an expandable tile starts collapsed when @expanded is unset or false, and follows it once true', async function (assert) {
    const state = trackedObject<{ expanded?: boolean }>({});

    await render(
      <template>
        <ExpandableTile @expanded={{state.expanded}}>
          <:above>Above</:above>
          <:below>Below</:below>
        </ExpandableTile>
      </template>,
    );

    assert
      .dom('.cds--tile--expandable')
      .doesNotHaveClass('cds--tile--is-expanded');
    state.expanded = false;
    await settled();
    assert
      .dom('.cds--tile--expandable')
      .doesNotHaveClass('cds--tile--is-expanded');
    state.expanded = true;
    await settled();
    assert.dom('.cds--tile--expandable').hasClass('cds--tile--is-expanded');
    assert.dom('.cds--tile__chevron').hasAria('expanded', 'true');
  });

  test('@onClick and @onKeyUp come from the chevron button, not the content', async function (assert) {
    const onClick = (event: MouseEvent) =>
      assert.step(`click ${(event.target as Element).tagName}`);
    const onKeyUp = (event: KeyboardEvent) => assert.step(`keyup ${event.key}`);

    await render(
      <template>
        <ExpandableTile @onClick={{onClick}} @onKeyUp={{onKeyUp}}>
          <:above><span data-test-content>Above</span></:above>
          <:below>Below</:below>
        </ExpandableTile>
      </template>,
    );

    await click('[data-test-content]');
    await triggerKeyEvent('[data-test-content]', 'keyup', 'A');
    assert.verifySteps([], 'the content calls neither');
    await click('.cds--tile__chevron');
    await triggerKeyEvent('.cds--tile__chevron', 'keyup', 'Enter');
    assert.verifySteps(['click BUTTON', 'keyup Enter']);
    assert.dom('.cds--tile__chevron').hasAria('expanded', 'true');
  });

  test('preventDefault in @onClick keeps the tile from toggling', async function (assert) {
    const onClick = (event: MouseEvent) => event.preventDefault();

    await render(
      <template>
        <ExpandableTile @onClick={{onClick}}>
          <:above>Above</:above>
          <:below>Below</:below>
        </ExpandableTile>
      </template>,
    );

    await click('.cds--tile__chevron');
    assert.dom('.cds--tile__chevron').hasAria('expanded', 'false');
  });

  test('an @onClick that sets @expanded is not undone, as in Carbon React', async function (assert) {
    const state = trackedObject({ expanded: false });

    const onClick = () => {
      state.expanded = !state.expanded;
    };

    await render(
      <template>
        <ExpandableTile @expanded={{state.expanded}} @onClick={{onClick}}>
          <:above>Above</:above>
          <:below>Below</:below>
        </ExpandableTile>
      </template>,
    );

    await click('.cds--tile__chevron');
    assert.dom('.cds--tile__chevron').hasAria('expanded', 'true');
    await click('.cds--tile__chevron');
    assert.dom('.cds--tile__chevron').hasAria('expanded', 'false');
  });

  test('@tileMaxHeight and @tilePadding set the collapsed tile height', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <ExpandableTile @tileMaxHeight={{120}} @tilePadding={{30}}>
          <:above>Above</:above>
          <:below>Below</:below>
        </ExpandableTile>
      </template>,
    );

    const tile = this.element.querySelector(
      '.cds--tile--expandable',
    ) as HTMLElement;

    assert.strictEqual(tile.style.maxHeight, '150px');
    await click('.cds--tile__chevron');
    assert.strictEqual(tile.style.maxHeight, '');
  });

  test('an expandable tile actually clips the collapsed tile to the above-the-fold content height, not just visually', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <ExpandableTile>
          <:above>Above the fold</:above>
          <:below>
            <TileBelowTheFoldContent>
              <div {{style height="400px"}}>tall below content</div>
            </TileBelowTheFoldContent>
          </:below>
        </ExpandableTile>
      </template>,
    );

    const tile = this.element.querySelector(
      '.cds--tile--expandable',
    ) as HTMLElement;

    // The below-the-fold content is always in the DOM (see the previous
    // test), so without a real measured max-height the collapsed tile would
    // render at its full, expanded content height - `overflow: hidden` has
    // nothing to clip against since nothing actually overflows the box.
    // `offsetHeight` (not `getBoundingClientRect().height`) is used
    // throughout, since test-app's own harness applies a `transform:
    // scale(0.5)` to `#ember-testing` (confirmed by inspecting it directly)
    // - `getBoundingClientRect()` reports post-transform, visually-scaled
    // coordinates, while `offsetHeight` reports the real, unscaled CSS
    // layout size that actually matters here.
    assert.true(
      tile.style.maxHeight.length > 0 && tile.style.maxHeight !== '0px',
      'a real, non-zero inline max-height is set while collapsed',
    );
    const collapsedHeight = tile.offsetHeight;

    await click(tile.querySelector('.cds--tile__chevron') as HTMLElement);
    assert.strictEqual(
      tile.style.maxHeight,
      '',
      'max-height is cleared once expanded',
    );
    const expandedHeight = tile.offsetHeight;

    assert.ok(
      expandedHeight > collapsedHeight + 300,
      `expanded height (${expandedHeight}) should be well past collapsed height (${collapsedHeight}) once the 400px-tall below-the-fold content is visible`,
    );
  });
});

module('Integration | Component | Tile > decorator', (hooks) => {
  setupRenderingTest(hooks);

  const AI = '.cds--tile--inner-decorator .cds--ai-label__button--xs';

  test('a Tile renders its decorator as an xs AI label after its content', async function (assert) {
    await render(
      <template>
        <Tile @hasRoundedCorners={{true}} data-test-tile>
          <:default>Content</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </Tile>
        <Tile data-test-plain>
          <:default>Content</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </Tile>
        <Tile data-test-none @hasRoundedCorners={{true}}>Content</Tile>
      </template>,
    );

    assert
      .dom('[data-test-tile]')
      .hasClass('cds--tile--decorator')
      .hasClass('cds--tile--decorator-rounded');
    assert.dom(`[data-test-tile] ${AI}`).exists();
    assert
      .dom('[data-test-tile] > :last-child')
      .hasClass('cds--tile--inner-decorator');
    assert
      .dom('[data-test-plain]')
      .hasClass('cds--tile--decorator')
      .doesNotHaveClass('cds--tile--decorator-rounded');
    assert
      .dom('[data-test-none]')
      .doesNotHaveClass('cds--tile--decorator')
      .doesNotHaveClass('cds--tile--decorator-rounded');
  });

  test('a clickable tile keeps its decorator outside its link, in a wrapper', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <ClickableTile @href="/docs" @hasRoundedCorners={{true}}>
          <:default>Docs</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </ClickableTile>
        <ClickableTile @href="/plain" data-test-plain>Plain</ClickableTile>
      </template>,
    );

    assert
      .dom('.cds--clickable-tile__wrapper > a.cds--tile--clickable')
      .hasClass('cds--tile--decorator')
      .hasClass('cds--tile--decorator-rounded');
    assert.dom('a.cds--tile--clickable > .cds--tile-content').hasText('Docs');
    assert
      .dom(
        '.cds--clickable-tile__wrapper > .cds--tile--inner-decorator .cds--ai-label__button--xs',
      )
      .exists();
    assert.dom('[data-test-plain]').doesNotHaveClass('cds--tile--decorator');
    assert.dom('[data-test-plain] > .cds--tile-content').doesNotExist();
    assert
      .dom('.cds--clickable-tile__wrapper', this.element)
      .exists({ count: 1 }, 'a tile without a decorator has no wrapper');
  });

  test('a selectable tile with a decorator is wrapped, and the decorator is not part of the checkbox', async function (assert) {
    await render(
      <template>
        <SelectableTile @hasRoundedCorners={{true}}>
          <:default>Option</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </SelectableTile>
      </template>,
    );

    assert
      .dom(
        '.cds--selectable-tile__wrapper.cds--selectable-tile__wrapper--decorator',
      )
      .exists();
    assert
      .dom('[role="checkbox"]')
      .hasClass('cds--tile--decorator')
      .hasClass('cds--tile--decorator-rounded');
    assert.dom('[role="checkbox"] .cds--tile--inner-decorator').doesNotExist();
    assert.dom(`.cds--selectable-tile__wrapper > ${AI}`).exists();
    assert
      .dom('.cds--selectable-tile__wrapper > .cds--tile--inner-decorator')
      .exists();
    await click('[role="checkbox"]');
    assert.dom('[role="checkbox"]').hasAria('checked', 'true');
  });

  test('a clickable tile with @decorator draws the AI icon after its content and before @renderIcon', async function (assert) {
    await render(
      <template>
        <ClickableTile
          @decorator={{true}}
          @hasRoundedCorners={{true}}
          @href="/docs"
          @renderIcon={{ArrowRight}}
        >
          Docs
        </ClickableTile>
        <ClickableTile @decorator={{true}} @href="/plain" data-test-plain>
          Plain
        </ClickableTile>
      </template>,
    );

    assert
      .dom('a.cds--tile--clickable')
      .hasClass('cds--tile--decorator')
      .hasClass('cds--tile--decorator-rounded');
    assert.dom('a.cds--tile--clickable > .cds--tile-content').hasText('Docs');
    assert
      .dom('[data-test-plain]')
      .doesNotHaveClass('cds--tile--decorator-rounded');
    assert.dom('.cds--clickable-tile__wrapper').doesNotExist();

    const children = [
      ...(document.querySelector('a.cds--tile--clickable')?.children ?? []),
    ].map((child) => child.getAttribute('class'));

    assert.deepEqual(children, [
      'cds--tile-content',
      'cds--tile--ai-label-icon',
      'cds--tile--icon',
    ]);
  });

  test('a clickable tile with a decorator block keeps @renderIcon inside its link, and a disabled one stays disabled', async function (assert) {
    const onClick = () => assert.step('click');

    await render(
      <template>
        <ClickableTile
          @href="/docs"
          @disabled={{true}}
          @renderIcon={{ArrowRight}}
          {{on "click" onClick}}
        >
          <:default>Docs</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </ClickableTile>
      </template>,
    );

    assert
      .dom('.cds--clickable-tile__wrapper > a.cds--tile--clickable')
      .doesNotHaveAttribute('href')
      .hasClass('cds--link--disabled')
      .hasClass('cds--tile--decorator');
    assert
      .dom('a.cds--tile--clickable > .cds--tile-content + svg.cds--tile--icon')
      .exists();
    assert
      .dom('.cds--clickable-tile__wrapper > .cds--tile--inner-decorator')
      .exists();
    await click('a.cds--tile--clickable');
    assert.verifySteps([]);
  });

  test('an expandable tile renders its decorator first, as an xs AI label', async function (assert) {
    await render(
      <template>
        <ExpandableTile @hasRoundedCorners={{true}}>
          <:above>Above</:above>
          <:below>Below</:below>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </ExpandableTile>
      </template>,
    );

    assert
      .dom('.cds--tile--expandable')
      .hasClass('cds--tile--expandable--interactive')
      .hasClass('cds--tile--decorator')
      .hasClass('cds--tile--decorator-rounded');
    assert
      .dom('.cds--tile--expandable > div > :first-child')
      .hasClass('cds--tile--inner-decorator');
    assert.dom(`.cds--tile--expandable ${AI}`).exists();
  });
});

module('Integration | Component | Tile > with @route', function (hooks) {
  setupApplicationTest(hooks);
  setupRoutes(hooks);

  test('a clickable tile links to its route', async function (assert) {
    await visitWith(
      this,
      <template>
        <ClickableTile @route="settings">
          Settings
        </ClickableTile>
      </template>,
    );
    assert.dom('a.cds--tile--clickable').hasAttribute('href', '/settings');
    await click('a.cds--tile--clickable');
    const router = this.owner.lookup('service:router');

    assert.strictEqual(router.currentRouteName, 'settings');
  });

  test('a disabled one is no link', async function (assert) {
    await visitWith(
      this,
      <template>
        <ClickableTile @route="settings" @disabled={{true}}>
          Settings
        </ClickableTile>
      </template>,
    );
    assert
      .dom('a.cds--tile--clickable')
      .doesNotHaveAttribute('href')
      .hasAttribute('aria-disabled', 'true');
  });
});
