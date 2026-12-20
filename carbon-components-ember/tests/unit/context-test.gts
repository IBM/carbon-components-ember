import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, render, settled } from '@ember/test-helpers';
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

  test("a lookup stops where an earlier one walked, so siblings don't walk each other", async function (assert) {
    const rows = Array.from({ length: 100 }, (_, i) => i);
    const descriptor = Object.getOwnPropertyDescriptor(
      Node.prototype,
      'previousSibling',
    )!;
    let reads = 0;

    Object.defineProperty(Node.prototype, 'previousSibling', {
      configurable: true,
      get(this: Node): Node | null {
        reads++;

        return descriptor.get!.call(this) as Node | null;
      },
    });

    try {
      await render(
        <template>
          <Provide @value="outer">
            {{#each rows}}<div><Read /></div>{{/each}}
          </Provide>
        </template>,
      );
    } finally {
      Object.defineProperty(Node.prototype, 'previousSibling', descriptor);
    }

    assert.dom('span').exists({ count: 100 });
    assert.dom('span:last-of-type').hasText('outer');
    // Walking every earlier row would be about 5,000.
    assert.true(reads < 500, `${reads} sibling reads`);
  });

  test('a lookup that reaches an element moved to another parent walks on from there', async function (assert) {
    const target = tracked<HTMLElement | undefined>(undefined);

    await render(
      <template>
        <Provide @value="a"><div><span id="moved"></span><Read
              data-test-a
            /></div></Provide>
        <Provide @value="b"><div id="b"></div></Provide>
        {{#if target.value}}
          {{#in-element target.value insertBefore=null}}<Read
              data-test-b
            />{{/in-element}}
        {{/if}}
      </template>,
    );
    assert.dom('[data-test-a]').hasText('a');

    const b = find('#b') as HTMLElement;

    b.append(find('#moved')!);
    target.value = b;
    await settled();

    assert.dom('[data-test-b]').hasText('b');
  });

  test('a lookup after its subtree moved under another provider finds that one', async function (assert) {
    const shown = tracked(false);

    await render(
      <template>
        <Provide @value="a"><div id="subtree"><Read data-test-first />{{#if
              shown.value
            }}<Read data-test-later />{{/if}}</div></Provide>
        <Provide @value="b"><div id="b"></div></Provide>
      </template>,
    );
    assert.dom('[data-test-first]').hasText('a');

    find('#b')!.append(find('#subtree')!);
    shown.value = true;
    await settled();

    assert.dom('[data-test-later]').hasText('b');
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
