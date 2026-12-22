import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  find,
  findAll,
  render,
  rerender,
  triggerEvent,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import ConversationalSearchShell from '#src/components/ai-chat/conversational-search-shell.gts';

import type {
  CitationToggleEventDetail,
  CitationsSelectEventDetail,
} from '#src/components/ai-chat/conversational-search-shell.gts';

const CARDS = [0, 1, 2];
// Stops the browser following a link a test clicks.
const stop = (event: Event) => event.preventDefault();

module(
  'Integration | Component | ai-chat/ConversationalSearchShell',
  (hooks) => {
    setupRenderingTest(hooks);

    let originalMatchMedia: typeof window.matchMedia;

    // Reduced motion makes the carousel's slide changes synchronous, as in its
    // own tests.
    hooks.beforeEach(function () {
      document.addEventListener('click', stop);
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
      document.removeEventListener('click', stop);
      window.matchMedia = originalMatchMedia;
    });

    test('it renders the answer, the answer error and the citations', async function (assert) {
      await render(
        <template>
          <ConversationalSearchShell @citationsOpen={{true}}>
            <:default>Answer</:default>
            <:answerError><p class="error">Failed</p></:answerError>
            <:citations><p class="source">Source</p></:citations>
          </ConversationalSearchShell>
        </template>,
      );

      assert
        .dom('.cds-aichat-conversational-search-shell__answer')
        .hasText('Answer');
      assert.dom('.error').hasText('Failed');
      assert.dom('.source').isVisible();
    });

    test('the toggle shows only with @showCitationsToggle', async function (assert) {
      const show = tracked(false);

      await render(
        <template>
          <ConversationalSearchShell @showCitationsToggle={{show.value}} />
        </template>,
      );

      assert.dom('button').doesNotExist();

      show.value = true;
      await rerender();
      assert.dom('button').exists();
    });

    test('the toggle has a gray Tag, the default labels and a chevron for its state', async function (assert) {
      const open = tracked(false);

      await render(
        <template>
          <ConversationalSearchShell
            @showCitationsToggle={{true}}
            @citationsOpen={{open.value}}
          >
            <:citations>Source</:citations>
          </ConversationalSearchShell>
        </template>,
      );

      const toggle = '.cds-aichat-conversational-search-shell__toggle';

      assert
        .dom(toggle)
        .hasAttribute('aria-label', 'Toggle citations')
        .hasAttribute('aria-expanded', 'false');
      assert
        .dom(`${toggle} .cds--tag.cds--tag--gray.cds--tag--md`)
        .hasText('Citations');

      const closedIcon = find(`${toggle} svg`)!.innerHTML;

      open.value = true;
      await rerender();
      assert.dom(toggle).hasAttribute('aria-expanded', 'true');
      assert.notStrictEqual(
        find(`${toggle} svg`)!.innerHTML,
        closedIcon,
        'the chevron flips',
      );
    });

    test('the toggle controls the citations region, hidden while closed', async function (assert) {
      const open = tracked(false);

      await render(
        <template>
          <ConversationalSearchShell
            @showCitationsToggle={{true}}
            @citationsOpen={{open.value}}
          >
            <:citations>Source</:citations>
          </ConversationalSearchShell>
        </template>,
      );

      const controls = find(
        '.cds-aichat-conversational-search-shell__toggle',
      )!.getAttribute('aria-controls')!;

      assert
        .dom(`#${controls}`)
        .hasClass('cds-aichat-conversational-search-shell__citations');
      assert.dom(`#${controls}`).hasAttribute('hidden');

      open.value = true;
      await rerender();
      assert.dom(`#${controls}`).doesNotHaveAttribute('hidden');
      assert.dom(`#${controls}`).hasText('Source');
    });

    test('clicking the toggle requests the opposite state and does not change it', async function (assert) {
      const open = tracked(false);
      const requests: CitationToggleEventDetail[] = [];

      const onToggle = (detail: CitationToggleEventDetail) => {
        requests.push(detail);
      };

      await render(
        <template>
          <ConversationalSearchShell
            @showCitationsToggle={{true}}
            @citationsOpen={{open.value}}
            @onCitationsToggle={{onToggle}}
          />
        </template>,
      );

      await click('button');
      assert.deepEqual(requests, [{ open: true }]);
      assert
        .dom('button')
        .hasAttribute('aria-expanded', 'false', 'host owns it');

      open.value = true;
      await rerender();
      await click('button');
      assert.deepEqual(requests, [{ open: true }, { open: false }]);
    });

    test('@citationsLabel and @toggleLabel replace the defaults', async function (assert) {
      await render(
        <template>
          <ConversationalSearchShell
            @showCitationsToggle={{true}}
            @citationsLabel="Sources"
            @toggleLabel="Show sources"
          />
        </template>,
      );

      assert
        .dom('.cds-aichat-conversational-search-shell__toggle')
        .hasAttribute('aria-label', 'Show sources')
        .hasText('Sources');
    });

    test('a card marks itself selected from @selectedCitationIndex', async function (assert) {
      const selected = tracked<number | undefined>(1);

      await render(
        <template>
          <ConversationalSearchShell
            @citationsOpen={{true}}
            @selectedCitationIndex={{selected.value}}
          >
            <:citations as |CitationCard|>
              {{#each CARDS as |index|}}
                <CitationCard @index={{index}}>
                  <:title>Card {{index}}</:title>
                </CitationCard>
              {{/each}}
            </:citations>
          </ConversationalSearchShell>
        </template>,
      );

      const picked = () =>
        [...findAll('.cds-aichat-citation-card--selected')].map((card) =>
          card.textContent.trim(),
        );

      assert.deepEqual(picked(), ['Card 1']);

      selected.value = 2;
      await rerender();
      assert.deepEqual(picked(), ['Card 2']);

      selected.value = undefined;
      await rerender();
      assert.deepEqual(picked(), [], 'nothing is selected');
    });

    test("a card's own @selected wins over the shell's selection", async function (assert) {
      await render(
        <template>
          <ConversationalSearchShell
            @citationsOpen={{true}}
            @selectedCitationIndex={{1}}
          >
            <:citations as |CitationCard|>
              <CitationCard @index={{0}} @selected={{true}}>
                <:title>Card 0</:title>
              </CitationCard>
              <CitationCard @index={{1}} @selected={{false}}>
                <:title>Card 1</:title>
              </CitationCard>
            </:citations>
          </ConversationalSearchShell>
        </template>,
      );

      assert.deepEqual(
        [...findAll('.cds-aichat-citation-card--selected')].map((card) =>
          card.textContent.trim(),
        ),
        ['Card 0'],
      );
    });

    test('a card selected by a click requests its index, unless it is selected already', async function (assert) {
      const requests: CitationsSelectEventDetail[] = [];

      const onSelect = (detail: CitationsSelectEventDetail) => {
        requests.push(detail);
      };

      await render(
        <template>
          <ConversationalSearchShell
            @citationsOpen={{true}}
            @selectedCitationIndex={{1}}
            @onCitationsSelect={{onSelect}}
          >
            <:citations as |CitationCard|>
              {{#each CARDS as |index|}}
                <CitationCard @index={{index}} @url="https://example.com">
                  <:title>Card {{index}}</:title>
                </CitationCard>
              {{/each}}
            </:citations>
          </ConversationalSearchShell>
        </template>,
      );

      const cards = findAll('a');

      await triggerEvent(cards[2]!, 'click');
      assert.deepEqual(requests, [{ index: 2 }]);

      await triggerEvent(cards[0]!, 'focus');
      assert.deepEqual(requests, [{ index: 2 }, { index: 0 }]);

      await triggerEvent(cards[1]!, 'click');
      assert.strictEqual(
        requests.length,
        2,
        'the selected one asks for nothing',
      );
    });

    test('a card still calls its own @onSelect', async function (assert) {
      const own: number[] = [];
      const onSelect = ({ index }: { index: number }) => own.push(index);

      await render(
        <template>
          <ConversationalSearchShell @citationsOpen={{true}}>
            <:citations as |CitationCard|>
              <CitationCard
                @index={{4}}
                @url="https://example.com"
                @onSelect={{onSelect}}
              ><:title>Card</:title></CitationCard>
            </:citations>
          </ConversationalSearchShell>
        </template>,
      );

      await triggerEvent('a', 'click');
      assert.deepEqual(own, [4]);
    });

    test('the carousel shows the selected citation and requests the one a slide change picks', async function (assert) {
      const selected = tracked(0);
      const requests: CitationsSelectEventDetail[] = [];

      const onSelect = (detail: CitationsSelectEventDetail) => {
        requests.push(detail);
        selected.value = detail.index;
      };

      await render(
        <template>
          <ConversationalSearchShell
            @citationsOpen={{true}}
            @selectedCitationIndex={{selected.value}}
            @onCitationsSelect={{onSelect}}
          >
            <:citations as |CitationCard Carousel|>
              <Carousel @previousBtnText="Previous" @nextBtnText="Next">
                {{#each CARDS as |index|}}
                  <CitationCard @index={{index}}>
                    <:title><div>Card {{index}}</div></:title>
                  </CitationCard>
                {{/each}}
              </Carousel>
            </:citations>
          </ConversationalSearchShell>
        </template>,
      );

      await waitUntil(() => find('.carousel__view'));
      assert.dom('.cds-aichat-carousel__indicator').hasText('1 / 3');
      assert.deepEqual(requests, [], 'mounting asks for nothing');

      await click('.cds-aichat-carousel__next-btn');
      assert.deepEqual(requests, [{ index: 1 }]);
      assert.dom('.cds-aichat-carousel__indicator').hasText('2 / 3');
      assert.dom('.cds-aichat-citation-card--selected').hasText('Card 1');

      // The host moves the selection: the carousel follows, asking for nothing.
      selected.value = 2;
      await rerender();
      assert.dom('.cds-aichat-carousel__indicator').hasText('3 / 3');
      assert.deepEqual(requests, [{ index: 1 }]);
    });

    test('a card that turns interactive keeps the classes the carousel gives its slides', async function (assert) {
      const expandable = tracked(false);

      await render(
        <template>
          <ConversationalSearchShell
            @citationsOpen={{true}}
            @selectedCitationIndex={{0}}
          >
            <:citations as |CitationCard Carousel|>
              <Carousel @previousBtnText="Previous" @nextBtnText="Next">
                {{#each CARDS as |index|}}
                  <CitationCard
                    @index={{index}}
                    @expandable={{expandable.value}}
                  >
                    <:title><div>Card {{index}}</div></:title>
                  </CitationCard>
                {{/each}}
              </Carousel>
            </:citations>
          </ConversationalSearchShell>
        </template>,
      );

      await waitUntil(() => find('.carousel__view'));

      // No slide change follows, so the carousel doesn't add them again.
      expandable.value = true;
      await rerender();

      assert.strictEqual(
        findAll('.cds-aichat-citation-card__frame.carousel__view').length,
        3,
      );
      assert
        .dom('.carousel__view-active')
        .hasClass('cds-aichat-citation-card__frame--interactive');
      assert.dom('.carousel__view-active').includesText('Card 0');
    });

    test('with no selection, the carousel requests its first citation once it shows', async function (assert) {
      const open = tracked(false);
      const requests: CitationsSelectEventDetail[] = [];

      const onSelect = (detail: CitationsSelectEventDetail) => {
        requests.push(detail);
      };

      await render(
        <template>
          <ConversationalSearchShell
            @citationsOpen={{open.value}}
            @onCitationsSelect={{onSelect}}
          >
            <:citations as |CitationCard Carousel|>
              <Carousel @previousBtnText="Previous" @nextBtnText="Next">
                {{#each CARDS as |index|}}
                  <CitationCard @index={{index}}>
                    <:title><div>Card {{index}}</div></:title>
                    <:body><div>One</div><div>Two</div><div>Three</div><div
                      >Four</div></:body>
                  </CitationCard>
                {{/each}}
              </Carousel>
            </:citations>
          </ConversationalSearchShell>
        </template>,
      );

      assert.dom('.carousel__view').doesNotExist('closed, it waits');
      assert.deepEqual(requests, []);

      open.value = true;
      await rerender();
      await waitUntil(() => find('.carousel__view'));
      assert.dom('.cds-aichat-carousel__indicator').hasText('1 / 3');
      assert.deepEqual(requests, [{ index: 0 }], 'as upstream reports it');

      const wrapper = find('.carousel__itemsWrapper') as HTMLElement;
      const view = find('.carousel__view') as HTMLElement;

      await waitUntil(() => wrapper.style.blockSize);
      // A view fills the carousel, so compare what's in it; 1px for rounding.
      assert.true(
        wrapper.offsetHeight + 1 >= view.scrollHeight,
        'its first card fits',
      );
    });
  },
);
