import { module, test } from 'qunit';
import { setupApplicationTest, setupRenderingTest } from 'ember-qunit';
import {
  click,
  find,
  render,
  rerender,
  settled,
  triggerEvent,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Tag from '#src/components/tag.gts';
import { Add } from '#src/icons.ts';
import {
  setupRoutes,
  SizeProbe,
  visitWith,
  waitForAnimationFrame,
} from '../helpers';

import type { RenderingTestContext } from '@ember/test-helpers/setup-rendering-context';

module('Integration | Component | Tag', (hooks) => {
  setupRenderingTest(hooks);

  test('should render with the given type', async function (assert) {
    await render(
      <template>
        <Tag @type="red">Tag content</Tag>
      </template>,
    );

    assert.dom('.cds--tag').exists();
    assert.dom('.cds--tag').hasClass('cds--tag--red');
    assert.dom('.cds--tag__label').hasText('Tag content');
  });

  test('@type can be left out, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Tag>Tag content</Tag>
      </template>,
    );

    assert.dom('.cds--tag').hasAttribute('class', 'cds--tag');
  });

  test('@as renders another element, a button with type="button"', async function (assert) {
    const as = tracked<'button' | 'section'>('button');

    await render(
      <template>
        <Tag @type="red" @as={{as.value}}>Tag content</Tag>
      </template>,
    );

    assert.dom('button.cds--tag').hasAttribute('type', 'button');

    as.value = 'section';
    await rerender();
    assert.dom('section.cds--tag').doesNotHaveAttribute('type');
  });

  test('without @as it is a div', async function (assert) {
    await render(
      <template>
        <Tag @type="red">Tag content</Tag>
      </template>,
    );

    assert.dom('div.cds--tag').doesNotHaveAttribute('type');
  });

  test('with @as, @href goes on the element itself, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Tag @type="red" @as="button" @href="/x">Tag content</Tag>
      </template>,
    );

    assert.dom('button.cds--tag').hasText('Tag content');
    assert.dom('.cds--tag a').doesNotExist();

    await render(
      <template>
        <Tag @type="red" @as="a" @href="/x" target="_blank">Tag content</Tag>
      </template>,
    );

    assert
      .dom('a.cds--tag')
      .hasAttribute('href', '/x')
      .hasAttribute('target', '_blank')
      .hasText('Tag content');
    assert.dom('.cds--tag a').doesNotExist();
  });

  test('should render the high-contrast and outline types', async function (assert) {
    await render(
      <template>
        <Tag @type="high-contrast">Tag content</Tag>
      </template>,
    );
    assert.dom('.cds--tag').hasClass('cds--tag--high-contrast');

    await render(
      <template>
        <Tag @type="outline">Tag content</Tag>
      </template>,
    );
    assert.dom('.cds--tag').hasClass('cds--tag--outline');
  });

  test('should generate a default id', async function (assert) {
    await render(
      <template>
        <Tag @type="red">Tag content</Tag>
      </template>,
    );

    assert.dom('.cds--tag').hasAttribute('id', /^tag-/);
  });

  test('should use the provided id', async function (assert) {
    await render(
      <template>
        <Tag @type="red" @id="my-tag">Tag content</Tag>
      </template>,
    );

    assert.dom('.cds--tag').hasAttribute('id', 'my-tag');
  });

  test('should apply the disabled class', async function (assert) {
    await render(
      <template>
        <Tag @type="red" @disabled={{true}}>Tag content</Tag>
      </template>,
    );

    assert.dom('.cds--tag').hasClass('cds--tag--disabled');
  });

  test('should apply the size classes', async function (assert) {
    await render(
      <template>
        <Tag @type="red" @size="lg">Tag content</Tag>
      </template>,
    );

    assert.dom('.cds--tag').hasClass('cds--tag--lg');
    assert.dom('.cds--tag').hasClass('cds--layout--size-lg');
  });

  test('should render a renderIcon component', async function (assert) {
    await render(
      <template>
        <Tag @type="red" @renderIcon={{Add}}>Tag content</Tag>
      </template>,
    );

    assert.dom('.cds--tag__custom-icon svg').exists();
    assert.dom('.cds--tag__custom-icon svg').hasAttribute('width', '16');
    assert.dom('.cds--tag__custom-icon svg').hasAttribute('height', '16');
  });

  test('@renderIcon takes any icon component, and gives it no @size, as in Carbon React', async function (assert) {
    await render(
      <template>
        <Tag id="plain" @type="red" @renderIcon={{SizeProbe}}>Tag content</Tag>
        <Tag id="link" @type="red" @href="#docs" @renderIcon={{SizeProbe}}>
          Tag content
        </Tag>
      </template>,
    );

    assert
      .dom('#plain .cds--tag__custom-icon svg')
      .hasAttribute('data-size', 'none');
    assert
      .dom('#link a.cds--ember-tag__link .cds--tag__custom-icon svg')
      .hasAttribute('data-size', 'none');
  });

  test('positions the custom icon inside its wrapper under real Carbon styles', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <Tag @type="red" @renderIcon={{Add}}>Tag content</Tag>
      </template>,
    );
    await waitForAnimationFrame();

    const wrapper = find('.cds--tag__custom-icon') as HTMLElement;
    const svg = wrapper.querySelector('svg') as SVGElement;
    const wrapperRect = wrapper.getBoundingClientRect();
    const svgRect = svg.getBoundingClientRect();

    assert.strictEqual(
      getComputedStyle(svg).marginRight,
      '0px',
      'the icon has no default margin pushing it out of its 16px box',
    );
    assert.true(
      svgRect.width <= wrapperRect.width &&
        svgRect.height <= wrapperRect.height,
      'the icon fits inside its wrapper instead of overflowing it',
    );
  });

  test('should not render the icon wrapper for the sm size', async function (assert) {
    await render(
      <template>
        <Tag @type="red" @size="sm" @renderIcon={{Add}}>Tag content</Tag>
      </template>,
    );

    assert.dom('.cds--tag__custom-icon').doesNotExist();
  });

  test('renders an AI label in its decorator block', async function (assert) {
    await render(
      <template>
        <Tag @type="red">
          <:default>Tag content</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </Tag>
      </template>,
    );

    assert
      .dom('.cds--tag__decorator .cds--ai-label__button')
      .hasClass('cds--ai-label__button--sm')
      .hasClass(
        'cds--ai-label__button--inline',
        'the yielded AI label is small and inline, as in Carbon React',
      );
  });

  test("an <a> or <button> shows no decorator, so its AI label's button is not inside it", async function (assert) {
    const as = tracked<'a' | 'button' | undefined>(undefined);

    await render(
      <template>
        <Tag @type="red" @as={{as.value}}>
          <:default>Tag content</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </Tag>
      </template>,
    );
    assert.dom('div.cds--tag .cds--tag__decorator').exists();

    for (const tag of ['a', 'button'] as const) {
      as.value = tag;
      await settled();
      assert.dom(`${tag}.cds--tag`).exists();
      assert
        .dom('.cds--tag .cds--tag__decorator')
        .doesNotExist(`no decorator in the ${tag}`);
    }
  });

  test('should set title on label from text content', async function (assert) {
    await render(
      <template>
        <Tag @type="red">Tag content</Tag>
      </template>,
    );

    assert.dom('.cds--tag__label').hasAttribute('title', 'Tag content');
  });

  test("the label's title follows its text", async function (assert) {
    const name = tracked('First name');

    await render(
      <template>
        <Tag @type="red">{{name.value}}</Tag>
      </template>,
    );

    name.value = 'Second name';
    await settled();
    assert.dom('.cds--tag__label').hasAttribute('title', 'Second name');

    name.value = '';
    await settled();
    assert.dom('.cds--tag__label').doesNotHaveAttribute('title');
  });

  test('should use provided @title when specified', async function (assert) {
    await render(
      <template>
        <Tag @type="red" @title="Custom Title">Tag content</Tag>
      </template>,
    );

    assert.dom('.cds--tag__label').hasAttribute('title', 'Custom Title');
  });

  test('a label that is cut off shows in a definition tooltip, opened by a press rather than hover', async function (assert) {
    const label = 'Tag content with a long text description that goes on';

    await render(
      <template>
        <Tag @type="red">{{label}}</Tag>
      </template>,
    );
    await waitUntil(() => find('.cds--definition--tooltip--tag'));

    assert
      .dom(
        '.cds--definition--tooltip--tag .cds--definition-term .cds--tag__label',
      )
      .hasText(label);
    assert.dom('.cds--definition-tooltip').hasText(label);
    const term = '.cds--definition-term';

    await triggerEvent('.cds--definition--tooltip--tag', 'mouseenter');
    assert.dom(term).hasAttribute('aria-expanded', 'false');
    await triggerEvent(term, 'mousedown', { button: 0 });
    assert.dom(term).hasAttribute('aria-expanded', 'true');
  });

  test('the tooltip goes once the label fits', async function (assert) {
    const label = tracked(
      'Tag content with a long text description that goes on',
    );

    await render(
      <template>
        <Tag @type="red">{{label.value}}</Tag>
      </template>,
    );
    await waitUntil(() => find('.cds--definition--tooltip--tag'));

    label.value = 'Tag content';
    await settled();
    await waitUntil(() => !find('.cds--definition--tooltip--tag'));
    assert.dom('.cds--tag > .cds--tag__label').hasText('Tag content');
  });

  test('@tabIndex goes on the tooltip trigger while the label is cut off', async function (assert) {
    const label = tracked(
      'Tag content with a long text description that goes on',
    );

    await render(
      <template>
        <Tag @type="red" @tabIndex={{0}}>{{label.value}}</Tag>
      </template>,
    );
    await waitUntil(() => find('.cds--definition--tooltip--tag'));

    assert.dom('.cds--tag').doesNotHaveAttribute('tabindex');
    assert.dom('.cds--definition-term').hasAttribute('tabindex', '0');

    label.value = 'Tag content';
    await settled();
    await waitUntil(() => !find('.cds--definition--tooltip--tag'));
    assert.dom('.cds--tag').hasAttribute('tabindex', '0');
  });

  test('@tabIndex stays on a cut-off tag once it links, as its label gets no tooltip', async function (assert) {
    const href = tracked<string | undefined>(undefined);

    await render(
      <template>
        <Tag @type="red" @tabIndex={{0}} @href={{href.value}}>
          Tag content with a long text description that goes on
        </Tag>
      </template>,
    );
    await waitUntil(() => find('.cds--definition--tooltip--tag'));

    href.value = '#tags';
    await settled();
    assert.dom('.cds--definition--tooltip--tag').doesNotExist();
    assert.dom('.cds--tag').hasAttribute('tabindex', '0');
  });

  test('a cut-off label in an <a> or <button> gets no tooltip, so no button sits inside it, and @tabIndex stays on the tag', async function (assert) {
    const as = tracked<'a' | 'button' | undefined>(undefined);

    await render(
      <template>
        <Tag
          @type="red"
          @tabIndex={{0}}
          @as={{as.value}}
          @href={{if (eq as.value "a") "#tags"}}
        >
          Tag content with a long text description that goes on
        </Tag>
      </template>,
    );
    await waitUntil(() => find('.cds--definition--tooltip--tag'));

    for (const tag of ['a', 'button'] as const) {
      as.value = tag;
      await settled();
      assert.dom(`${tag}.cds--tag`).hasAttribute('tabindex', '0');
      assert
        .dom('.cds--tag button')
        .doesNotExist(`no button inside the ${tag}`);
    }
  });

  test('the tooltip shows the block, and follows it while it stays cut off', async function (assert) {
    const label = tracked(
      'Tag content with a long text description that goes on',
    );

    await render(
      <template>
        <Tag @type="red" id="tag" class="extra" @title="Tag title">
          <em>{{label.value}}</em>
        </Tag>
      </template>,
    );
    await waitUntil(() => find('.cds--definition--tooltip--tag'));

    assert.dom('.cds--definition-tooltip em').hasText(label.value);
    assert.dom('#tag').hasClass('cds--tag').hasClass('extra');
    assert
      .dom('.cds--definition-term .cds--tag__label')
      .hasAttribute('title', 'Tag title');

    label.value = 'Another tag content with a long text description';
    await settled();
    assert.dom('.cds--definition-tooltip em').hasText(label.value);
  });

  test("@href links the tag's label, beside its decorator, unless it is disabled", async function (assert) {
    await render(
      <template>
        <Tag @type="blue" @href="/tags/blue" id="blue">
          <:default>Blue</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </Tag>
        <Tag @type="red" @href="/tags/red" @disabled={{true}} id="red">Red</Tag>
      </template>,
    );
    assert.dom('div#blue').hasClass('cds--tag').hasClass('cds--tag--blue');
    assert
      .dom('#blue > a.cds--ember-tag__link')
      .hasAttribute('href', '/tags/blue');
    assert.dom('#blue > a .cds--tag__label').hasText('Blue');
    assert
      .dom('#blue > .cds--tag__decorator')
      .exists("the decorator's button is outside the link");
    assert.dom('#red a').doesNotExist();
  });
});

module('Integration | Component | Tag > with @route', function (hooks) {
  setupApplicationTest(hooks);
  setupRoutes(hooks);

  test('the tag links to its route', async function (assert) {
    await visitWith(
      this,
      <template>
        <Tag @type="green" @route="settings">Settings</Tag>
      </template>,
    );
    assert.dom('.cds--tag a').hasAttribute('href', '/settings');
    await click('.cds--tag a');
    const router = this.owner.lookup('service:router');

    assert.strictEqual(router.currentRouteName, 'settings');
  });
});
