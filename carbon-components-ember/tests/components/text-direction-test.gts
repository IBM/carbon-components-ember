import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import FormLabel from '#src/components/form-label.gts';
import LayoutDirection from '#src/components/layout-direction.gts';
import Menu from '#src/components/menu.gts';
import RadioButtonGroup from '#src/components/radio-button/radio-button-group.gts';
import Text from '#src/components/text.gts';
import TextDirection from '#src/components/text-direction.gts';
import TextInput from '#src/components/text-input.gts';

import type { GetTextDirection } from '#src/components/text-direction.gts';

module('Integration | Component | TextDirection', (hooks) => {
  setupRenderingTest(hooks);

  test('renders no element and no whitespace', async function (assert) {
    await render(
      <template>
        <p id="sentence">See <TextDirection @dir="rtl">this</TextDirection>.</p>
      </template>,
    );

    assert.dom('#sentence').hasNoAttribute('dir');
    assert.dom('#sentence *').doesNotExist();
    assert.strictEqual(
      document.querySelector('#sentence')!.textContent,
      'See this.',
    );
  });

  test('a Text with the direction around it has no dir', async function (assert) {
    class State {
      @tracked dir: 'ltr' | 'rtl' = 'rtl';
    }

    const state = new State();

    await render(
      <template>
        <TextDirection @dir={{state.dir}}>
          <Text id="same" @dir="rtl">text</Text>
          <Text id="other" @dir="ltr">text</Text>
          <Text id="auto">text</Text>
        </TextDirection>
        <TextDirection>
          <Text id="auto-in-auto">text</Text>
        </TextDirection>
      </template>,
    );

    assert.dom('#same').hasNoAttribute('dir');
    assert.dom('#other').hasAttribute('dir', 'ltr');
    assert.dom('#auto').hasAttribute('dir', 'auto');
    assert.dom('#auto-in-auto').hasAttribute('dir', 'auto');

    state.dir = 'ltr';
    await settled();

    assert.dom('#same').hasAttribute('dir', 'rtl');
    assert.dom('#other').hasNoAttribute('dir');
  });

  test('a Text keeps its dir where an element in between has its own', async function (assert) {
    await render(
      <template>
        <div dir="rtl">
          <TextDirection @dir="rtl">
            <Text id="direct" @dir="rtl">text</Text>
            <LayoutDirection @dir="ltr">
              <Text id="between" @dir="rtl">text</Text>
            </LayoutDirection>
          </TextDirection>
        </div>
      </template>,
    );

    assert.dom('#direct').hasNoAttribute('dir');
    assert.dom('#between').hasAttribute('dir', 'rtl');
  });

  // Carbon React's own test of `getTextDirection`.
  test('@getTextDirection decides the direction of each Text', async function (assert) {
    const texts: (string | string[])[] = [];

    const getTextDirection: GetTextDirection = (text) => {
      texts.push(text);

      if (text === 'test') {
        return 'auto';
      }

      return text === 'inner' ? 'ltr' : 'rtl';
    };

    await render(
      <template>
        <TextDirection @dir="ltr" @getTextDirection={{getTextDirection}}>
          <Text id="flat">test</Text>
          <Text id="outer">pre<Text id="inner">inner</Text>post</Text>
          <Text id="inherit">inherit <Text id="nested">nested</Text></Text>
        </TextDirection>
      </template>,
    );

    assert.dom('#flat').hasAttribute('dir', 'auto');
    assert.dom('#outer').hasAttribute('dir', 'rtl');
    assert.dom('#inner').hasAttribute('dir', 'ltr');
    assert.dom('#inherit').hasAttribute('dir', 'rtl');
    assert.dom('#nested').hasNoAttribute('dir');

    for (const text of [
      'test',
      ['pre', 'post'],
      'inner',
      'inherit ',
      'nested',
    ]) {
      assert.true(
        texts.some((seen) => JSON.stringify(seen) === JSON.stringify(text)),
        `called with ${JSON.stringify(text)}`,
      );
    }
  });

  test('@getTextDirection gets a text without its indentation', async function (assert) {
    const texts = new Set<string>();

    const getTextDirection: GetTextDirection = (text) => {
      texts.add(JSON.stringify(text));

      return 'rtl';
    };

    // prettier-ignore
    await render(
      <template>
        <TextDirection @getTextDirection={{getTextDirection}}>
          <Text>
            two
            lines
          </Text>
        </TextDirection>
      </template>,
    );

    assert.deepEqual([...texts], ['"two lines"']);
  });

  test('@getTextDirection follows a text and itself as they change', async function (assert) {
    class State {
      @tracked text = 'first';
      @tracked getTextDirection?: GetTextDirection = (text) =>
        text === 'first' ? 'rtl' : 'ltr';
    }

    const state = new State();

    await render(
      <template>
        <TextDirection @getTextDirection={{state.getTextDirection}}>
          <Text id="text">{{state.text}}</Text>
          <TextInput @labelText={{state.text}} id="input" />
        </TextDirection>
      </template>,
    );

    assert.dom('#text').hasAttribute('dir', 'rtl');
    assert.dom('label').hasAttribute('dir', 'rtl');

    state.text = 'second';
    await settled();

    assert.dom('#text').hasAttribute('dir', 'ltr');
    assert.dom('label').hasAttribute('dir', 'ltr');

    state.getTextDirection = undefined;
    await settled();

    assert.dom('#text').hasAttribute('dir', 'auto');
    assert.dom('label').hasAttribute('dir', 'auto');

    state.getTextDirection = () => 'rtl';
    await settled();

    assert.dom('#text').hasAttribute('dir', 'rtl');
    assert.dom('label').hasAttribute('dir', 'rtl');
  });

  test("@getTextDirection decides the direction of components' own texts", async function (assert) {
    const getTextDirection: GetTextDirection = (text) =>
      text === 'Legend' ? 'ltr' : 'auto';

    await render(
      <template>
        <TextDirection @getTextDirection={{getTextDirection}}>
          <RadioButtonGroup @legendText="Legend" @name="group" as |Radio|>
            <Radio @labelText="Option" @value="1" />
          </RadioButtonGroup>
        </TextDirection>
        <RadioButtonGroup
          class="outside"
          @legendText="Legend"
          @name="outside"
          as |Radio|
        >
          <Radio @labelText="Option" @value="1" />
        </RadioButtonGroup>
      </template>,
    );

    assert.dom('fieldset:not(.outside) legend').hasAttribute('dir', 'ltr');
    assert
      .dom('fieldset:not(.outside) .cds--radio-button__label-text')
      .hasAttribute('dir', 'auto');
    assert.dom('.outside legend').hasAttribute('dir', 'auto');
  });

  test('@getTextDirection gets text rendered in pieces as one', async function (assert) {
    const texts = new Set<string>();

    const getTextDirection: GetTextDirection = (text) => {
      texts.add(JSON.stringify(text));

      return 'rtl';
    };

    await render(
      <template>
        <TextDirection @getTextDirection={{getTextDirection}}>
          <TextInput
            @labelText="Label"
            @helperText="Helper"
            @enableCounter={{true}}
            @maxCount={{100}}
          />
        </TextDirection>
      </template>,
    );

    assert.deepEqual([...texts].sort(), ['"0/100"', '"Helper"', '"Label"']);
    assert.dom('.cds--form__helper-text').hasAttribute('dir', 'rtl');
  });

  test("@getTextDirection reaches a component's text inside a Text, and a Text inside that", async function (assert) {
    class State {
      @tracked text = 'outer';
    }

    const state = new State();

    const getTextDirection: GetTextDirection = (text) =>
      text === 'ltr' ? 'ltr' : 'rtl';

    await render(
      <template>
        <TextDirection @dir="rtl" @getTextDirection={{getTextDirection}}>
          <Text @as="div" id="outer">
            {{state.text}}
            <FormLabel>{{state.text}}<Text id="inner">inner</Text></FormLabel>
          </Text>
        </TextDirection>
      </template>,
    );

    assert.dom('#outer').hasNoAttribute('dir');
    assert.dom('label').hasAttribute('dir', 'rtl');
    assert.dom('#inner').hasAttribute('dir', 'rtl');

    state.text = 'ltr';
    await settled();

    assert.dom('#outer').hasAttribute('dir', 'ltr');
    assert.dom('label').hasAttribute('dir', 'ltr');
    assert.dom('#inner').hasAttribute('dir', 'rtl');
  });

  test('@getTextDirection is called again only for a text that changed', async function (assert) {
    class State {
      @tracked inner = 'one';
      @tracked count = 1;
    }

    const state = new State();
    let texts: (string | string[])[] = [];

    const getTextDirection: GetTextDirection = (text) => {
      texts.push(text);

      return 'rtl';
    };

    await render(
      <template>
        <TextDirection @getTextDirection={{getTextDirection}}>
          <Text @as="div">outer<Text>{{state.inner}}</Text><b
            >{{state.count}}</b></Text>
          <FormLabel>label<b>{{state.count}}</b></FormLabel>
        </TextDirection>
      </template>,
    );

    texts = [];
    state.count++;
    await settled();

    assert.deepEqual(texts, []);

    state.inner = 'two';
    await settled();

    assert.deepEqual(texts, ['two']);
  });

  test("a caller's own dir is back once @getTextDirection is gone", async function (assert) {
    class State {
      @tracked getTextDirection?: GetTextDirection = () => 'ltr';
    }

    const state = new State();

    await render(
      <template>
        <TextDirection @getTextDirection={{state.getTextDirection}}>
          <FormLabel dir="rtl">Label</FormLabel>
        </TextDirection>
      </template>,
    );

    assert.dom('label').hasAttribute('dir', 'ltr');

    state.getTextDirection = undefined;
    await settled();

    assert.dom('label').hasAttribute('dir', 'rtl');
  });

  test('@getTextDirection reaches a menu, which renders elsewhere', async function (assert) {
    const getTextDirection: GetTextDirection = () => 'rtl';

    const target = document.createElement('div');

    document.body.append(target);

    try {
      await render(
        <template>
          <TextDirection @getTextDirection={{getTextDirection}}>
            <Menu @label="Menu" @open={{true}} @target={{target}} as |MenuItem|>
              <MenuItem @label="Cut" />
            </Menu>
          </TextDirection>
        </template>,
      );

      assert
        .dom('.cds--menu-item__label', target)
        .hasText('Cut')
        .hasAttribute('dir', 'rtl');
    } finally {
      await clearRender();
      target.remove();
    }
  });
});
