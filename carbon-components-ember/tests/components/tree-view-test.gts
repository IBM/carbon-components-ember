import { module, test } from 'qunit';
import { setupApplicationTest, setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  find,
  getRootElement,
  focus,
  rerender,
  settled,
  triggerKeyEvent,
} from '@ember/test-helpers';
import TreeView from '#src/components/tree-view.gts';
import { Folder, Document } from '#src/icons.ts';
import * as carbonDarkStyle from '../styles/carbon-gray-90.scss?inline';
import { tracked } from '@glimmer/tracking';
import { trackedObject } from '@ember/reactive/collections';
import {
  getAllElementComputedStyles,
  getStylesDiff,
  waitForAnimationFrame,
  disableCarbonStyles,
  enableCarbonStyles,
  nonce,
  setupRoutes,
  SizeProbe,
  visitWith,
} from '../helpers';

import type { RenderingTestContext } from '@ember/test-helpers/setup-rendering-context';

module('Integration | Component | TreeView', (hooks) => {
  setupRenderingTest(hooks);

  test('white theme: should display tree view', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="node-1" @label="Node 1" />
          <Node @id="node-2" @label="Node 2" @isExpanded={{true}} as |Child|>
            <Child @id="node-2-1" @label="Node 2.1" />
          </Node>
        </TreeView>
      </template>,
    );

    await waitForAnimationFrame();
    const styles = getAllElementComputedStyles(this.element.firstElementChild!);

    enableCarbonStyles();
    await waitForAnimationFrame();
    const withCarbonStyles = getAllElementComputedStyles(
      this.element.firstElementChild!,
    );

    const stylesDiff = getStylesDiff(styles, withCarbonStyles);

    assert.snapshot(stylesDiff, 'should have correct initial styles');
  });

  test('dark theme: should display tree view', async function (this: RenderingTestContext, assert) {
    disableCarbonStyles();
    const darkStyleValue = tracked('');

    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="node-1" @label="Node 1" />
          <Node @id="node-2" @label="Node 2" @isExpanded={{true}} as |Child|>
            <Child @id="node-2-1" @label="Node 2.1" />
          </Node>
        </TreeView>
        <style nonce={{nonce}}>
          {{darkStyleValue.value}}
        </style>
      </template>,
    );

    await waitForAnimationFrame();
    const styles = getAllElementComputedStyles(this.element.firstElementChild!);

    enableCarbonStyles();
    darkStyleValue.value = carbonDarkStyle.default;
    await rerender();
    await waitForAnimationFrame();
    const withCarbonStyles = getAllElementComputedStyles(
      this.element.firstElementChild!,
    );

    const stylesDiff = getStylesDiff(styles, withCarbonStyles);

    assert.snapshot(stylesDiff, 'should correctly switch to dark styles');
  });

  test('renders a label and tree with the correct roles', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="node-1" @label="Node 1" />
        </TreeView>
      </template>,
    );

    assert.dom('.cds--label').hasText('Tree View');
    assert.dom('[role="tree"]').exists();
    assert.dom('[role="tree"]').hasClass('cds--tree--sm');
    assert.dom('[role="treeitem"]').exists({ count: 1 });
    assert.dom('[role="treeitem"]').hasClass('cds--tree-leaf-node');
  });

  test('@hideLabel visually hides the label but keeps it accessible', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" @hideLabel={{true}} as |Node|>
          <Node @id="node-1" @label="Node 1" />
        </TreeView>
      </template>,
    );

    assert.dom('.cds--label').doesNotExist();
    assert.dom('[role="tree"]').hasAttribute('aria-label', 'Tree View');
  });

  test('a node with children renders as a parent node and can be expanded/collapsed', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="parent" @label="Parent" as |Child|>
            <Child @id="child" @label="Child" />
          </Node>
        </TreeView>
      </template>,
    );

    assert.dom('.cds--tree-parent-node').exists({ count: 1 });
    assert.dom('.cds--tree-parent-node').hasAttribute('aria-expanded', 'false');
    assert.dom('.cds--tree-node__children').hasClass('cds--tree-node--hidden');

    await click('.cds--tree-parent-node__toggle');

    assert.dom('.cds--tree-parent-node').hasAttribute('aria-expanded', 'true');
    assert
      .dom('.cds--tree-node__children')
      .doesNotHaveClass('cds--tree-node--hidden');
  });

  test('collapsing a node actually hides its children under real Carbon styles', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="parent" @label="Parent" as |Child|>
            <Child @id="child" @label="Child" />
          </Node>
        </TreeView>
      </template>,
    );
    await waitForAnimationFrame();

    assert.dom('.cds--tree-node__children').isNotVisible();

    await click('.cds--tree-parent-node__toggle');
    await waitForAnimationFrame();

    assert.dom('.cds--tree-node__children').isVisible();
  });

  test('@isExpanded sets the initial expansion state', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="parent" @label="Parent" @isExpanded={{true}} as |Child|>
            <Child @id="child" @label="Child" />
          </Node>
        </TreeView>
      </template>,
    );

    assert.dom('.cds--tree-parent-node').hasAttribute('aria-expanded', 'true');
  });

  test('clicking a node selects it', async function (assert) {
    let selected: string[] = [];

    const onSelect = (ids: string[]) => {
      selected = ids;
    };

    await render(
      <template>
        <TreeView @label="Tree View" @onSelect={{onSelect}} as |Node|>
          <Node @id="node-1" @label="Node 1" />
          <Node @id="node-2" @label="Node 2" />
        </TreeView>
      </template>,
    );

    await click('#node-1');
    assert.dom('#node-1').hasAttribute('aria-selected', 'true');
    assert.dom('#node-2').hasAttribute('aria-selected', 'false');
    assert.deepEqual(selected, ['node-1']);

    await click('#node-2');
    assert.dom('#node-1').hasAttribute('aria-selected', 'false');
    assert.dom('#node-2').hasAttribute('aria-selected', 'true');
    assert.deepEqual(selected, ['node-2']);
  });

  test('disabled nodes cannot be selected', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="node-1" @label="Node 1" @disabled={{true}} />
        </TreeView>
      </template>,
    );

    assert.dom('#node-1').hasClass('cds--tree-node--disabled');
    assert.dom('#node-1').doesNotHaveAttribute('aria-selected');

    await click('#node-1');
    assert.dom('#node-1').doesNotHaveClass('cds--tree-node--selected');
  });

  test('a node whose @isExpanded goes back to undefined collapses', async function (assert) {
    const state = trackedObject<{ expanded?: boolean }>({});

    const onToggle = (expanded: boolean) => {
      state.expanded = expanded || undefined;
    };

    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node
            @id="node-1"
            @label="Node 1"
            @isExpanded={{state.expanded}}
            @onToggle={{onToggle}}
            as |Child|
          ><Child @label="Node 1.1" /></Node>
        </TreeView>
      </template>,
    );

    await click('.cds--tree-parent-node__toggle');
    assert.dom('#node-1').hasAttribute('aria-expanded', 'true');
    await click('.cds--tree-parent-node__toggle');
    assert.dom('#node-1').hasAttribute('aria-expanded', 'false');
  });

  test('another @selected array with the same ids keeps what was picked', async function (assert) {
    const state = trackedObject({ selected: ['node-1'] });

    await render(
      <template>
        <TreeView @label="Tree View" @selected={{state.selected}} as |Node|>
          <Node @id="node-1" @label="Node 1" />
          <Node @id="node-2" @label="Node 2" />
        </TreeView>
      </template>,
    );

    await click('#node-2');
    state.selected = ['node-1'];
    await rerender();
    assert.dom('#node-1').hasAttribute('aria-selected', 'false');
    assert.dom('#node-2').hasAttribute('aria-selected', 'true');
  });

  test('@multiselect adds to and takes from @selected', async function (assert) {
    const selected = ['node-1'];
    const calls: string[][] = [];
    const onSelect = (ids: string[]) => calls.push(ids);

    await render(
      <template>
        <TreeView
          @label="Tree View"
          @multiselect={{true}}
          @selected={{selected}}
          @onSelect={{onSelect}}
          as |Node|
        >
          <Node @id="node-1" @label="Node 1" />
          <Node @id="node-2" @label="Node 2" />
        </TreeView>
      </template>,
    );

    await click('#node-2', { metaKey: true });
    await click('#node-1', { metaKey: true });

    assert.deepEqual(calls, [['node-1', 'node-2'], ['node-2']]);
    assert.dom('#node-1').hasAttribute('aria-selected', 'false');
  });

  test('@multiselect allows selecting multiple nodes with the meta key', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" @multiselect={{true}} as |Node|>
          <Node @id="node-1" @label="Node 1" />
          <Node @id="node-2" @label="Node 2" />
        </TreeView>
      </template>,
    );

    await click('#node-1');
    await click('#node-2', { metaKey: true });

    assert.dom('#node-1').hasAttribute('aria-selected', 'true');
    assert.dom('#node-2').hasAttribute('aria-selected', 'true');
  });

  test('the toggle caret points right when collapsed and down when expanded', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="parent" @label="Parent" as |Child|>
            <Child @id="child" @label="Child" />
          </Node>
        </TreeView>
      </template>,
    );

    // Uses the real caret--down path (points down unrotated); combined
    // with @carbon/styles' rotate(-90deg)/rotate(0) rules this renders as
    // right-pointing when collapsed and down-pointing when expanded.
    assert
      .dom('.cds--tree-parent-node__toggle-icon path')
      .hasAttribute('d', 'M24 12 16 22 8 12z');
    assert
      .dom('.cds--tree-parent-node__toggle-icon')
      .doesNotHaveClass('cds--tree-parent-node__toggle-icon--expanded');

    await click('.cds--tree-parent-node__toggle');

    assert
      .dom('.cds--tree-parent-node__toggle-icon')
      .hasClass('cds--tree-parent-node__toggle-icon--expanded');
  });

  test("with icons, every row starts at the tree's left edge, so its focus ring shows whole", async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="leaf" @label="Leaf" @icon={{Document}} />
          <Node
            @id="one"
            @label="One"
            @icon={{Folder}}
            @isExpanded={{true}}
            as |Child|
          >
            <Child
              @id="two"
              @label="Two"
              @icon={{Folder}}
              @isExpanded={{true}}
              as |Grandchild|
            >
              <Grandchild @id="deep" @label="Deep" @icon={{Document}} />
            </Child>
          </Node>
        </TreeView>
      </template>,
    );
    await waitForAnimationFrame();

    const treeLeft = document
      .querySelector('.cds--tree')!
      .getBoundingClientRect().left;

    for (const id of ['leaf', 'one', 'two', 'deep']) {
      const label = document.querySelector(`#${id} > .cds--tree-node__label`)!;

      assert.strictEqual(label.getBoundingClientRect().left, treeLeft, id);
    }
  });

  test('in a tree mixing nodes with and without icons, every row starts at its edge too', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="plain" @label="Plain" @isExpanded={{true}} as |Child|>
            <Child
              @id="iconParent"
              @label="Icon parent"
              @icon={{Folder}}
              @isExpanded={{true}}
              as |Grandchild|
            >
              <Grandchild @id="plainLeaf" @label="Plain leaf" />
            </Child>
          </Node>
        </TreeView>
      </template>,
    );
    await waitForAnimationFrame();

    const tree = document.querySelector('.cds--tree')!;

    for (const id of ['plain', 'iconParent', 'plainLeaf']) {
      const label = document.querySelector(`#${id} > .cds--tree-node__label`)!;

      assert.strictEqual(
        label.getBoundingClientRect().left,
        tree.getBoundingClientRect().left,
        id,
      );
    }
  });

  test('a selected row highlights the full row width under real Carbon styles, not just the label text', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <TreeView
          @label="Tree View"
          @selected={{array "node-1" "nested-child"}}
          as |Node|
        >
          <Node @id="node-1" @label="A" />
          <Node @id="parent" @label="Parent" @isExpanded={{true}} as |Child|>
            <Child @id="nested-child" @label="B" />
          </Node>
        </TreeView>
      </template>,
    );
    await waitForAnimationFrame();

    const topLevelRow = document.querySelector('#node-1') as HTMLElement;
    const topLevelLabel = topLevelRow.querySelector(
      '.cds--tree-node__label',
    ) as HTMLElement;
    const rowRect = topLevelRow.getBoundingClientRect();
    const labelRect = topLevelLabel.getBoundingClientRect();

    assert.strictEqual(
      labelRect.left,
      rowRect.left,
      "label background starts flush with the row's left edge",
    );
    assert.strictEqual(
      labelRect.right,
      rowRect.right,
      "label background extends to the row's right edge",
    );

    const nestedRow = document.querySelector('#nested-child') as HTMLElement;
    const nestedLabel = nestedRow.querySelector(
      '.cds--tree-node__label',
    ) as HTMLElement;
    const nestedRowRect = nestedRow.getBoundingClientRect();
    const nestedLabelRect = nestedLabel.getBoundingClientRect();

    assert.strictEqual(
      nestedLabelRect.left,
      labelRect.left,
      "nested label background is also flush with the tree's absolute left edge, matching top-level rows",
    );
    assert.true(
      nestedRowRect.left > rowRect.left,
      'the nested row itself (and its text) is indented further than the top-level row',
    );
  });

  test('@icon renders the given icon before the label and adds the with-icon modifier class', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="node-1" @label="Node 1" @icon={{Folder}} />
        </TreeView>
      </template>,
    );

    assert.dom('#node-1').hasClass('cds--tree-node--with-icon');
    assert
      .dom('#node-1 .cds--tree-node__icon')
      .hasAttribute('width', '16', 'drawn at 16px, as Carbon React');
  });

  test('@icon is given no @size, as in Carbon React', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="node-1" @label="Node 1" @icon={{SizeProbe}} />
        </TreeView>
      </template>,
    );

    assert
      .dom('#node-1 .cds--tree-node__icon')
      .hasAttribute('data-size', 'none');
  });

  test('every icon in a tree with multiple mixed parent/leaf icons at different depths becomes visible', async function (assert) {
    // Mirrors the docs "With icons" example: several sibling and nested
    // nodes each with their own icon, some already expanded. Every one of
    // them should independently resolve and become visible — this guards
    // against any shared-state/caching issue across simultaneous icon
    // instances of the same type (e.g. multiple `Document` icons at once).
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node
            @id="ai"
            @label="Artificial intelligence"
            @icon={{Folder}}
            @isExpanded={{true}}
            as |Child|
          >
            <Child @id="ml" @label="Machine learning" @icon={{Document}} />
            <Child @id="nlp" @label="NLP" @icon={{Document}} />
          </Node>
          <Node
            @id="cloud"
            @label="Cloud computing"
            @icon={{Folder}}
            @isExpanded={{true}}
            as |Child|
          >
            <Child @id="iaas" @label="IaaS" @icon={{Document}} />
            <Child @id="paas" @label="PaaS" @icon={{Document}} />
          </Node>
          <Node @id="security" @label="Security" @icon={{Document}} />
        </TreeView>
      </template>,
    );

    const nodeIds = ['ai', 'ml', 'nlp', 'cloud', 'iaas', 'paas', 'security'];

    for (const id of nodeIds) {
      assert
        .dom(`#${id} .cds--tree-node__icon`)
        .exists(`icon for #${id} renders`);
      assert
        .dom(`#${id} .cds--tree-node__icon`)
        .isVisible(`icon for #${id} is visible, not just present`);
    }
  });

  test('a node with no @icon does not render an icon or the with-icon modifier class', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="node-1" @label="Node 1" />
        </TreeView>
      </template>,
    );

    assert.dom('#node-1').doesNotHaveClass('cds--tree-node--with-icon');
    assert.dom('#node-1 .cds--tree-node__icon').doesNotExist();
  });

  test('without @onToggle, @isExpanded only sets the initial state and the node can still be freely toggled', async function (assert) {
    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node @id="parent" @label="Parent" @isExpanded={{true}} as |Child|>
            <Child @id="child" @label="Child" />
          </Node>
        </TreeView>
      </template>,
    );

    assert.dom('.cds--tree-parent-node').hasAttribute('aria-expanded', 'true');

    await click('.cds--tree-parent-node__toggle');
    assert.dom('.cds--tree-parent-node').hasAttribute('aria-expanded', 'false');

    await click('.cds--tree-parent-node__toggle');
    assert.dom('.cds--tree-parent-node').hasAttribute('aria-expanded', 'true');
  });

  test('@onToggle makes expansion controlled: the node follows @isExpanded and reports toggles instead of managing its own state', async function (assert) {
    const expanded = tracked(false);
    let reportedExpanded: boolean | undefined;

    const onToggle = (value: boolean) => {
      reportedExpanded = value;
    };

    await render(
      <template>
        <TreeView @label="Tree View" as |Node|>
          <Node
            @id="parent"
            @label="Parent"
            @isExpanded={{expanded.value}}
            @onToggle={{onToggle}}
            as |Child|
          >
            <Child @id="child" @label="Child" />
          </Node>
        </TreeView>
      </template>,
    );

    assert.dom('.cds--tree-parent-node').hasAttribute('aria-expanded', 'false');

    await click('.cds--tree-parent-node__toggle');

    // Clicking reports the intended next state, but does not itself change
    // the rendered state — the consumer must feed it back via @isExpanded.
    assert.strictEqual(reportedExpanded, true);
    assert.dom('.cds--tree-parent-node').hasAttribute('aria-expanded', 'false');

    expanded.value = true;
    await rerender();

    assert.dom('.cds--tree-parent-node').hasAttribute('aria-expanded', 'true');
  });

  module('keyboard navigation', () => {
    const KeyboardTree = <template>
      <TreeView @label="Tree View" as |Node|>
        <Node @id="a" @label="A" as |Child|>
          <Child @id="a1" @label="A1" />
          <Child @id="a2" @label="A2" />
        </Node>
        <Node @id="b" @label="B" />
        <Node @id="c" @label="C" @disabled={{true}} />
        <Node @id="d" @label="D" />
      </TreeView>
    </template>;

    test('the tree has a single tab stop, on the first node', async function (assert) {
      await render(KeyboardTree);

      assert.dom('#a').hasAttribute('tabindex', '0');
      assert.dom('#b').hasAttribute('tabindex', '-1');
      assert.dom('#a1').hasAttribute('tabindex', '-1');
      assert.dom('#c').doesNotHaveAttribute('tabindex');
    });

    test('ArrowDown and ArrowUp move between visible, enabled nodes', async function (assert) {
      await render(KeyboardTree);
      await focus('#a');

      await triggerKeyEvent('#a', 'keydown', 'ArrowDown');
      assert.dom('#b').isFocused('skips the collapsed children');
      await triggerKeyEvent('#b', 'keydown', 'ArrowDown');
      assert.dom('#d').isFocused('skips the disabled node');
      await triggerKeyEvent('#d', 'keydown', 'ArrowDown');
      assert.dom('#d').isFocused('stops at the end');
      await triggerKeyEvent('#d', 'keydown', 'ArrowUp');
      assert.dom('#b').isFocused();

      assert.dom('#b').hasAttribute('tabindex', '0');
      assert.dom('#a').hasAttribute('tabindex', '-1');
    });

    test('Home and End jump to the first and last node', async function (assert) {
      await render(KeyboardTree);
      await focus('#a');

      await triggerKeyEvent('#a', 'keydown', 'End');
      assert.dom('#d').isFocused();
      await triggerKeyEvent('#d', 'keydown', 'Home');
      assert.dom('#a').isFocused();
    });

    test('ArrowRight expands, then enters the children; ArrowLeft returns to the parent, then collapses', async function (assert) {
      await render(KeyboardTree);
      await focus('#a');

      await triggerKeyEvent('#a', 'keydown', 'ArrowRight');
      assert.dom('#a').hasAttribute('aria-expanded', 'true');
      assert.dom('#a').isFocused();
      await triggerKeyEvent('#a', 'keydown', 'ArrowRight');
      assert.dom('#a1').isFocused();
      await triggerKeyEvent('#a1', 'keydown', 'ArrowDown');
      assert.dom('#a2').isFocused('expanded children are navigable');

      await triggerKeyEvent('#a2', 'keydown', 'ArrowLeft');
      assert.dom('#a').isFocused();
      assert.dom('#a').hasAttribute('aria-expanded', 'true');
      await triggerKeyEvent('#a', 'keydown', 'ArrowLeft');
      assert.dom('#a').hasAttribute('aria-expanded', 'false');
    });

    test("Enter on a child selects only the child, and the parent doesn't handle it", async function (assert) {
      await render(KeyboardTree);
      await focus('#a');
      await triggerKeyEvent('#a', 'keydown', 'Enter');
      assert.dom('#a').hasAttribute('aria-expanded', 'true', 'Enter toggles');

      await focus('#a1');
      await triggerKeyEvent('#a1', 'keydown', 'Enter');

      assert.dom('#a1').hasAttribute('aria-selected', 'true');
      assert.dom('#a').hasAttribute('aria-selected', 'false');
      assert.dom('#a').hasAttribute('aria-expanded', 'true');
    });

    test("ArrowLeft from a disabled parent's child stays put", async function (assert) {
      await render(
        <template>
          <TreeView @label="Tree View" as |Node|>
            <Node
              @id="p"
              @label="P"
              @disabled={{true}}
              @isExpanded={{true}}
              as |Child|
            >
              <Child @id="p1" @label="P1" />
            </Node>
          </TreeView>
        </template>,
      );
      await focus('#p1');
      await triggerKeyEvent('#p1', 'keydown', 'ArrowLeft');

      assert.dom('#p1').isFocused();
      assert.dom('#p').doesNotHaveAttribute('tabindex');
    });

    test('collapsing a grandparent takes its grandchildren out of navigation', async function (assert) {
      const expanded = tracked(true);
      const onToggle = (value: boolean) => (expanded.value = value);

      await render(
        <template>
          <TreeView @label="Tree View" as |Node|>
            <Node
              @id="g"
              @label="G"
              @isExpanded={{expanded.value}}
              @onToggle={{onToggle}}
              as |Child|
            >
              <Child @id="g1" @label="G1" @isExpanded={{true}} as |Grandchild|>
                <Grandchild @id="g11" @label="G11" />
              </Child>
            </Node>
            <Node @id="z" @label="Z" />
          </TreeView>
        </template>,
      );
      expanded.value = false;
      await settled();
      await focus('#g');
      await triggerKeyEvent('#g', 'keydown', 'ArrowDown');

      assert.dom('#z').isFocused();
    });

    test('collapsing the parent of the tab stop moves the tab stop out of it', async function (assert) {
      await render(KeyboardTree);
      await click('#a .cds--tree-parent-node__toggle');
      await focus('#a2');
      assert.dom('#a2').hasAttribute('tabindex', '0');

      await click('#a .cds--tree-parent-node__toggle');

      assert.dom('#a2').hasAttribute('tabindex', '-1');
      assert.dom('#a').hasAttribute('tabindex', '0');
    });
  });

  test("a disabled node's click doesn't select its parent, as in Carbon React", async function (assert) {
    const selections: string[][] = [];
    const onSelect = (selected: string[]) => selections.push(selected);

    await render(
      <template>
        <TreeView @label="Tree" @onSelect={{onSelect}} as |Node|>
          <Node @id="parent" @label="Parent" @isExpanded={{true}} as |Child|>
            <Child @id="child" @label="Child" @disabled={{true}} />
          </Node>
        </TreeView>
      </template>,
    );
    await click('#child');
    assert.deepEqual(selections, []);
  });
});

module('Integration | Component | TreeView > link nodes', function (hooks) {
  setupApplicationTest(hooks);
  setupRoutes(hooks);

  test('a node with @href is a link treeitem, with its group beside it, as in Carbon React', async function (assert) {
    await visitWith(
      this,
      <template>
        <TreeView @label="Docs" as |Node|>
          <Node @id="guides" @label="Guides" @href="/guides" as |Child|>
            <Child @id="intro" @label="Intro" @href="/guides/intro" />
          </Node>
          <Node @id="off" @label="Off" @href="/off" @disabled={{true}} />
        </TreeView>
      </template>,
    );

    assert
      .dom('li[role="none"].cds--tree-node-link-parent > a#guides')
      .hasAttribute('role', 'treeitem')
      .hasAttribute('href', '/guides')
      .hasAttribute('aria-expanded', 'false')
      .doesNotHaveAttribute('aria-selected')
      .hasClass('cds--tree-parent-node');
    assert
      .dom('li.cds--tree-node-link-parent > ul#guides__subtree #intro')
      .hasAttribute('href', '/guides/intro');
    assert
      .dom('a#off')
      .doesNotHaveAttribute('href')
      .hasAttribute('aria-disabled', 'true');
  });

  test("the arrows move between link nodes, and the toggle doesn't follow the link", async function (assert) {
    await visitWith(
      this,
      <template>
        <TreeView @label="Docs" as |Node|>
          <Node @id="guides" @label="Guides" @href="/guides" as |Child|>
            <Child @id="intro" @label="Intro" @href="/guides/intro" />
          </Node>
        </TreeView>
      </template>,
    );
    const toggleClick = new MouseEvent('click', {
      bubbles: true,
      cancelable: true,
    });

    find('.cds--tree-parent-node__toggle')!.dispatchEvent(toggleClick);
    await settled();
    assert.true(
      toggleClick.defaultPrevented,
      'the toggle click is no navigation',
    );
    assert.dom('#guides').hasAttribute('aria-expanded', 'true');

    await focus('#guides');
    await triggerKeyEvent('#guides', 'keydown', 'ArrowRight');
    assert.dom('#intro').isFocused();
    await triggerKeyEvent('#intro', 'keydown', 'ArrowLeft');
    assert.dom('#guides').isFocused();
  });

  test('a node with @route is active while its route is current, and Enter follows it', async function (assert) {
    await visitWith(
      this,
      <template>
        <TreeView @label="App" as |Node|>
          <Node @id="settings" @label="Settings" @route="settings" />
        </TreeView>
      </template>,
    );
    assert
      .dom('#settings')
      .hasAttribute('href', '/settings')
      .doesNotHaveClass('cds--tree-node--active');

    await focus('#settings');
    await triggerKeyEvent('#settings', 'keydown', 'Enter');
    const router = this.owner.lookup('service:router');

    assert.strictEqual(router.currentRouteName, 'settings');
    assert
      .dom('#settings')
      .hasClass('cds--tree-node--active')
      .hasAttribute('aria-current', 'page');
  });

  test("the tree's active node, as Carbon React's, and Enter selects a link node once", async function (assert) {
    const selections: string[][] = [];
    const onSelect = (selected: string[]) => selections.push(selected);

    await visitWith(
      this,
      <template>
        <TreeView
          @label="Docs"
          @active="intro"
          @onSelect={{onSelect}}
          as |Node|
        >
          <Node @id="intro" @label="Intro" @href="/intro" />
          <Node @id="faq" @label="FAQ" @href="/faq" />
        </TreeView>
      </template>,
    );
    // Keeps the test page where it is: capturing, as the node stops the
    // click from bubbling.
    getRootElement().addEventListener(
      'click',
      (event) => event.preventDefault(),
      true,
    );

    assert
      .dom('#intro')
      .hasClass('cds--tree-node--active')
      .hasAttribute('aria-current', 'page')
      .hasAttribute('aria-expanded', 'false');

    await focus('#faq');
    await triggerKeyEvent('#faq', 'keydown', 'Enter');
    assert.deepEqual(selections, [['faq']]);
  });

  test('a route node is active only while its own route is current', async function (assert) {
    await visitWith(
      this,
      <template>
        <TreeView @label="Docs" as |Node|>
          <Node
            @id="docs"
            @label="Docs"
            @route="docs"
            @isExpanded={{true}}
            as |Child|
          >
            <Child @id="guides" @label="Guides" @route="docs.guides" />
          </Node>
          <Node @id="settings" @label="Settings" @route="settings" />
        </TreeView>
      </template>,
    );
    const router = this.owner.lookup('service:router');

    await click('#guides');
    assert.dom('#guides').hasAttribute('aria-current', 'page');
    assert.dom('#docs').doesNotHaveAttribute('aria-current');

    await router.transitionTo('settings');
    await settled();
    assert
      .dom('#guides')
      .doesNotHaveAttribute('aria-current')
      .doesNotHaveClass('cds--tree-node--active');
    assert.dom('#settings').hasAttribute('aria-current', 'page');
  });
});
