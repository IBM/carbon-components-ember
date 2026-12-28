import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  waitUntil,
  find,
  findAll,
  settled,
  triggerEvent,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { rawTimeout } from 'ember-concurrency';
import Component from '@glimmer/component';
import styleModifier from 'ember-style-modifier';
import { findButton, waitForAnimationFrame } from '../../helpers';
import Carousel from '#src/components/ai-chat/carousel.gts';

import type { CarouselResponse } from '@carbon/utilities/carousel';

async function waitForInit() {
  await waitUntil(() => find('.carousel__view'));
}

module('Integration | Component | ai-chat/Carousel', (hooks) => {
  setupRenderingTest(hooks);

  let originalMatchMedia: typeof window.matchMedia;

  // With motion, a move ends with its CSS transition. `initCarousel` ends it at
  // once for users who prefer reduced motion, so tests don't have to wait.
  hooks.beforeEach(function () {
    // eslint-disable-next-line @typescript-eslint/unbound-method -- saved only to restore after stubbing
    originalMatchMedia = window.matchMedia;
    window.matchMedia = (query: string) => ({
      matches: query.includes('prefers-reduced-motion'),
      media: query,
      onchange: null,
      addListener() {},
      removeListener() {},
      addEventListener() {},
      removeEventListener() {},
      dispatchEvent: () => false,
    });
  });

  hooks.afterEach(function () {
    window.matchMedia = originalMatchMedia;
  });

  test('it renders each yielded child as a view inside the items wrapper', async function (assert) {
    await render(
      <template>
        <Carousel>
          <div>View 1</div>
          <div>View 2</div>
          <div>View 3</div>
        </Carousel>
      </template>,
    );

    await waitForInit();

    assert
      .dom('.carousel__itemsWrapper > .carousel__view')
      .exists({ count: 3 });
    assert.dom('.cds-aichat-carousel__indicator').hasText('1 / 3');
  });

  test('it navigates forward and back, updating the indicator and the active view class', async function (assert) {
    await render(
      <template>
        <Carousel @previousBtnText="Previous" @nextBtnText="Next">
          <div>View 1</div>
          <div>View 2</div>
          <div>View 3</div>
        </Carousel>
      </template>,
    );

    await waitForInit();

    await click('.cds-aichat-carousel__next-btn');
    assert.dom('.cds-aichat-carousel__indicator').hasText('2 / 3');
    assert.dom(findAll('.carousel__view')[1]).hasClass('carousel__view-active');

    await click('.cds-aichat-carousel__previous-btn');
    assert.dom('.cds-aichat-carousel__indicator').hasText('1 / 3');
    assert.dom(findAll('.carousel__view')[0]).hasClass('carousel__view-active');
  });

  test('its buttons have names without the arguments', async function (assert) {
    await render(
      <template>
        <Carousel><div>View 1</div><div>View 2</div></Carousel>
      </template>,
    );

    assert.dom(findButton('Go to previous slide.')).exists();
    assert.dom(findButton('Go to next slide.')).exists();
  });

  test('clicking next past the last view is a no-op, matching upstream (no disabled state)', async function (assert) {
    await render(
      <template>
        <Carousel>
          <div>Only view</div>
        </Carousel>
      </template>,
    );

    await waitForInit();

    assert.dom('.cds-aichat-carousel__indicator').hasText('1 / 1');
    assert.dom('.cds-aichat-carousel__next-btn').isNotDisabled();

    await click('.cds-aichat-carousel__next-btn');
    assert.dom('.cds-aichat-carousel__indicator').hasText('1 / 1');
  });

  test('it calls @onChange with the carousel response on navigation', async function (assert) {
    const calls: CarouselResponse[] = [];
    const onChange = (data: CarouselResponse) => calls.push(data);

    await render(
      <template>
        <Carousel @onChange={{onChange}}>
          <div>View 1</div>
          <div>View 2</div>
        </Carousel>
      </template>,
    );

    await waitForInit();
    assert.strictEqual(calls.length, 1, 'fires once on initial mount');
    assert.strictEqual(calls[0]?.currentIndex, 0);

    await click('.cds-aichat-carousel__next-btn');
    assert.strictEqual(calls.length, 2);
    assert.strictEqual(calls[1]?.currentIndex, 1);
    assert.strictEqual(calls[1]?.totalViews, 2);
  });

  // Drags the pointer across the carousel, as a swipe to the next view.
  async function swipeNext() {
    const element = '.carousel__view-stack';

    await triggerEvent(element, 'mousedown', { clientX: 200 });
    await triggerEvent(element, 'mousemove', { clientX: 100 });
    await triggerEvent(element, 'mouseup');
  }

  test('a view added after it starts is paged', async function (assert) {
    const views = tracked(['View 1', 'View 2']);
    const changes: number[] = [];
    const onChange = (data: CarouselResponse) =>
      changes.push(data.currentIndex);

    await render(
      <template>
        <Carousel @onChange={{onChange}}>
          {{#each views.value as |label|}}
            <div class="view">{{label}}</div>
          {{/each}}
        </Carousel>
      </template>,
    );
    await waitForInit();
    await click('.cds-aichat-carousel__next-btn');

    views.value = [...views.value, 'View 3'];
    await settled();

    assert.dom('.cds-aichat-carousel__indicator').hasText('2 / 3');
    assert.dom('.carousel__view-active').hasText('View 2');
    assert.dom(findAll('.view')[2]).hasAttribute('inert');
    assert.deepEqual(changes, [0, 1], 'the views changing is not reported');

    await swipeNext();
    assert.dom('.cds-aichat-carousel__indicator').hasText('3 / 3');
    assert.deepEqual(changes, [0, 1, 2], 'one swipe moves one view');
  });

  test('a view added before the one shown leaves it shown, reporting its new index', async function (assert) {
    const views = tracked(['View 1', 'View 2']);
    const changes: CarouselResponse[] = [];
    const onChange = (data: CarouselResponse) => changes.push(data);

    await render(
      <template>
        <Carousel @onChange={{onChange}}>
          {{#each views.value as |label|}}
            <div>{{label}}</div>
          {{/each}}
        </Carousel>
      </template>,
    );
    await waitForInit();
    await click('.cds-aichat-carousel__next-btn');

    views.value = ['View 0', ...views.value];
    await settled();

    assert.dom('.cds-aichat-carousel__indicator').hasText('3 / 3');
    assert.dom('.carousel__view-active').hasText('View 2');
    assert.deepEqual(
      changes.map((data) => data.currentIndex),
      [0, 1, 2],
    );
    assert.strictEqual(changes[2]?.lastIndex, 2);
    assert.strictEqual(changes[2]?.totalViews, 3);
    assert.deepEqual(
      changes[2]?.historyStack.map(({ id, elem }) => [id, elem.textContent]),
      [
        [2, 'View 2'],
        [1, 'View 1'],
        [0, 'View 0'],
      ],
    );

    await click('.cds-aichat-carousel__previous-btn');
    assert.dom('.carousel__view-active').hasText('View 1');
  });

  test('views that a keyed list moves are paged in their new order', async function (assert) {
    const views = tracked(['View 1', 'View 2', 'View 3']);
    const changes: number[] = [];
    const onChange = (data: CarouselResponse) =>
      changes.push(data.currentIndex);

    await render(
      <template>
        <Carousel @onChange={{onChange}}>
          {{#each views.value key="@identity" as |label|}}
            <div>{{label}}</div>
          {{/each}}
        </Carousel>
      </template>,
    );
    await waitForInit();
    await click('.cds-aichat-carousel__next-btn');

    views.value = ['View 2', 'View 3', 'View 1'];
    await settled();
    assert.dom('.cds-aichat-carousel__indicator').hasText('1 / 3');
    assert.dom('.carousel__view-active').hasText('View 2');
    assert.deepEqual(changes, [0, 1, 0]);

    await click('.cds-aichat-carousel__next-btn');
    assert.dom('.carousel__view-active').hasText('View 3');
  });

  test('the announcement is left alone while the same view stays shown', async function (assert) {
    const views = tracked(['View 1', 'View 2']);

    await render(
      <template>
        <Carousel>
          {{#each views.value key="@identity" as |label|}}
            <div>{{label}}</div>
          {{/each}}
        </Carousel>
      </template>,
    );
    await waitForInit();
    await click('.cds-aichat-carousel__next-btn');

    const region = find('.carousel__live-region');
    const text = region?.firstChild;

    views.value = [...views.value, 'View 3'];
    await settled();

    assert.dom('.carousel__live-region').exists({ count: 1 });
    assert.strictEqual(find('.carousel__live-region'), region);
    assert.strictEqual(region?.firstChild, text, 'nothing is written to it');

    await click('.cds-aichat-carousel__next-btn');
    assert.dom('.carousel__live-region').hasText('Item 3 of 3');

    views.value = ['View 1', 'View 2'];
    await settled();
    assert.dom('.carousel__live-region').hasText('Item 2 of 2');
  });

  test('with motion, a move still under way when a view arrives is reported', async function (assert) {
    window.matchMedia = originalMatchMedia;

    const views = tracked(['View 1', 'View 2']);
    const changes: number[] = [];
    const onChange = (data: CarouselResponse) =>
      changes.push(data.currentIndex);

    await render(
      <template>
        <Carousel @onChange={{onChange}}>
          {{#each views.value as |label|}}
            <div>{{label}}</div>
          {{/each}}
        </Carousel>
      </template>,
    );
    await waitForInit();
    // Not awaited, which could take as long as the move.
    (find('.cds-aichat-carousel__next-btn') as HTMLButtonElement).click();
    assert.deepEqual(changes, [0], 'the move is still under way');

    views.value = [...views.value, 'View 3'];
    await settled();
    assert.deepEqual(changes, [0, 1]);
    assert
      .dom('[class*="recycle"]')
      .doesNotExist('no view passed over is left to animate');

    // Past the end of any transition.
    await rawTimeout(500);
    assert.deepEqual(changes, [0, 1], 'reported once');
  });

  test('views that change while it is hidden are counted once it shows', async function (assert) {
    const views = tracked(['View 1', 'View 2']);
    const hidden = tracked(false);

    await render(
      <template>
        <div hidden={{hidden.value}}>
          <Carousel>
            {{#each views.value key="@identity" as |label|}}
              <div>{{label}}</div>
            {{/each}}
          </Carousel>
        </div>
      </template>,
    );
    await waitForInit();

    hidden.value = true;
    await settled();
    views.value = [...views.value, 'View 3', 'View 4'];
    await settled();
    views.value = ['View 1', 'View 2', 'View 4'];
    await settled();
    assert
      .dom('.carousel__itemsWrapper > :not(.carousel__view)')
      .doesNotExist('none shows before it is placed');

    hidden.value = false;
    await settled();
    await waitUntil(() =>
      find('.cds-aichat-carousel__indicator')?.textContent?.includes('3'),
    );

    assert.dom('.carousel__view').exists({ count: 3 });
    assert.dom('.cds-aichat-carousel__indicator').hasText('1 / 3');
    assert.dom('.carousel__view-active').hasText('View 1');
  });

  test('a view that arrives leaves the size, and where the one shown is scrolled', async function (assert) {
    const views = tracked([
      { label: 'Short', height: '100px' },
      { label: 'Long', height: '600px' },
    ]);

    await render(
      <template>
        <Carousel>
          {{#each views.value key="@identity" as |view|}}
            <div>
              {{#if view.label}}
                <p {{styleModifier height=view.height}}>{{view.label}}</p>
              {{/if}}
            </div>
          {{/each}}
        </Carousel>
      </template>,
    );
    await waitForInit();
    const wrapper = find('.carousel__itemsWrapper') as HTMLElement;

    await waitUntil(() => wrapper.style.blockSize);
    await click('.cds-aichat-carousel__next-btn');
    const height = wrapper.offsetHeight;
    const shown = find('.carousel__view-active')!;

    shown.scrollTop = 100;
    assert.strictEqual(shown.scrollTop, 100);

    views.value = [...views.value, { label: '', height: '' }];
    await settled();
    await waitForAnimationFrame();
    assert.dom('.carousel__view').exists({ count: 3 });
    assert.strictEqual(shown.scrollTop, 100);
    assert.strictEqual(wrapper.offsetHeight, height, 'an empty one too');

    views.value = views.value.slice(1, 2);
    await settled();
    assert.strictEqual(wrapper.offsetHeight, shown.scrollHeight);
    assert.true(wrapper.offsetHeight >= 600, 'it grows with the smallest one');
  });

  test('views that arrive after it starts are paged, reporting the first', async function (assert) {
    const views = tracked<string[]>([]);
    const changes: number[] = [];
    const onChange = (data: CarouselResponse) =>
      changes.push(data.currentIndex);

    await render(
      <template>
        <Carousel @onChange={{onChange}}>
          {{#each views.value as |label|}}
            <div class="view">{{label}}</div>
          {{/each}}
        </Carousel>
      </template>,
    );

    views.value = ['View 1', 'View 2'];
    await settled();

    assert.dom('.cds-aichat-carousel__indicator').hasText('1 / 2');
    assert.dom(findAll('.view')[1]).hasAttribute('inert');
    assert.deepEqual(changes, [0]);
  });

  test('removing or replacing the view shown shows another, reporting a new index', async function (assert) {
    const views = tracked(['View 1', 'View 2', 'View 3']);
    const changes: number[] = [];
    const onChange = (data: CarouselResponse) =>
      changes.push(data.currentIndex);

    await render(
      <template>
        <Carousel @onChange={{onChange}}>
          {{#each views.value key="@identity" as |label|}}
            <div>{{label}}</div>
          {{/each}}
        </Carousel>
      </template>,
    );
    await waitForInit();
    await click('.cds-aichat-carousel__next-btn');
    await click('.cds-aichat-carousel__next-btn');

    views.value = ['View 1', 'View 2'];
    await settled();

    assert.dom('.cds-aichat-carousel__indicator').hasText('2 / 2');
    assert.dom('.carousel__view-active').hasText('View 2');
    assert.deepEqual(changes, [0, 1, 2, 1]);

    views.value = ['View 1', 'Other'];
    await settled();

    assert.dom('.cds-aichat-carousel__indicator').hasText('2 / 2');
    assert.dom('.carousel__view-active').hasText('Other');
    assert.deepEqual(changes, [0, 1, 2, 1], 'the index is the same');
  });

  test('@currentIndex shows a view that renders later, however late it is set', async function (assert) {
    const views = tracked(['View 1', 'View 2']);
    const index = tracked<number | undefined>(0);
    const changes: number[] = [];
    const onChange = (data: CarouselResponse) =>
      changes.push(data.currentIndex);

    await render(
      <template>
        <Carousel @currentIndex={{index.value}} @onChange={{onChange}}>
          {{#each views.value as |label|}}
            <div>{{label}}</div>
          {{/each}}
        </Carousel>
      </template>,
    );
    await waitForInit();

    index.value = 2;
    await settled();
    assert.dom('.carousel__view-active').hasText('View 2');

    views.value = [...views.value, 'View 3'];
    await settled();
    assert.dom('.carousel__view-active').hasText('View 3');
    assert.deepEqual(changes, [], 'the index asked for is not reported');
  });

  for (const cancel of ["a user's step", 'unsetting it']) {
    test(`${cancel} drops an @currentIndex still to render`, async function (assert) {
      const views = tracked(['View 1', 'View 2']);
      const index = tracked<number | undefined>(3);
      const unset = () => (index.value = undefined);

      await render(
        <template>
          <Carousel @currentIndex={{index.value}}>
            {{#each views.value as |label|}}
              <div>{{label}}</div>
            {{/each}}
          </Carousel>
          <button
            type="button"
            class="unset"
            {{on "click" unset}}
          >unset</button>
        </template>,
      );
      await waitForInit();

      await click(
        cancel === 'unsetting it'
          ? '.unset'
          : '.cds-aichat-carousel__previous-btn',
      );
      const shown = find('.carousel__view-active')?.textContent;

      views.value = [...views.value, 'View 3', 'View 4'];
      await settled();

      assert.dom('.carousel__view-active').hasText(shown ?? '');
    });
  }

  test('reassigning the same @currentIndex leaves the view the user went to', async function (assert) {
    const message = tracked({ citation: 0 });

    await render(
      <template>
        <Carousel @currentIndex={{message.value.citation}}>
          <div>View 1</div>
          <div>View 2</div>
        </Carousel>
      </template>,
    );
    await waitForInit();
    await click('.cds-aichat-carousel__next-btn');

    message.value = { ...message.value };
    await settled();

    assert.dom('.cds-aichat-carousel__indicator').hasText('2 / 2');
  });

  test('@currentIndex moves to a view, and follows later changes', async function (assert) {
    const changes: number[] = [];

    class Host extends Component {
      @tracked index = 2;
      back = () => (this.index = 0);
      onChange = (data: CarouselResponse) => changes.push(data.currentIndex);
      <template>
        <Carousel @currentIndex={{this.index}} @onChange={{this.onChange}}>
          <div>View 1</div>
          <div>View 2</div>
          <div>View 3</div>
        </Carousel>
        <button
          type="button"
          class="back"
          {{on "click" this.back}}
        >back</button>
      </template>
    }

    await render(<template><Host /></template>);
    await waitForInit();
    assert.dom('.cds-aichat-carousel__indicator').hasText('3 / 3');
    assert.deepEqual(changes, [], 'a set index is not reported back');

    await click('.back');
    assert.dom('.cds-aichat-carousel__indicator').hasText('1 / 3');
    assert.deepEqual(changes, [], 'a set index is not reported back');

    await click('.cds-aichat-carousel__next-btn');
    assert.deepEqual(changes, [1], 'a move by the user is reported');
  });

  test('a carousel mounted hidden measures its views once it shows', async function (assert) {
    const changes: number[] = [];

    class Host extends Component {
      @tracked hidden = true;
      show = () => (this.hidden = false);
      onChange = (data: CarouselResponse) => changes.push(data.currentIndex);
      <template>
        <div class="shown">
          <Carousel>
            <div><p>One</p><p>Two</p><p>Three</p><p>Four</p></div>
            <div>View 2</div>
          </Carousel>
        </div>
        <div class="hidden" hidden={{if this.hidden true}}>
          <Carousel @onChange={{this.onChange}}>
            <div><p>One</p><p>Two</p><p>Three</p><p>Four</p></div>
            <div>View 2</div>
          </Carousel>
        </div>
        <button
          type="button"
          class="show"
          {{on "click" this.show}}
        >show</button>
      </template>
    }

    const height = (selector: string) => {
      const wrapper = find(`${selector} .carousel__itemsWrapper`);

      return wrapper instanceof HTMLElement ? wrapper.style.blockSize : '';
    };

    await render(<template><Host /></template>);
    await waitUntil(() => height('.shown'));
    assert.dom('.hidden .carousel__view').doesNotExist('it waits while hidden');
    assert.deepEqual(changes, [], 'and reports nothing');

    await click('.show');
    await waitUntil(() => height('.hidden'));
    assert.strictEqual(
      height('.hidden'),
      height('.shown'),
      'it measures its views as one shown from the start does',
    );
    assert.deepEqual(changes, [0], 'it reports its first view once it shows');
  });
});
