import { module, test } from 'qunit';
import { setupApplicationTest, setupRenderingTest } from 'ember-qunit';
import {
  click,
  fillIn,
  find,
  findAll,
  render,
  rerender,
  settled,
  triggerKeyEvent,
} from '@ember/test-helpers';
import { trackedObject } from '@ember/reactive/collections';
import styleModifier from 'ember-style-modifier';
import Button from '#src/components/button.gts';
import Card from '#src/components/card.gts';
import ErrorIcon from '#src/components/icons/error.ts';
import Share from '#src/components/icons/share.ts';
import { setupRoutes, visitWith, waitForAnimationFrame } from '../helpers';

// Whether a keydown on the element keeps its default, with which a button
// presses itself.
const keepsDefault = (selector: string, key: string) => {
  const element = find(selector);

  if (!element) {
    throw new Error(`Nothing matches ${selector}`);
  }

  const event = new KeyboardEvent('keydown', {
    key,
    bubbles: true,
    cancelable: true,
  });

  element.dispatchEvent(event);

  return !event.defaultPrevented;
};

module('Integration | Component | Card', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders its parts with Carbon React markup', async function (assert) {
    await render(
      <template>
        <Card as |card|>
          <card.Media @ratio="16x9"><img alt="" /></card.Media>
          <card.Header>
            <:default>
              <card.Title @label="Label" @description="Description">
                <:titleMedia>Logo</:titleMedia>
                <:default>Title</:default>
              </card.Title>
            </:default>
            <:actions>
              <card.Actions as |Action|>
                <Action><button type="button">Edit</button></Action>
              </card.Actions>
            </:actions>
          </card.Header>
          <card.Body>Body</card.Body>
          <card.Footer>Footer</card.Footer>
        </Card>
      </template>,
    );

    assert
      .dom('div.cds--card')
      .hasClass('cds--card--productive')
      .doesNotHaveClass('cds--card--clickable')
      .doesNotHaveAttribute('role')
      .doesNotHaveAttribute('tabindex')
      .doesNotHaveAttribute('aria-disabled');
    assert
      .dom('.cds--card > .cds--card__media')
      .hasClass('cds--aspect-ratio')
      .hasClass('cds--aspect-ratio--16x9');
    assert.dom('.cds--card__title').hasClass('cds--card__title--has-media');
    assert.dom('.cds--card__title > .cds--card__title-media').hasText('Logo');
    assert.dom('.cds--card__title-text > .cds--card__label').hasText('Label');
    assert
      .dom('.cds--card__title-text > h2.cds--card__title-text-row')
      .hasText('Title', 'the title is a heading, an h2 by default');
    assert
      .dom('.cds--card__title-text > .cds--card__description')
      .hasText('Description');
    assert
      .dom(
        '.cds--card__title + .cds--card__actions-slot > .cds--card__actions > .cds--card__action',
      )
      .exists('the actions follow the title');
    assert.dom('.cds--card__header-top-row').doesNotExist();
    assert.dom('.cds--card__body').hasText('Body');
    assert.dom('.cds--card__footer').hasText('Footer');
    assert.dom('.cds--card__clickable-footer').doesNotExist();
  });

  test('header media puts the media and actions in a row above the title', async function (assert) {
    await render(
      <template>
        <Card as |card|>
          <card.Header>
            <:default><card.Title>Title</card.Title></:default>
            <:headerMedia>Icon</:headerMedia>
            <:actions><card.Actions /></:actions>
          </card.Header>
        </Card>
      </template>,
    );

    assert
      .dom(
        '.cds--card__header > .cds--card__header-top-row > .cds--card__header-media',
      )
      .hasText('Icon');
    assert
      .dom(
        '.cds--card__header-media + .cds--card__actions-slot > .cds--card__actions',
      )
      .exists();
    assert
      .dom('.cds--card__header-top-row + .cds--card__title')
      .hasText('Title');
  });

  test('@density, @horizontal and @isFlush', async function (assert) {
    await render(
      <template>
        <Card @density="expressive" @horizontal={{true}} as |card|>
          <card.Media @mediaWidth="40%">Media</card.Media>
          <card.Content>
            <card.Body @isFlush={{true}}>Body</card.Body>
          </card.Content>
        </Card>
        <Card @horizontal={{true}} id="default-width" as |card|>
          <card.Media>Media</card.Media>
        </Card>
      </template>,
    );

    assert
      .dom('.cds--card')
      .hasClass('cds--card--expressive')
      .hasClass('cds--card--horizontal');
    const media = find('.cds--card > .cds--card__media--horizontal');

    assert.dom(media).hasClass('cds--card__media');
    assert.strictEqual(
      (media as HTMLElement).style.getPropertyValue('--cds--card--media-width'),
      '40%',
    );
    assert.strictEqual(
      (
        find('#default-width .cds--card__media') as HTMLElement
      ).style.getPropertyValue('--cds--card--media-width'),
      '',
      "without @mediaWidth, Carbon's CSS or a class sets it",
    );
    assert
      .dom('.cds--card > .cds--card__content > .cds--card__body')
      .hasClass('cds--card__body--flush');
  });

  test('a clickable card clicks on Enter and Space, with a footer icon', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <Card
          @clickable={{true}}
          @renderFooterIcon={{Share}}
          aria-label="Report"
          {{on "click" onClick}}
          as |card|
        >
          <card.Body>Body</card.Body>
          <card.Footer>Own footer</card.Footer>
        </Card>
      </template>,
    );

    assert
      .dom('.cds--card')
      .hasClass('cds--card--clickable')
      .hasAttribute('role', 'button')
      .hasAttribute('tabindex', '0')
      .hasAttribute('aria-disabled', 'false');
    assert
      .dom('.cds--card > .cds--card__clickable-footer')
      .hasAttribute('aria-hidden', 'true');
    assert.dom('.cds--card__clickable-footer svg').exists();
    assert
      .dom('.cds--card__footer')
      .doesNotExist('a clickable card has its own footer');

    await click('.cds--card');
    await triggerKeyEvent('.cds--card', 'keydown', 'Enter');
    await triggerKeyEvent('.cds--card', 'keydown', ' ');
    assert.strictEqual(clicks, 3);
  });

  test('a clickable card leaves the controls inside it their keys', async function (assert) {
    let cardClicks = 0;
    const clickCard = () => cardClicks++;

    await render(
      <template>
        <Card
          @clickable={{true}}
          aria-label="Project"
          {{on "click" clickCard}}
          as |card|
        >
          <card.Header>
            <:default><card.Title>Project</card.Title></:default>
            <:actions>
              <card.Actions as |Action|>
                <Action><button type="button">Edit</button></Action>
              </card.Actions>
            </:actions>
          </card.Header>
        </Card>
      </template>,
    );

    const action = '.cds--card__action button';

    assert.true(keepsDefault(action, 'Enter'), 'Enter presses the button');
    assert.true(keepsDefault(action, ' '), 'Space presses the button');
    assert.strictEqual(
      cardClicks,
      0,
      "and the card doesn't click in its place",
    );
  });

  test("a clickable card's role wins over a caller's as its args change", async function (assert) {
    const state = trackedObject({
      clickable: true,
      disabled: false,
      role: 'article',
    });

    await render(
      <template>
        <Card
          @clickable={{state.clickable}}
          @disabled={{state.disabled}}
          aria-label="Report"
          id="plain"
        />
        <Card
          @clickable={{state.clickable}}
          @disabled={{state.disabled}}
          role={{state.role}}
          aria-label="Report"
          id="own-role"
          as |card|
        >
          <card.Body><input aria-label="Note" /></card.Body>
        </Card>
      </template>,
    );
    const card = find('#own-role');

    await fillIn('#own-role input', 'kept');

    assert.dom('#plain').hasAttribute('role', 'button');
    assert.dom('#own-role').hasAttribute('role', 'button');

    state.clickable = false;
    await settled();
    assert.dom('#plain').doesNotHaveAttribute('role');
    assert
      .dom('#own-role')
      .hasAttribute('role', 'article', "a static card takes the caller's")
      .doesNotHaveAttribute('tabindex');

    state.disabled = true;
    await settled();
    assert.dom('#plain').hasAttribute('role', 'group');
    assert.dom('#own-role').hasAttribute('role', 'article');

    state.clickable = true;
    await settled();
    assert.dom('#plain').hasAttribute('role', 'button');
    assert.dom('#own-role').hasAttribute('role', 'button');

    state.clickable = false;
    await settled();
    assert.dom('#plain').hasAttribute('role', 'group');
    assert.dom('#own-role').hasAttribute('role', 'article');
    assert.strictEqual(
      find('#own-role'),
      card,
      'the card stays the same element',
    );
    assert.dom('#own-role input').hasValue('kept', 'and keeps what it holds');
  });

  test('a disabled card is not clickable', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <Card
          @clickable={{true}}
          @disabled={{true}}
          id="clickable"
          {{on "click" onClick}}
        />
        <Card @disabled={{true}} id="plain" />
        <Card @disabled={{true}} role="article" id="own-role" />
        <Card
          @clickable={{true}}
          role="article"
          aria-label="Report"
          id="own-role-clickable"
        />
        <Card @href="/reports" @disabled={{true}} role="article" id="link" />
        <div id="error-icon"><ErrorIcon /></div>
      </template>,
    );

    assert
      .dom('#clickable')
      .hasClass('cds--card--disabled')
      .doesNotHaveClass('cds--card--clickable')
      .hasAttribute('tabindex', '-1')
      .hasAttribute('aria-disabled', 'true');
    assert
      .dom('#clickable .cds--card__clickable-footer')
      .exists('the muted footer stays');
    assert.strictEqual(
      find('#clickable .cds--card__clickable-footer svg')?.innerHTML,
      find('#error-icon svg')?.innerHTML,
      'with an error icon, as in Carbon React',
    );
    assert
      .dom('#plain')
      .hasAttribute('aria-disabled', 'true')
      .hasAttribute('role', 'group', 'a disabled card is a group');
    assert.dom('#own-role').hasAttribute('role', 'article', "a caller's wins");
    assert
      .dom('#own-role-clickable')
      .hasAttribute(
        'role',
        'button',
        "a clickable card's wins over a caller's",
      );
    assert
      .dom('#link')
      .hasAttribute('role', 'link', "and a disabled link card's");

    (find('#clickable') as HTMLElement).click();
    await triggerKeyEvent('#clickable', 'keydown', 'Enter');
    assert.strictEqual(clicks, 0);
  });

  test("a header's decorator gives the card its AI styles, and keeps its clicks", async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <Card @clickable={{true}} {{on "click" onClick}} as |card|>
          <card.Header>
            <:default><card.Title>Title</card.Title></:default>
            <:decorator as |AILabel|><AILabel /></:decorator>
          </card.Header>
        </Card>
      </template>,
    );

    assert.dom('.cds--card').hasClass('cds--card--has-ai-label');
    assert
      .dom('.cds--card__header > .cds--card__decorator')
      .hasAttribute('role', 'presentation');
    await click('.cds--card__decorator button');
    assert.strictEqual(
      clicks,
      0,
      "the decorator's click doesn't reach the card",
    );
  });

  test('the title truncates, with icons around it', async function (assert) {
    await render(
      <template>
        <Card as |card|>
          <card.Title
            @as="h3"
            @titleTruncate={{2}}
            @maxWidth="10rem"
            @label="Label"
            @labelTruncate={{true}}
            @description="Description"
            @descriptionTruncate={{3}}
          >
            <:default>Title</:default>
            <:titleStart>Start</:titleStart>
            <:titleEnd>End</:titleEnd>
          </card.Title>
        </Card>
      </template>,
    );

    const row = find('.cds--card__title-text-row') as HTMLElement;

    assert
      .dom(row)
      .hasTagName('h3')
      .hasClass('cds--card__title-text-row--truncate-multi')
      .hasClass('cds--card__title-text-row--with-start-icon');
    assert.strictEqual(
      row.style.getPropertyValue('--cds--card--title-max-width'),
      '10rem',
    );
    assert.strictEqual(
      row.style.getPropertyValue('--cds--card--title-line-clamp'),
      '2',
    );
    assert.dom('.cds--card__title-start-icon').hasText('Start');
    assert.dom('.cds--card__title-end-icon').hasText('End');
    // As in Carbon React, nothing separates the icons from the title.
    assert.strictEqual(row.textContent, 'StartTitleEnd');
    assert.dom('.cds--card__label').hasClass('cds--card__label--truncate');
    const description = find('.cds--card__description') as HTMLElement;

    assert.dom(description).hasClass('cds--card__description--truncate-multi');
    assert.strictEqual(
      description.style.getPropertyValue('--cds--card--description-line-clamp'),
      '3',
    );
  });

  test('@href makes the card a clickable link, unless it is disabled', async function (assert) {
    await render(
      <template>
        <Card @href="/reports" @clickable={{true}} id="link" as |card|>
          <card.Body>Reports</card.Body>
          <card.Footer>Own footer</card.Footer>
        </Card>
        <Card @href="/reports" @disabled={{true}} id="disabled" />
      </template>,
    );

    assert
      .dom('a#link')
      .hasClass('cds--card')
      .hasClass('cds--card--clickable')
      .hasAttribute('href', '/reports')
      .doesNotHaveAttribute('role')
      .doesNotHaveAttribute('tabindex');
    assert.dom('#link > .cds--card__clickable-footer').exists();
    assert
      .dom('#link .cds--card__footer')
      .doesNotExist('a link card has its own footer');
    assert
      .dom('div#disabled')
      .hasClass('cds--card--disabled')
      .hasAttribute('role', 'link')
      .hasAttribute('tabindex', '-1')
      .hasAttribute('aria-disabled', 'true');
  });

  test('Content wraps only in a horizontal card', async function (assert) {
    await render(
      <template>
        <Card id="vertical" as |card|>
          <card.Content><card.Body>Body</card.Body></card.Content>
        </Card>
      </template>,
    );

    assert.dom('#vertical > .cds--card__body').exists();
    assert.dom('.cds--card__content').doesNotExist();
  });

  test('the card loses its AI styles with its decorator', async function (assert) {
    const state = trackedObject({ decorated: true });

    await render(
      <template>
        <Card as |card|>
          {{#if state.decorated}}
            <card.Header>
              <:default>Title</:default>
              <:decorator as |AILabel|><AILabel /></:decorator>
            </card.Header>
          {{/if}}
        </Card>
      </template>,
    );
    assert.dom('.cds--card').hasClass('cds--card--has-ai-label');

    state.decorated = false;
    await rerender();
    assert.dom('.cds--card').doesNotHaveClass('cds--card--has-ai-label');
  });

  test("the header's actions that don't fit move into an overflow menu", async function (assert) {
    const state = trackedObject({ width: '640px', count: 6, disabled: 'Copy' });
    const clicked: string[] = [];
    let cardClicks = 0;
    const clickCard = () => cardClicks++;
    const record = (label: string) => () => clicked.push(label);
    const labels = ['Edit', 'Download', 'Settings', 'Delete', 'Share', 'Copy'];
    const widthStyle = (width: string) => ({ 'inline-size': width });
    const shown = (count: number) => labels.slice(0, count);

    const resize = async () => {
      await rerender();
      await waitForAnimationFrame();
      await settled();
    };

    await render(
      <template>
        <div {{styleModifier (widthStyle state.width)}}>
          <Card @clickable={{true}} {{on "click" clickCard}} as |card|>
            <card.Header>
              <:default><card.Title>Project</card.Title></:default>
              <:actions>
                <card.Actions as |Action|>
                  {{#each (shown state.count) as |label|}}
                    <Action>
                      <Button
                        @kind="ghost"
                        @hasIconOnly={{true}}
                        @iconDescription={{label}}
                        @renderIcon={{Share}}
                        @size="sm"
                        disabled={{eq label state.disabled}}
                        {{on "click" (record label)}}
                      />
                    </Action>
                  {{/each}}
                </card.Actions>
              </:actions>
            </card.Header>
          </Card>
        </div>
      </template>,
    );
    await resize();
    assert.dom('.cds--card__action[data-hidden]').doesNotExist();
    assert
      .dom('.cds--card__actions [data-offset]')
      .hasClass('cds--card__actions-overflow')
      .hasAttribute('data-hidden');

    // The rendering root is scaled to 50%, which getBoundingClientRect sees
    // and clientWidth doesn't, so the actions measure half as wide as they
    // are: the card has to be narrower than in an app to overflow.
    state.width = '150px';
    await resize();
    const hidden = findAll('.cds--card__action[data-hidden]');

    assert.ok(hidden.length > 0, 'some actions are hidden');
    assert
      .dom('.cds--card__actions [data-offset]')
      .doesNotHaveAttribute('data-hidden');

    const trigger = '.cds--card__actions [data-offset] .cds--overflow-menu';

    assert.true(keepsDefault(trigger, 'Enter'), 'Enter presses the trigger');
    assert.true(keepsDefault(trigger, ' '), 'Space presses the trigger');
    assert.strictEqual(
      cardClicks,
      0,
      "and the card doesn't click in its place",
    );

    await click(trigger);
    const items = findAll('.cds--overflow-menu-options__btn');

    assert.deepEqual(
      items.map((item) => item.textContent?.trim()),
      labels.slice(labels.length - hidden.length),
      'the hidden actions, named as their buttons are',
    );
    assert.dom(items.at(-1)).isDisabled('a disabled action stays disabled');

    cardClicks = 0;
    await click(items[0]!);
    assert.deepEqual(
      clicked,
      [labels[labels.length - hidden.length]],
      "the menu item clicks the action's button",
    );
    assert.strictEqual(cardClicks, 1, 'the card gets the click once, from it');

    state.disabled = labels[labels.length - hidden.length]!;
    await settled();
    await click('.cds--card__actions [data-offset] .cds--overflow-menu');
    assert
      .dom('.cds--overflow-menu-options__btn')
      .isDisabled('the menu reads the actions as it opens');
    await triggerKeyEvent('.cds--overflow-menu-options', 'keydown', 'Escape');

    state.count = 0;
    await resize();
    assert
      .dom('.cds--card__actions [data-offset]')
      .hasAttribute('data-hidden', 'true', 'no menu without actions');

    state.count = 2;
    await resize();
    assert.dom('.cds--card__action[data-hidden]').doesNotExist();
    assert.dom('.cds--card__actions [data-offset]').hasAttribute('data-hidden');
  });

  test('a menu item stays its action as more actions are hidden', async function (assert) {
    const state = trackedObject({ width: '640px' });
    const labels = ['Edit', 'Download', 'Settings', 'Delete', 'Share', 'Copy'];
    const widthStyle = (width: string) => ({ 'inline-size': width });

    const resize = async (width: string) => {
      state.width = width;
      await rerender();
      await waitForAnimationFrame();
      await settled();
    };

    const items = () =>
      new Map(
        findAll('.cds--overflow-menu-options__btn').map((item) => [
          item.textContent?.trim(),
          item,
        ]),
      );

    await render(
      <template>
        <div {{styleModifier (widthStyle state.width)}}>
          <Card as |card|>
            <card.Header>
              <:default><card.Title>Project</card.Title></:default>
              <:actions>
                <card.Actions as |Action|>
                  {{#each labels as |label|}}
                    <Action><button type="button">{{label}}</button></Action>
                  {{/each}}
                </card.Actions>
              </:actions>
            </card.Header>
          </Card>
        </div>
      </template>,
    );
    await resize('200px');
    await click('.cds--card__actions [data-offset] .cds--overflow-menu');
    const before = items();

    assert.ok(before.size > 0, 'some actions are hidden');

    await resize('100px');
    const after = items();

    assert.ok(after.size > before.size, 'more are');

    for (const [label, item] of before) {
      assert.strictEqual(after.get(label), item, label);
    }
  });

  test('the menu names a header action as Carbon React does, and the actions are measured again when one changes', async function (assert) {
    const state = trackedObject({ width: '640px', label: 'Edit' });
    const widthStyle = (width: string) => ({ 'inline-size': width });
    const naturalSize = () =>
      parseFloat(
        (find('.cds--card__actions') as HTMLElement).style.getPropertyValue(
          '--cds--card--actions-inline-size',
        ),
      );

    const resize = async () => {
      await rerender();
      await waitForAnimationFrame();
      await settled();
    };

    await render(
      <template>
        <div {{styleModifier (widthStyle state.width)}}>
          <Card as |card|>
            <card.Header>
              <:default><card.Title>Project</card.Title></:default>
              <:actions>
                <card.Actions as |Action|>
                  <Action><button
                      type="button"
                    >{{state.label}}</button></Action>
                  <Action><button type="button"></button></Action>
                  <Action><button
                      type="button"
                      aria-label="Share"
                    >S</button></Action>
                </card.Actions>
              </:actions>
            </card.Header>
          </Card>
        </div>
      </template>,
    );
    await resize();
    const before = naturalSize();

    state.label = 'Edit the project at some length';
    await resize();
    assert.ok(naturalSize() > before, 'a wider action widens the actions');

    state.width = '40px';
    await resize();
    await click('.cds--card__actions [data-offset] .cds--overflow-menu');
    assert.deepEqual(
      findAll('.cds--overflow-menu-options__btn').map((item) =>
        item.textContent?.trim(),
      ),
      ['Edit the project at some length', 'Action 2', 'Share'],
    );
  });

  test('the menu names hidden icon-only actions in a shadow root', async function (assert) {
    const host = document.createElement('div');

    document.body.append(host);
    const root = host.attachShadow({ mode: 'open' });

    try {
      // Without Carbon's styles in the shadow root, the actions are blocks
      // as wide as their container, so neither fits beside the menu.
      await render(
        <template>
          {{#in-element root insertBefore=null}}
            <Card as |card|>
              <card.Header>
                <:default><card.Title>Project</card.Title></:default>
                <:actions>
                  <card.Actions as |Action|>
                    {{#each (array "Edit" "Share") as |label|}}
                      <Action>
                        <Button
                          @kind="ghost"
                          @hasIconOnly={{true}}
                          @iconDescription={{label}}
                          @renderIcon={{Share}}
                          @size="sm"
                        />
                      </Action>
                    {{/each}}
                  </card.Actions>
                </:actions>
              </card.Header>
            </Card>
          {{/in-element}}
        </template>,
      );
      await waitForAnimationFrame();
      await settled();

      await click(root.querySelector('[data-offset] .cds--overflow-menu')!);
      assert.deepEqual(
        [...root.querySelectorAll('.cds--overflow-menu-options__btn')].map(
          (item) => item.textContent?.trim(),
        ),
        ['Edit', 'Share'],
      );
    } finally {
      host.remove();
    }
  });
});

module('Integration | Component | Card > with @route', function (hooks) {
  setupApplicationTest(hooks);
  setupRoutes(hooks);

  test('the card links to its route', async function (assert) {
    await visitWith(
      this,
      <template>
        <Card @route="user" @models={{array 7}} as |card|>
          <card.Body>User</card.Body>
        </Card>
      </template>,
    );

    assert.dom('a.cds--card').hasAttribute('href', '/users/7');
    await click('a.cds--card');
    const router = this.owner.lookup('service:router');

    assert.strictEqual(router.currentURL, '/users/7');
  });
});
