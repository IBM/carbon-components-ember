import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  focus,
  render,
  settled,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import styleModifier from 'ember-style-modifier';
import TabsVertical from '#src/components/tabs-vertical.gts';
import Activity from '#src/components/icons/activity.ts';
import { nonce, setupMatchMedia, waitForAnimationFrame } from '../helpers';

const LABELS = ['Dashboard', 'Activity', 'Analyze', 'Investigate', 'Learn'];
const LONG_LABEL =
  'Extra long label that will go two lines then truncate when it goes beyond the Tab length';

module('Integration | Component | TabsVertical', (hooks) => {
  setupRenderingTest(hooks);
  const mediaQueryList = setupMatchMedia(hooks);

  const tabs = () =>
    Array.from(document.querySelectorAll<HTMLElement>('[role="tab"]'));
  const visiblePanel = () =>
    document.querySelector('[role="tabpanel"]:not([hidden])');

  test('it lays the tabs out beside their panels', async function (assert) {
    await render(
      <template>
        <TabsVertical @height="400px" as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" @size="xl" as |Tab|>
            <Tab>Dashboard</Tab>
            <Tab>Activity</Tab>
          </TabListVertical>
          <TabPanels as |TabPanel|>
            <TabPanel>Dashboard panel</TabPanel>
            <TabPanel>Activity panel</TabPanel>
          </TabPanels>
        </TabsVertical>
      </template>,
    );

    assert.strictEqual(
      mediaQueryList().media,
      '(max-width: 42rem)',
      'below md, as Carbon React',
    );
    const grid = document.querySelector<HTMLElement>('.cds--css-grid');

    assert.strictEqual(grid?.style.height, '400px');
    assert
      .dom('.cds--css-grid > .cds--tabs')
      .hasClass('cds--tabs--vertical')
      .hasClass('cds--tabs--contained')
      .hasClass('cds--layout--size-xl');
    assert
      .dom('.cds--css-grid > .cds--tab-content')
      .exists({ count: 2 }, "the panels are the list's siblings");
    assert
      .dom('.cds--tabs--vertical [role="tablist"]')
      .hasAria('label', 'Tabs')
      .hasAria('orientation', 'vertical', 'unlike Carbon React');
    assert.dom('.cds--tab--overflow-nav-button').doesNotExist();
    assert.dom(visiblePanel()).hasText('Dashboard panel');
  });

  test('up and down move the selection, left and right do nothing', async function (assert) {
    const changes: number[] = [];
    const onChange = ({ selectedIndex }: { selectedIndex: number }) =>
      changes.push(selectedIndex);

    await render(
      <template>
        <TabsVertical @onChange={{onChange}} as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            <Tab>Dashboard</Tab>
            <Tab @disabled={{true}}>Settings</Tab>
            <Tab>Activity</Tab>
          </TabListVertical>
          <TabPanels as |TabPanel|>
            <TabPanel>Dashboard panel</TabPanel>
            <TabPanel>Settings panel</TabPanel>
            <TabPanel>Activity panel</TabPanel>
          </TabPanels>
        </TabsVertical>
      </template>,
    );

    const [dashboard, , activity] = tabs();

    await focus(dashboard!);
    await triggerKeyEvent(dashboard!, 'keydown', 'ArrowRight');
    assert.deepEqual(changes, [], 'ArrowRight does nothing');

    await triggerKeyEvent(dashboard!, 'keydown', 'ArrowDown');
    assert.dom(activity).isFocused('skips the disabled tab');
    assert.dom(activity).hasAria('selected', 'true');
    assert.dom(visiblePanel()).hasText('Activity panel');

    await triggerKeyEvent(activity!, 'keydown', 'ArrowDown');
    assert.dom(dashboard).isFocused('wraps around');
    await triggerKeyEvent(dashboard!, 'keydown', 'ArrowUp');
    assert.dom(activity).isFocused();
    assert.deepEqual(changes, [2, 0, 2]);
  });

  test('@activation="manual" moves focus without selecting', async function (assert) {
    await render(
      <template>
        <TabsVertical as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" @activation="manual" as |Tab|>
            <Tab>Dashboard</Tab>
            <Tab>Activity</Tab>
          </TabListVertical>
          <TabPanels as |TabPanel|>
            <TabPanel>Dashboard panel</TabPanel>
            <TabPanel>Activity panel</TabPanel>
          </TabPanels>
        </TabsVertical>
      </template>,
    );

    const [dashboard, activity] = tabs();

    await focus(dashboard!);
    await triggerKeyEvent(dashboard!, 'keydown', 'ArrowDown');
    assert.dom(activity).isFocused();
    assert.dom(activity).hasAria('selected', 'false');
    await click(activity!);
    assert.dom(activity).hasAria('selected', 'true');
    assert.dom(visiblePanel()).hasText('Activity panel');
  });

  test('@selectedIndex controls the selection', async function (assert) {
    const selected = tracked(1);

    await render(
      <template>
        <TabsVertical @selectedIndex={{selected.value}} as |TabListVertical|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            <Tab>Dashboard</Tab>
            <Tab>Activity</Tab>
          </TabListVertical>
        </TabsVertical>
      </template>,
    );

    assert.dom(tabs()[1]).hasAria('selected', 'true');
    selected.value = 0;
    await settled();
    assert.dom(tabs()[0]).hasAria('selected', 'true');
  });

  test('below the md breakpoint the tabs go above their panels', async function (assert) {
    await render(
      <template>
        <TabsVertical @height="400px" as |TabListVertical TabPanels|>
          <TabListVertical
            aria-label="Tabs"
            @size="xl"
            @className="mine"
            as |Tab|
          >
            <Tab>Dashboard</Tab>
            <Tab>Activity</Tab>
          </TabListVertical>
          <TabPanels as |TabPanel|>
            <TabPanel>Dashboard panel</TabPanel>
            <TabPanel>Activity panel</TabPanel>
          </TabPanels>
        </TabsVertical>
      </template>,
    );
    await click(tabs()[1]!);

    mediaQueryList().change(true);
    await settled();

    assert.dom('.cds--css-grid').doesNotExist();
    assert
      .dom('.cds--tabs')
      .doesNotHaveClass('cds--tabs--vertical')
      .hasClass('cds--tabs--contained')
      .hasClass('cds--layout--size-lg', 'xl tabs are lg')
      .hasClass('mine');
    assert.dom('.cds--tabs [role="tablist"]').hasAria('label', 'Tabs');
    assert.dom(tabs()[1]).hasAria('selected', 'true', 'keeps the selection');
    assert.dom(visiblePanel()).hasText('Activity panel');

    await triggerKeyEvent(tabs()[1]!, 'keydown', 'ArrowLeft');
    assert.dom(tabs()[0]).hasAria('selected', 'true', 'left and right move');

    mediaQueryList().change(false);
    await settled();
    assert.dom('.cds--css-grid > .cds--tabs--vertical').exists();
    assert.dom(tabs()[0]).hasAria('selected', 'true');
  });

  test('tabs keep their order across the breakpoint', async function (assert) {
    await render(
      <template>
        <TabsVertical as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            {{#each LABELS as |label|}}<Tab>{{label}}</Tab>{{/each}}
          </TabListVertical>
          <TabPanels as |TabPanel|>
            {{#each LABELS as |label|}}<TabPanel>{{label}}</TabPanel>{{/each}}
          </TabPanels>
        </TabsVertical>
      </template>,
    );
    const indices = () =>
      tabs().map((tab) => Number(tab.id.slice(tab.id.lastIndexOf('-') + 1)));
    const panels = () =>
      Array.from(document.querySelectorAll('[role="tabpanel"]'), (panel) =>
        Number(panel.id.slice(panel.id.lastIndexOf('-') + 1)),
      );
    const inOrder = LABELS.map((_, i) => i);

    for (const sm of [true, false, true, false, true, false]) {
      mediaQueryList().change(sm);
      await settled();
      assert.deepEqual(indices(), inOrder, `tabs, ${sm ? 'below' : 'from'} md`);
      assert.deepEqual(
        panels(),
        inOrder,
        `panels, ${sm ? 'below' : 'from'} md`,
      );
    }
  });

  test('without @height, the list is as tall as the tallest panel', async function (assert) {
    const paragraphs = Array.from({ length: 12 }, (_, i) => `Paragraph ${i}`);

    await render(
      <template>
        <TabsVertical as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            <Tab>Short</Tab>
            <Tab>Tall</Tab>
          </TabListVertical>
          <TabPanels as |TabPanel|>
            <TabPanel>Short panel</TabPanel>
            <TabPanel>
              {{#each paragraphs as |text|}}<p>{{text}}</p>{{/each}}
            </TabPanel>
          </TabPanels>
        </TabsVertical>
      </template>,
    );

    const list = document.querySelector<HTMLElement>('.cds--tabs--vertical')!;

    await click(tabs()[1]!);
    const tall = visiblePanel() as HTMLElement;

    assert.strictEqual(list.style.height, `${tall.offsetHeight}px`);
    assert.dom(tabs()[0]).hasAria('selected', 'false');
    assert
      .dom('[role="tabpanel"][hidden]')
      .exists({ count: 1 }, 'hides the other panel again');
  });

  test('the list is measured again when the selection changes', async function (assert) {
    const paragraphs = Array.from({ length: 12 }, (_, i) => `Paragraph ${i}`);
    const loaded = tracked(false);

    await render(
      <template>
        <TabsVertical as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            <Tab>Short</Tab>
            <Tab>Loading</Tab>
          </TabListVertical>
          <TabPanels as |TabPanel|>
            <TabPanel>Short panel</TabPanel>
            <TabPanel>
              {{#if loaded.value}}
                {{#each paragraphs as |text|}}<p>{{text}}</p>{{/each}}
              {{/if}}
            </TabPanel>
          </TabPanels>
        </TabsVertical>
      </template>,
    );
    const list = document.querySelector<HTMLElement>('.cds--tabs--vertical')!;
    const before = list.style.height;

    loaded.value = true;
    await settled();
    await click(tabs()[1]!);
    const tall = visiblePanel() as HTMLElement;

    assert.notStrictEqual(list.style.height, before);
    assert.strictEqual(list.style.height, `${tall.offsetHeight}px`);
  });

  test('the list is measured again when the selected panel grows', async function (assert) {
    const paragraphs = Array.from({ length: 12 }, (_, i) => `Paragraph ${i}`);
    const loaded = tracked(false);

    await render(
      <template>
        <TabsVertical as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            <Tab>Loading</Tab>
            <Tab>Short</Tab>
          </TabListVertical>
          <TabPanels as |TabPanel|>
            <TabPanel>
              {{#if loaded.value}}
                {{#each paragraphs as |text|}}<p>{{text}}</p>{{/each}}
              {{/if}}
            </TabPanel>
            <TabPanel>Short panel</TabPanel>
          </TabPanels>
        </TabsVertical>
      </template>,
    );
    const list = document.querySelector<HTMLElement>('.cds--tabs--vertical')!;
    const before = list.style.height;

    loaded.value = true;
    await settled();
    const panel = visiblePanel() as HTMLElement;

    await waitUntil(() => list.style.height === `${panel.offsetHeight}px`, {
      timeoutMessage: 'the list kept the height it had before the panel grew',
    });
    assert.notStrictEqual(list.style.height, before);
  });

  test('a @height given later replaces the measured one', async function (assert) {
    const height = tracked(undefined as string | undefined);

    await render(
      <template>
        <TabsVertical @height={{height.value}} as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            <Tab>Dashboard</Tab>
          </TabListVertical>
          <TabPanels as |TabPanel|>
            <TabPanel>Dashboard panel</TabPanel>
          </TabPanels>
        </TabsVertical>
      </template>,
    );
    const list = document.querySelector<HTMLElement>('.cds--tabs--vertical')!;

    assert.notStrictEqual(list.style.height, '', 'measured');

    height.value = '300px';
    await settled();
    assert.strictEqual(list.style.height, '', 'left to @height');

    height.value = undefined;
    await settled();
    assert.notStrictEqual(list.style.height, '', 'measured again');
  });

  test('it scrolls the selected tab into view', async function (assert) {
    await render(
      <template>
        <TabsVertical @height="200px" as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            {{#each LABELS as |label|}}<Tab>{{label}}</Tab>{{/each}}
          </TabListVertical>
          <TabPanels as |TabPanel|>
            {{#each LABELS as |label|}}<TabPanel>{{label}}</TabPanel>{{/each}}
          </TabPanels>
        </TabsVertical>
      </template>,
    );
    const list = document.querySelector<HTMLElement>('[role="tablist"]')!;
    const scrolls: ScrollToOptions[] = [];

    list.scrollTo = ((options: ScrollToOptions) => {
      scrolls.push(options);
    }) as typeof list.scrollTo;

    await click(tabs()[1]!);
    assert.deepEqual(scrolls, [], 'a tab in view stays put');
    await click(tabs()[4]!);
    // Until the scroll ends, each check scrolls to the same place again.
    assert.deepEqual(
      new Set(scrolls.map((options) => JSON.stringify(options))),
      new Set([JSON.stringify({ top: 3 * 64, behavior: 'smooth' })]),
    );
  });

  test("it scrolls by the tabs' own height", async function (assert) {
    await render(
      <template>
        <TabsVertical @height="100px" as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" @size="sm" as |Tab|>
            {{#each LABELS as |label|}}<Tab>{{label}}</Tab>{{/each}}
          </TabListVertical>
          <TabPanels as |TabPanel|>
            {{#each LABELS as |label|}}<TabPanel>{{label}}</TabPanel>{{/each}}
          </TabPanels>
        </TabsVertical>
      </template>,
    );
    const list = document.querySelector<HTMLElement>('[role="tablist"]')!;
    const height = tabs()[0]!.offsetHeight;

    assert.notStrictEqual(height, 64, 'shorter than Carbon React assumes');
    const scrolls: ScrollToOptions[] = [];

    list.scrollTo = ((options: ScrollToOptions) => {
      scrolls.push(options);
    }) as typeof list.scrollTo;

    await click(tabs()[4]!);
    assert.deepEqual(
      new Set(scrolls.map(({ top }) => top)),
      new Set([3 * height]),
    );
  });

  test('with @height, the list keeps its own height', async function (assert) {
    await render(
      <template>
        <TabsVertical @height="300px" as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            <Tab>Dashboard</Tab>
          </TabListVertical>
          <TabPanels as |TabPanel|>
            <TabPanel>Dashboard panel</TabPanel>
          </TabPanels>
        </TabsVertical>
      </template>,
    );

    assert.dom('.cds--tabs--vertical').doesNotHaveAttribute('style');
  });

  test('gradients show that the list scrolls', async function (assert) {
    await render(
      <template>
        <TabsVertical @height="200px" as |TabListVertical TabPanels|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            {{#each LABELS as |label|}}<Tab>{{label}}</Tab>{{/each}}
          </TabListVertical>
          <TabPanels as |TabPanel|>
            {{#each LABELS as |label|}}<TabPanel>{{label}}</TabPanel>{{/each}}
          </TabPanels>
        </TabsVertical>
      </template>,
    );
    await waitForAnimationFrame();
    await settled();

    assert.dom('.cds--tab--list-gradient_top').doesNotExist();
    assert.dom('.cds--tab--list-gradient_bottom').exists();

    const list = document.querySelector<HTMLElement>('[role="tablist"]')!;

    list.style.scrollBehavior = 'auto';
    list.scrollTop = list.scrollHeight;
    await triggerEvent(list, 'scroll');

    assert.dom('.cds--tab--list-gradient_top').exists();
    assert.dom('.cds--tab--list-gradient_bottom').doesNotExist();
  });

  test('a label cut off only beside its icon stays cut off', async function (assert) {
    const width = tracked('800px');

    await render(
      <template>
        {{! The icon takes most of the width, so the label fits only without it. }}
        <style nonce={{nonce}}>
          .tabs-vertical-test__wide-icon .cds--tabs__nav-item--icon {
            flex: 0 0 85%;
          }
        </style>
        <div
          class="tabs-vertical-test__wide-icon"
          {{styleModifier width=width.value}}
        >
          <TabsVertical as |TabListVertical|>
            <TabListVertical aria-label="Tabs" as |Tab|>
              <Tab @renderIcon={{Activity}}>Monitoring and activity</Tab>
            </TabListVertical>
          </TabsVertical>
        </div>
      </template>,
    );
    await waitForAnimationFrame();
    await settled();
    const [tab] = tabs();

    assert.dom(tab).hasAttribute('title', 'Monitoring and activity');
    assert.dom('.cds--tabs__nav-item--icon').doesNotExist('no icon, as React');

    for (let frame = 0; frame < 4; frame++) {
      await waitForAnimationFrame();
    }

    await settled();
    assert.strictEqual(tabs()[0], tab, 'the tab is not rendered again');
    assert.dom(tab).hasAttribute('title', 'Monitoring and activity');

    // Without its icon the label fits, so measuring it that way would bring
    // the icon back, cut off again.
    width.value = '640px';
    let iconShown = false;

    for (let frame = 0; frame < 4; frame++) {
      await waitForAnimationFrame();
      await settled();
      iconShown ||= !!document.querySelector('.cds--tabs__nav-item--icon');
    }

    assert.false(iconShown, 'narrower, it stays cut off');

    await focus(tabs()[0]!);
    width.value = '820px';

    for (let frame = 0; frame < 6; frame++) {
      await waitForAnimationFrame();
    }

    await settled();
    assert
      .dom(tabs()[0])
      .hasAttribute('title', 'Monitoring and activity', 'wider, tried again')
      .isFocused('focus follows the tab as it renders again');
    assert.dom('.cds--tabs__nav-item--icon').doesNotExist();
  });

  test('a cut-off label gets its icon back once the list is wide enough', async function (assert) {
    const width = tracked('300px');

    await render(
      <template>
        <div {{styleModifier width=width.value}}>
          <TabsVertical as |TabListVertical|>
            <TabListVertical aria-label="Tabs" as |Tab|>
              <Tab @renderIcon={{Activity}}>Monitoring and activity</Tab>
            </TabListVertical>
          </TabsVertical>
        </div>
      </template>,
    );

    for (let frame = 0; frame < 4; frame++) {
      await waitForAnimationFrame();
    }

    await settled();
    assert.dom(tabs()[0]).hasAttribute('title', 'Monitoring and activity');

    width.value = '800px';

    for (let frame = 0; frame < 6; frame++) {
      await waitForAnimationFrame();
    }

    await settled();
    assert.dom(tabs()[0]).doesNotHaveAttribute('title');
    assert.dom('.cds--tabs__nav-item--icon').exists();
  });

  test('a cut-off label is measured again at another size', async function (assert) {
    const size = tracked('sm' as 'sm' | 'xl');

    await render(
      <template>
        <div {{styleModifier width="800px"}}>
          <TabsVertical as |TabListVertical|>
            <TabListVertical aria-label="Tabs" @size={{size.value}} as |Tab|>
              <Tab @renderIcon={{Activity}}>Monitoring and activity</Tab>
            </TabListVertical>
          </TabsVertical>
        </div>
      </template>,
    );

    for (let frame = 0; frame < 4; frame++) {
      await waitForAnimationFrame();
    }

    await settled();
    assert
      .dom(tabs()[0])
      .hasAttribute('title', 'Monitoring and activity', 'one line at sm');

    size.value = 'xl';

    for (let frame = 0; frame < 6; frame++) {
      await waitForAnimationFrame();
    }

    await settled();
    assert.dom(tabs()[0]).doesNotHaveAttribute('title', 'two lines at xl');
    assert.dom('.cds--tabs__nav-item--icon').exists();
  });

  test('a cut-off label without an icon stays put as the list grows', async function (assert) {
    const width = tracked('800px');

    await render(
      <template>
        <div {{styleModifier width=width.value}}>
          <TabsVertical as |TabListVertical|>
            <TabListVertical aria-label="Tabs" as |Tab|>
              <Tab>{{LONG_LABEL}}</Tab>
            </TabListVertical>
          </TabsVertical>
        </div>
      </template>,
    );

    for (let frame = 0; frame < 4; frame++) {
      await waitForAnimationFrame();
    }

    await settled();
    const [tab] = tabs();

    assert.dom(tab).hasAttribute('title', LONG_LABEL);
    await focus(tab!);

    width.value = '1000px';

    for (let frame = 0; frame < 4; frame++) {
      await waitForAnimationFrame();
    }

    await settled();
    assert.strictEqual(tabs()[0], tab, 'the tab is not rendered again');
    assert.dom(tab).isFocused().hasAttribute('title', LONG_LABEL);
  });

  test('a label is measured again when its text changes', async function (assert) {
    // A third line, cut off and no wider, leaves the label's size as it was.
    const lines = tracked(['Overview', 'and logs']);

    await render(
      <template>
        <TabsVertical as |TabListVertical|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            <Tab>{{#each lines.value as |line|}}{{line}} <br />{{/each}}</Tab>
          </TabListVertical>
        </TabsVertical>
      </template>,
    );
    await waitForAnimationFrame();
    await settled();
    assert.dom(tabs()[0]).doesNotHaveAttribute('title', 'two lines fit');

    lines.value = ['Overview', 'and logs', 'too'];
    await settled();
    await waitForAnimationFrame();
    await settled();
    assert.dom(tabs()[0]).hasAttribute('title', 'Overview and logs too');

    lines.value = ['Overview', 'and logs'];
    await settled();
    await waitForAnimationFrame();
    await settled();
    assert.dom(tabs()[0]).doesNotHaveAttribute('title', 'two lines fit again');
  });

  test('a label that is cut off gets a tooltip', async function (assert) {
    await render(
      <template>
        <TabsVertical as |TabListVertical|>
          <TabListVertical aria-label="Tabs" as |Tab|>
            <Tab>Dashboard</Tab>
            <Tab>{{LONG_LABEL}}</Tab>
            <Tab>
              Extra long label that will go two lines then truncate when it goes
              beyond the Tab length
            </Tab>
          </TabListVertical>
        </TabsVertical>
      </template>,
    );
    await waitForAnimationFrame();
    await settled();

    const [dashboard, long, wrapped] = tabs();

    assert.dom(dashboard).doesNotHaveAttribute('title');
    assert.dom(dashboard!.closest('.cds--popover-container')).doesNotExist();
    assert.dom(long).hasAttribute('title', LONG_LABEL);
    assert
      .dom(long!.closest('.cds--popover-container'))
      .hasClass('cds--popover--top');
    assert
      .dom(document.getElementById(long!.getAttribute('aria-labelledby')!))
      .hasText(LONG_LABEL);
    assert
      .dom('.cds--tabs__nav-item--close--hidden')
      .exists({ count: 1 }, 'only the whole label has a close sibling');
    assert
      .dom(wrapped)
      .hasAttribute('title', LONG_LABEL, 'whitespace collapses as it renders');

    // As in Carbon React, hovering shows the title; focus opens the tooltip.
    const tooltip = long!.closest('.cds--popover-container')!;

    await triggerEvent(tooltip, 'mouseenter');
    assert.dom(tooltip).doesNotHaveClass('cds--popover--open');
    await focus(long!);
    assert.dom(tooltip).hasClass('cds--popover--open');
  });
});
