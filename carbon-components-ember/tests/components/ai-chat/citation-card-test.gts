import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  find,
  findAll,
  render,
  rerender,
  triggerEvent,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import CitationCard from '#src/components/ai-chat/citation-card.gts';
import { waitForAnimationFrame } from '../../helpers';

const LONG = Array.from({ length: 600 }, (_, i) => `word${i}`).join(' ');
// Stops the browser following a link a test clicks.
const stop = (event: Event) => event.preventDefault();

module('Integration | Component | ai-chat/CitationCard', (hooks) => {
  setupRenderingTest(hooks);

  hooks.beforeEach(() => document.addEventListener('click', stop));
  hooks.afterEach(() => document.removeEventListener('click', stop));

  test('with a url it is a link to a new tab, labelled with the hostname', async function (assert) {
    await render(
      <template>
        <CitationCard @url="https://example.com/docs/page">
          <:title>Docs</:title>
          <:body><div>Text</div></:body>
        </CitationCard>
      </template>,
    );

    assert
      .dom('a.cds-aichat-citation-card__action')
      .hasAttribute('href', 'https://example.com/docs/page')
      .hasAttribute('target', '_blank')
      .hasAttribute('rel', 'noopener noreferrer')
      .hasText('Docs');
    assert.dom('button').doesNotExist();
    assert.dom('.cds-aichat-citation-card__label').hasText('example.com');
    assert.dom('.cds-aichat-citation-card__icon svg').exists();
    assert
      .dom('.cds-aichat-citation-card__frame')
      .hasClass('cds-aichat-citation-card__frame--interactive');
  });

  test('a source label replaces the hostname', async function (assert) {
    await render(
      <template>
        <CitationCard @url="https://example.com" @sourceLabel="Example docs">
          <:title>Docs</:title>
        </CitationCard>
      </template>,
    );

    assert.dom('.cds-aichat-citation-card__label').hasText('Example docs');
  });

  test('a url that does not parse leaves the label empty', async function (assert) {
    await render(
      <template>
        <CitationCard @url="not a url"><:title>Docs</:title></CitationCard>
      </template>,
    );

    assert.dom('.cds-aichat-citation-card__label').hasText('');
  });

  test('a link reports its index when focused and when clicked', async function (assert) {
    const selected: number[] = [];
    const onSelect = ({ index }: { index: number }) => selected.push(index);

    await render(
      <template>
        <CitationCard
          @index={{3}}
          @url="https://example.com"
          @onSelect={{onSelect}}
        >
          <:title>Docs</:title>
        </CitationCard>
      </template>,
    );

    await triggerEvent('a', 'focus');
    assert.deepEqual(selected, [3], 'focus');

    await triggerEvent('a', 'click');
    assert.deepEqual(selected, [3, 3], 'click');
  });

  test('expandable is a button: a click expands, then selects', async function (assert) {
    const calls: string[] = [];
    const onSelect = ({ index }: { index: number }) =>
      calls.push(`select ${index}`);
    const onExpand = ({ index }: { index: number }) =>
      calls.push(`expand ${index}`);

    await render(
      <template>
        <CitationCard
          @index={{2}}
          @expandable={{true}}
          @sourceLabel="View source"
          @onSelect={{onSelect}}
          @onExpand={{onExpand}}
        >
          <:title>Source</:title>
          <:body><div>Short</div></:body>
        </CitationCard>
      </template>,
    );

    assert.dom('button.cds-aichat-citation-card__action').hasText('Source');
    assert.dom('a').doesNotExist();
    assert.dom('.cds-aichat-citation-card__label').hasText('View source');

    await triggerEvent('button', 'focus');
    assert.deepEqual(calls, ['select 2'], 'focus selects');

    calls.length = 0;
    await triggerEvent('button', 'click');
    assert.deepEqual(calls, ['expand 2', 'select 2'], 'click');
  });

  test('a url wins over expandable', async function (assert) {
    await render(
      <template>
        <CitationCard @url="https://example.com" @expandable={{true}}>
          <:title>Docs</:title>
        </CitationCard>
      </template>,
    );

    assert.dom('a').exists();
    assert.dom('button').doesNotExist();
  });

  test('a card that fits and has no url is static', async function (assert) {
    await render(
      <template>
        <CitationCard @sourceLabel="View source">
          <:title><div>Title</div></:title>
          <:body><div>Short</div></:body>
        </CitationCard>
      </template>,
    );
    // It measures its text in the frame after it renders.
    await waitForAnimationFrame();

    assert.dom('a, button').doesNotExist();
    assert.dom('.cds-aichat-citation-card__label').doesNotExist();
    assert
      .dom('.cds-aichat-citation-card__frame')
      .doesNotHaveClass('cds-aichat-citation-card__frame--interactive');
  });

  test('text that does not fit makes the card expandable', async function (assert) {
    await render(
      <template>
        <CitationCard @sourceLabel="View source">
          <:title><div>Title</div></:title>
          <:body><div>{{LONG}}</div></:body>
        </CitationCard>
      </template>,
    );

    await waitUntil(() => find('button.cds-aichat-citation-card__action'));

    assert.dom('.cds-aichat-citation-card__label').hasText('View source');
    assert.dom('.cds-aichat-citation-card__icon svg').exists();
  });

  test('an element the body renders later is measured too, as upstream re-observes its slot', async function (assert) {
    const lines = tracked<string[]>([]);

    await render(
      <template>
        <CitationCard>
          <:title><div>Title</div></:title>
          <:body>
            <div>First</div>
            {{#if lines.value.length}}
              <div>
                {{#each lines.value as |line|}}<div>{{line}}</div>{{/each}}
              </div>
            {{/if}}
          </:body>
        </CitationCard>
      </template>,
    );
    await waitForAnimationFrame();
    assert.dom('button').doesNotExist('one line fits');

    lines.value = ['2', '3', '4', '5', '6', '7', '8', '9'];
    await waitUntil(() => find('button.cds-aichat-citation-card__action'), {
      timeoutMessage: 'nine lines overflow',
    });

    // Five lines fit exactly, and the clamped box keeps its size, so only the
    // element that shrank can tell.
    lines.value = ['2', '3', '4', '5'];
    await waitUntil(() => !find('button'), {
      timeoutMessage: 'five lines fit',
    });
    assert.dom('button').doesNotExist();
  });

  test('it notices its clamped text growing past the last line, and shrinking back', async function (assert) {
    // The clamped box, and what's in it, keep their size in Chrome and
    // Firefox, as streamed text does past the fifth line.
    const lines = tracked(['1', '2', '3', '4', '5']);

    await render(
      <template>
        <CitationCard>
          <:title><div>Title</div></:title>
          <:body>
            <div>{{#each lines.value as |line|}}<div
                >{{line}}</div>{{/each}}</div>
          </:body>
        </CitationCard>
      </template>,
    );
    await waitForAnimationFrame();
    assert.dom('button').doesNotExist('five lines fit');

    lines.value = ['1', '2', '3', '4', '5', '6', '7'];
    await rerender();
    await waitForAnimationFrame();
    assert.dom('button.cds-aichat-citation-card__action').exists();

    lines.value = ['1', '2', '3', '4', '5'];
    await rerender();
    await waitForAnimationFrame();
    assert.dom('button').doesNotExist('five lines fit again');
  });

  test("a footer without a label is as tall as one with it, as upstream's", async function (assert) {
    await render(
      <template>
        <CitationCard>
          <:title><div>Static</div></:title>
          <:body><div>Short</div></:body>
        </CitationCard>
        <CitationCard @url="https://example.com" @sourceLabel="View source">
          <:title><div>Link</div></:title>
        </CitationCard>
      </template>,
    );
    await waitForAnimationFrame();

    const [empty, labelled] = findAll('.cds-aichat-citation-card__footer').map(
      (footer) => footer.getBoundingClientRect().height,
    );

    assert.dom('.cds-aichat-citation-card__label').exists({ count: 1 });
    assert.strictEqual(empty, labelled);
  });

  test('@selected marks the card', async function (assert) {
    await render(
      <template>
        <CitationCard @selected={{true}}><:title>A</:title></CitationCard>
      </template>,
    );

    assert
      .dom('.cds-aichat-citation-card__frame')
      .hasClass('cds-aichat-citation-card--selected');
  });
});
