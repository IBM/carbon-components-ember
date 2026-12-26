import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, find, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Component from '@glimmer/component';
import ChainOfThought from '#src/components/ai-chat/chain-of-thought.gts';

module('Integration | Component | ai-chat/ChainOfThought', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders each yielded step, with a static (non-interactive) header when no body is passed', async function (assert) {
    await render(
      <template>
        <ChainOfThought @open={{true}} as |Step|>
          <Step @title="No body" />
          <Step @title="Has body">Body content</Step>
        </ChainOfThought>
      </template>,
    );

    assert.dom('.cds-aichat-chain-of-thought-step').exists({ count: 2 });
    assert
      .dom('.cds-aichat-chain-of-thought-step__static')
      .exists({ count: 1 });
    assert
      .dom('.cds-aichat-chain-of-thought-step__header')
      .exists({ count: 1 });
    assert
      .dom('[role="list"] > .cds-aichat-chain-of-thought-step[role="listitem"]')
      .exists({ count: 2 }, 'the steps are items of a list');
  });

  test('a static step shows its status, hidden from assistive technology', async function (assert) {
    await render(
      <template>
        <ChainOfThought as |Step|>
          <Step @title="Lookup" @status="failure" />
        </ChainOfThought>
      </template>,
    );

    assert
      .dom(
        '.cds-aichat-chain-of-thought-step__static > .cds-aichat-chain-of-thought-step__header-status',
      )
      .hasAttribute('aria-hidden', 'true');
    assert
      .dom('.cds-aichat-chain-of-thought-step__header-status--failure')
      .exists();
  });

  test('numbers the title from @stepNumber, and @labelText overrides it entirely', async function (assert) {
    await render(
      <template>
        <ChainOfThought as |Step|>
          <Step @title="Searching the web" @stepNumber={{1}}>Body</Step>
          <Step
            @title="ignored"
            @labelText="Custom label"
            @stepNumber={{2}}
          >Body</Step>
        </ChainOfThought>
      </template>,
    );

    assert
      .dom('.cds-aichat-chain-of-thought-step__header-title')
      .exists({ count: 2 });
    assert
      .dom(
        '.cds-aichat-chain-of-thought-step:nth-of-type(1) .cds-aichat-chain-of-thought-step__header-title',
      )
      .hasText('1: Searching the web');
    assert
      .dom(
        '.cds-aichat-chain-of-thought-step:nth-of-type(2) .cds-aichat-chain-of-thought-step__header-title',
      )
      .hasText('Custom label');
  });

  test("a title block replaces a step's title", async function (assert) {
    await render(
      <template>
        <ChainOfThought @open={{true}} as |Step|>
          <Step @title="Plain">
            <:title>Read <code>a.ts</code></:title>
          </Step>
          <Step @title="Plain">
            <:title>Read <code>b.ts</code></:title>
            <:default>Body content</:default>
          </Step>
        </ChainOfThought>
      </template>,
    );

    assert
      .dom('.cds-aichat-chain-of-thought-step__static')
      .includesText('Read a.ts')
      .doesNotIncludeText('Plain');
    assert
      .dom('.cds-aichat-chain-of-thought-step [aria-expanded] code')
      .hasText('b.ts');
  });

  test('an uncontrolled step toggles itself on click and calls @onToggle', async function (assert) {
    const calls: boolean[] = [];
    const onToggle = (open: boolean) => calls.push(open);

    await render(
      <template>
        <ChainOfThought as |Step|>
          <Step @title="Step" @onToggle={{onToggle}}>Body</Step>
        </ChainOfThought>
      </template>,
    );

    assert
      .dom('.cds-aichat-chain-of-thought-step__header')
      .hasAttribute('aria-expanded', 'false');

    await click('.cds-aichat-chain-of-thought-step__header');
    assert
      .dom('.cds-aichat-chain-of-thought-step__header')
      .hasAttribute('aria-expanded', 'true');

    await click('.cds-aichat-chain-of-thought-step__header');
    assert
      .dom('.cds-aichat-chain-of-thought-step__header')
      .hasAttribute('aria-expanded', 'false');
    assert.deepEqual(calls, [true, false]);
  });

  test('an uncontrolled step starts open with @open, then toggles itself', async function (assert) {
    await render(
      <template>
        <ChainOfThought as |Step|>
          <Step @title="Step" @open={{true}}>Body</Step>
        </ChainOfThought>
      </template>,
    );

    assert
      .dom('.cds-aichat-chain-of-thought-step__header')
      .hasAttribute('aria-expanded', 'true');

    await click('.cds-aichat-chain-of-thought-step__header');
    assert
      .dom('.cds-aichat-chain-of-thought-step__header')
      .hasAttribute('aria-expanded', 'false');
  });

  test('a step with body content starts collapsed and expands/collapses its content on click', async function (assert) {
    await render(
      <template>
        <ChainOfThought as |Step|>
          <Step @title="Step">Body content</Step>
        </ChainOfThought>
      </template>,
    );

    assert
      .dom('.cds-aichat-chain-of-thought-step__content')
      .hasAttribute('hidden', '', 'starts collapsed');

    await click('.cds-aichat-chain-of-thought-step__header');
    assert
      .dom('.cds-aichat-chain-of-thought-step__content')
      .doesNotHaveAttribute('hidden', 'expands on click');

    await click('.cds-aichat-chain-of-thought-step__header');
    assert
      .dom('.cds-aichat-chain-of-thought-step__content')
      .hasAttribute('hidden', '', 'collapses again on a second click');
  });

  test('a controlled step never toggles itself; @open is the sole source of truth', async function (assert) {
    class State {
      @tracked open = false;
    }
    const state = new State();
    const calls: boolean[] = [];

    class Host extends Component {
      state = state;
      onToggle = (open: boolean) => calls.push(open);
      <template>
        <ChainOfThought @controlled={{true}} as |Step|>
          <Step
            @title="Step"
            @open={{this.state.open}}
            @onToggle={{this.onToggle}}
          >Body</Step>
        </ChainOfThought>
      </template>
    }

    await render(<template><Host /></template>);

    assert
      .dom('.cds-aichat-chain-of-thought-step__header')
      .hasAttribute('aria-expanded', 'false');

    await click('.cds-aichat-chain-of-thought-step__header');
    assert.strictEqual(calls.length, 1, 'still calls onToggle');
    assert.true(calls[0], 'reports the requested next state');
    assert
      .dom('.cds-aichat-chain-of-thought-step__header')
      .hasAttribute(
        'aria-expanded',
        'false',
        'but the DOM state does not change since @open never did',
      );

    state.open = true;
    await settled();
    assert
      .dom('.cds-aichat-chain-of-thought-step__header')
      .hasAttribute('aria-expanded', 'true');
  });

  test('status icons render for success (default), failure, and processing', async function (assert) {
    await render(
      <template>
        <ChainOfThought as |Step|>
          <Step @title="S" @status="success">Body</Step>
          <Step @title="F" @status="failure">Body</Step>
          <Step @title="P" @status="processing">Body</Step>
        </ChainOfThought>
      </template>,
    );

    const steps = document.querySelectorAll(
      '.cds-aichat-chain-of-thought-step',
    );

    assert
      .dom(
        steps[0]?.querySelector(
          '.cds-aichat-chain-of-thought-step__header-status--success',
        ),
      )
      .exists();
    assert
      .dom(
        steps[1]?.querySelector(
          '.cds-aichat-chain-of-thought-step__header-status--failure',
        ),
      )
      .exists();
    assert.dom(steps[2]?.querySelector('.cds--inline-loading')).exists();
    assert
      .dom(steps[2]?.querySelector('.cds--loading svg'))
      .hasAria('label', 'Processing', 'the label names the spinner');
    assert
      .dom(steps[2]?.querySelector('.cds--inline-loading__text'))
      .doesNotExist('as upstream, the spinner shows no text');
  });

  test('the container panel visibility is fully controlled by @open', async function (assert) {
    await render(
      <template>
        <ChainOfThought @open={{false}} @panelId="my-panel">
          <p>content</p>
        </ChainOfThought>
      </template>,
    );

    assert.dom('#my-panel').hasAttribute('hidden');
    assert.dom('#my-panel').hasAttribute('aria-hidden', 'true');
  });

  test('the container calls @onToggle whenever @open changes after initial render', async function (assert) {
    class State {
      @tracked open = false;
    }
    const state = new State();
    const calls: boolean[] = [];

    class Host extends Component {
      state = state;
      onToggle = (open: boolean) => calls.push(open);
      <template>
        <ChainOfThought @open={{this.state.open}} @onToggle={{this.onToggle}}>
          <p>content</p>
        </ChainOfThought>
      </template>
    }

    await render(<template><Host /></template>);
    assert.deepEqual(calls, [], 'not called on initial render');

    state.open = true;
    await settled();
    assert.deepEqual(calls, [true]);

    state.open = false;
    await settled();
    assert.deepEqual(calls, [true, false]);
  });

  test('@onToggle can update tracked state that it reads', async function (assert) {
    class Host extends Component {
      @tracked open = false;
      @tracked log: boolean[] = [];
      show = () => (this.open = true);
      record = (open: boolean) => (this.log = [...this.log, open]);
      <template>
        <p data-test-log>{{this.log.length}}</p>
        <button
          type="button"
          class="show"
          {{on "click" this.show}}
        >show</button>
        <ChainOfThought @open={{this.open}} @onToggle={{this.record}} />
      </template>
    }

    await render(<template><Host /></template>);
    await click('.show');

    assert.dom('[data-test-log]').hasText('1');
  });

  test('a step body is a region labelled by its header', async function (assert) {
    await render(
      <template>
        <ChainOfThought @open={{true}} as |Step|>
          <Step @title="One" @open={{true}}>Body</Step>
        </ChainOfThought>
      </template>,
    );

    const header = find('.cds-aichat-chain-of-thought-step__header');

    assert
      .dom('.cds-aichat-chain-of-thought-step__content')
      .hasAttribute('role', 'region')
      .hasAttribute('aria-labelledby', header?.id ?? '');
  });
});
