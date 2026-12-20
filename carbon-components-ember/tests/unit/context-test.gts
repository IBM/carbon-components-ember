import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import {
  Context,
  ContextBridge,
  ContextConsumer,
  ContextProvider,
} from '#src/utils/context.ts';

const TestContext = new Context<string>('Test');

class Provide extends Component<{
  Args: { value: string };
  Blocks: { default: [] };
}> {
  provider = new ContextProvider(TestContext, () => this.args.value);

  <template>
    {{~this.provider.start~}}
    {{~yield~}}
    {{~this.provider.end~}}
  </template>
}

class Read extends Component<{ Element: HTMLSpanElement }> {
  consumer = new ContextConsumer(TestContext);

  get value() {
    return this.consumer.value ?? 'none';
  }

  <template>
    {{~this.consumer.marker~}}
    <span ...attributes>{{this.value}}</span>
  </template>
}

class Elsewhere extends Component<{
  Args: { to: HTMLElement };
  Blocks: { default: [] };
}> {
  bridge = new ContextBridge();

  <template>
    {{~this.bridge.outer~}}
    {{#in-element @to insertBefore=null}}
      {{~(this.bridge.start)~}}
      {{~yield~}}
      {{~(this.bridge.end)~}}
    {{/in-element}}
  </template>
}

const moveTo = modifier((element: HTMLElement, [to]: [HTMLElement]) => {
  to.append(element);
});

class Moved extends Component<{
  Element: HTMLDivElement;
  Args: { to: HTMLElement };
  Blocks: { default: [] };
}> {
  bridge = new ContextBridge();

  <template>
    {{~this.bridge.outer~}}
    <div ...attributes {{moveTo @to}}>
      {{~(this.bridge.start)~}}
      {{~yield~}}
    </div>
  </template>
}

module('Unit | Utility | context', function (hooks) {
  setupRenderingTest(hooks);

  test('reads the nearest provider, past a scope that ended', async function (assert) {
    await render(
      <template>
        <Provide @value="outer">
          <div>
            <Provide @value="closed"><Read data-test-closed /></Provide>
            <Read data-test-after />
          </div>
        </Provide>
        <Read data-test-outside />
      </template>,
    );

    assert.dom('[data-test-closed]').hasText('closed');
    assert.dom('[data-test-after]').hasText('outer');
    assert.dom('[data-test-outside]').hasText('none');
  });

  test('follows the provided value', async function (assert) {
    const value = tracked('one');

    await render(
      <template>
        <Provide @value={{value.value}}><Read /></Provide>
      </template>,
    );

    assert.dom('span').hasText('one');

    value.value = 'two';
    await settled();

    assert.dom('span').hasText('two');
  });

  test('a bridge carries the providers into a block rendered elsewhere, and only into it', async function (assert) {
    const container = document.createElement('div');

    document.body.append(container);

    try {
      await render(
        <template>
          <Provide @value="outer">
            <Elsewhere @to={{container}}><Read data-test-inside /></Elsewhere>
          </Provide>
          {{#in-element container insertBefore=null}}
            <Read data-test-after />
          {{/in-element}}
        </template>,
      );

      assert.dom('[data-test-inside]', container).hasText('outer');
      assert.dom('[data-test-after]', container).hasText('none');
    } finally {
      container.remove();
    }
  });

  test('a bridge carries the providers into an element moved elsewhere', async function (assert) {
    const container = document.createElement('div');
    const shown = tracked(false);

    document.body.append(container);

    try {
      await render(
        <template>
          <Provide @value="outer">
            <Moved @to={{container}}>
              {{#if shown.value}}<Read />{{/if}}
            </Moved>
          </Provide>
        </template>,
      );

      shown.value = true;
      await settled();

      assert.dom('span', container).hasText('outer');
    } finally {
      container.remove();
    }
  });
});
