# TreeView

TreeView is used to render a hierarchical list of nested items that can be expanded or collapsed. `TreeView` and each node yield a bound `TreeNode` component that can be nested arbitrarily deep to build out the tree; select or activate a node by clicking on it.

The tree is a single tab stop. <kbd>Up</kbd>/<kbd>Down</kbd> move between visible nodes and <kbd>Home</kbd>/<kbd>End</kbd> jump to the first and last; <kbd>Right</kbd> expands a parent, then moves into it, and <kbd>Left</kbd> collapses it, or moves to the parent; <kbd>Enter</kbd> selects a node (and toggles a parent), <kbd>Space</kbd> selects it.

A node with `@href`, or `@route` for one of the app's routes, is a link: Enter and Space follow it, and it's still selected. A route node is the active node while its route is current.

By default only a single node can be selected at a time. `@multiselect` allows selecting additional nodes by clicking while holding <kbd>Cmd</kbd>/<kbd>Ctrl</kbd>. `@onSelect` is called with the array of selected node ids and the node that triggered the change, and `@onActivate` with the id of the node that received keyboard/click focus.

A disabled node can't be selected or focused (it is removed from the tab order) but still renders, dimmed; on a parent node its toggle caret stays usable so its descendants remain reachable.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/tree-view.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/tree-view/usage) | [Accessibility](https://www.carbondesignsystem.com/components/tree-view/accessibility)

```js
import { TreeView } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@label` (required) | `string` |  | Names the tree, in a label above it. |
| `@hideLabel` | `boolean` | `false` | Hides the label, which then names the tree with `aria-label`. |
| `@multiselect` | `boolean` | `false` | **Experimental:** lets Ctrl or Cmd plus a click select more than one node. |
| `@selected` | `string[]` |  | The ids of the selected nodes, at first and each time they change. Selecting a node replaces them. |
| `@active` | `string` |  | The id of the active node, at first and each time this changes. Selecting a node makes it the active one. |
| `@size` | `"sm" \| "xs"` | `'sm'` | The nodes' size, `'xs'` or `'sm'`. |
| `@onSelect` | `(selected: string[], node: TreeNode) => void` |  | Called when a node is selected, with the ids of all the selected nodes and the node. |
| `@onActivate` | `(active: string) => void` |  | Called with a node's id when the node is selected. |

## Blocks

- default block
  - yields `TreeNode` (component)

## Element

`...attributes` are applied to `HTMLUListElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`TreeView` yields `TreeNode` for each item. A node with children expands and collapses, and the arrow keys move between nodes.

```gts
import { TreeView } from 'carbon-components-ember/components';
import DocumentIcon from 'carbon-components-ember/components/icons/document';
import Folder from 'carbon-components-ember/components/icons/folder';

import type { TOC } from '@ember/component/template-only';
import type { IconComponent } from 'carbon-components-ember/components/icon';
import type { TreeViewSignature } from 'carbon-components-ember/components/tree-view';

type TreeNodeComponent = TreeViewSignature['Blocks']['default'][0];

type NodeDef = {
  id: string;
  label: string;
  isExpanded?: boolean;
  disabled?: boolean;
  icon?: IconComponent;
  href?: string;
  children?: NodeDef[];
};

const stayOnPage = (event: MouseEvent) => event.preventDefault();

const noop = () => {};

// Expansion state for WithControlledExpansion, keyed by node id.
type Expansion = {
  get(id: string): boolean | undefined;
  set(id: string, expanded: boolean): void;
};

const isExpanded = (
  node: NodeDef,
  expansion: Expansion | undefined,
): boolean | undefined => expansion?.get(node.id) ?? node.isExpanded;

// Renders `@nodes` (recursively) with the bound TreeNode component the
// TreeView, or the parent node, yields.
const TreeNodes: TOC<{
  Args: {
    nodes: NodeDef[];
    Node: TreeNodeComponent;
    withIcons?: boolean;
    withLinks?: boolean;
    expansion?: Expansion;
  };
}> = <template>
  {{#each @nodes as |node|}}
    {{#if node.children}}
      <@Node
        @id={{node.id}}
        @label={{node.label}}
        @disabled={{node.disabled}}
        @icon={{if @withIcons node.icon}}
        @href={{if @withLinks node.href}}
        @isExpanded={{isExpanded node @expansion}}
        @onToggle={{if @expansion (fn @expansion.set node.id)}}
        {{on "click" (if @withLinks stayOnPage noop)}}
        as |Child|
      >
        <TreeNodes
          @nodes={{node.children}}
          @Node={{Child}}
          @withIcons={{@withIcons}}
          @withLinks={{@withLinks}}
          @expansion={{@expansion}}
        />
      </@Node>
    {{else}}
      <@Node
        @id={{node.id}}
        @label={{node.label}}
        @disabled={{node.disabled}}
        @icon={{if @withIcons node.icon}}
        @href={{if @withLinks node.href}}
        {{on "click" (if @withLinks stayOnPage noop)}}
      />
    {{/if}}
  {{/each}}
</template>;

const leaf = (id: string, label: string): NodeDef => ({
  id,
  label,
  icon: DocumentIcon,
});

const parent = (
  id: string,
  label: string,
  children: NodeDef[],
  extra: Partial<NodeDef> = {},
): NodeDef => ({ id, label, icon: Folder, children, ...extra });

const NODES: NodeDef[] = [
  leaf('1', 'Application development and integration solutions'),
  leaf('2', 'Blockchain'),
  parent('3', 'Business automation', [
    leaf('3-1', 'Business process automation'),
    leaf('3-2', 'Business process mapping'),
  ]),
  leaf('4', 'Business operations'),
  parent(
    '5',
    'Cloud computing',
    [
      leaf('5-1', 'Containers'),
      leaf('5-2', 'Databases'),
      parent(
        '5-3',
        'DevOps',
        [
          leaf('5-4', 'Solutions'),
          parent('5-5', 'Case studies', [leaf('5-6', 'Resources')], {
            isExpanded: true,
          }),
        ],
        { isExpanded: true },
      ),
    ],
    { isExpanded: true },
  ),
  parent('6', 'Data & Analytics', [
    leaf('6-1', 'Big data'),
    leaf('6-2', 'Business intelligence'),
  ]),
  parent(
    '7',
    'Models',
    [
      leaf('7-1', 'Audit'),
      leaf('7-2', 'Monthly data'),
      parent(
        '8',
        'Data warehouse',
        [leaf('8-1', 'Report samples'), leaf('8-2', 'Sales performance')],
        { isExpanded: true },
      ),
    ],
    { isExpanded: true, disabled: true },
  ),
];

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);
const onActivate = (...values: unknown[]) =>
  console.log('onActivate', ...values);

<template>
  <TreeView
    @label="Tree View"
    @hideLabel={{false}}
    @multiselect={{false}}
    @size="sm"
    @onSelect={{onSelect}}
    @onActivate={{onActivate}}
    as |Node|
  >
    <TreeNodes @nodes={{NODES}} @Node={{Node}} @withIcons={{false}} />
  </TreeView>
</template>
```

### With Icons

`@icon` on a `TreeNode` shows an icon before its label.

```gts
// As in an example above: TreeNodes, NODES.

import { TreeView } from 'carbon-components-ember/components';
import DocumentIcon from 'carbon-components-ember/components/icons/document';
import Folder from 'carbon-components-ember/components/icons/folder';

import type { TOC } from '@ember/component/template-only';
import type { IconComponent } from 'carbon-components-ember/components/icon';
import type { TreeViewSignature } from 'carbon-components-ember/components/tree-view';

type TreeNodeComponent = TreeViewSignature['Blocks']['default'][0];

type NodeDef = {
  id: string;
  label: string;
  isExpanded?: boolean;
  disabled?: boolean;
  icon?: IconComponent;
  href?: string;
  children?: NodeDef[];
};

const stayOnPage = (event: MouseEvent) => event.preventDefault();

const noop = () => {};

// Expansion state for WithControlledExpansion, keyed by node id.
type Expansion = {
  get(id: string): boolean | undefined;
  set(id: string, expanded: boolean): void;
};

const isExpanded = (
  node: NodeDef,
  expansion: Expansion | undefined,
): boolean | undefined => expansion?.get(node.id) ?? node.isExpanded;

const leaf = (id: string, label: string): NodeDef => ({
  id,
  label,
  icon: DocumentIcon,
});

const parent = (
  id: string,
  label: string,
  children: NodeDef[],
  extra: Partial<NodeDef> = {},
): NodeDef => ({ id, label, icon: Folder, children, ...extra });

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);
const onActivate = (...values: unknown[]) =>
  console.log('onActivate', ...values);

<template>
  <TreeView
    @label="Tree View"
    @hideLabel={{false}}
    @multiselect={{false}}
    @size="sm"
    @onSelect={{onSelect}}
    @onActivate={{onActivate}}
    as |Node|
  >
    <TreeNodes @nodes={{NODES}} @Node={{Node}} @withIcons={{true}} />
  </TreeView>
</template>
```

### Multiselect

```gts
// As in an example above: TreeNodes, NODES.

import { TreeView } from 'carbon-components-ember/components';
import DocumentIcon from 'carbon-components-ember/components/icons/document';
import Folder from 'carbon-components-ember/components/icons/folder';

import type { TOC } from '@ember/component/template-only';
import type { IconComponent } from 'carbon-components-ember/components/icon';
import type { TreeViewSignature } from 'carbon-components-ember/components/tree-view';

type TreeNodeComponent = TreeViewSignature['Blocks']['default'][0];

type NodeDef = {
  id: string;
  label: string;
  isExpanded?: boolean;
  disabled?: boolean;
  icon?: IconComponent;
  href?: string;
  children?: NodeDef[];
};

const stayOnPage = (event: MouseEvent) => event.preventDefault();

const noop = () => {};

// Expansion state for WithControlledExpansion, keyed by node id.
type Expansion = {
  get(id: string): boolean | undefined;
  set(id: string, expanded: boolean): void;
};

const isExpanded = (
  node: NodeDef,
  expansion: Expansion | undefined,
): boolean | undefined => expansion?.get(node.id) ?? node.isExpanded;

const leaf = (id: string, label: string): NodeDef => ({
  id,
  label,
  icon: DocumentIcon,
});

const parent = (
  id: string,
  label: string,
  children: NodeDef[],
  extra: Partial<NodeDef> = {},
): NodeDef => ({ id, label, icon: Folder, children, ...extra });

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);
const onActivate = (...values: unknown[]) =>
  console.log('onActivate', ...values);

<template>
  <TreeView
    @label="Tree View"
    @hideLabel={{false}}
    @multiselect={{true}}
    @size="sm"
    @onSelect={{onSelect}}
    @onActivate={{onActivate}}
    as |Node|
  >
    <TreeNodes @nodes={{NODES}} @Node={{Node}} @withIcons={{false}} />
  </TreeView>
</template>
```

### Size xs

```gts
// As in an example above: TreeNodes, NODES.

import { TreeView } from 'carbon-components-ember/components';
import DocumentIcon from 'carbon-components-ember/components/icons/document';
import Folder from 'carbon-components-ember/components/icons/folder';

import type { TOC } from '@ember/component/template-only';
import type { IconComponent } from 'carbon-components-ember/components/icon';
import type { TreeViewSignature } from 'carbon-components-ember/components/tree-view';

type TreeNodeComponent = TreeViewSignature['Blocks']['default'][0];

type NodeDef = {
  id: string;
  label: string;
  isExpanded?: boolean;
  disabled?: boolean;
  icon?: IconComponent;
  href?: string;
  children?: NodeDef[];
};

const stayOnPage = (event: MouseEvent) => event.preventDefault();

const noop = () => {};

// Expansion state for WithControlledExpansion, keyed by node id.
type Expansion = {
  get(id: string): boolean | undefined;
  set(id: string, expanded: boolean): void;
};

const isExpanded = (
  node: NodeDef,
  expansion: Expansion | undefined,
): boolean | undefined => expansion?.get(node.id) ?? node.isExpanded;

const leaf = (id: string, label: string): NodeDef => ({
  id,
  label,
  icon: DocumentIcon,
});

const parent = (
  id: string,
  label: string,
  children: NodeDef[],
  extra: Partial<NodeDef> = {},
): NodeDef => ({ id, label, icon: Folder, children, ...extra });

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);
const onActivate = (...values: unknown[]) =>
  console.log('onActivate', ...values);

<template>
  <TreeView
    @label="Tree View"
    @hideLabel={{false}}
    @multiselect={{false}}
    @size="xs"
    @onSelect={{onSelect}}
    @onActivate={{onActivate}}
    as |Node|
  >
    <TreeNodes @nodes={{NODES}} @Node={{Node}} @withIcons={{false}} />
  </TreeView>
</template>
```

### With Controlled Expansion

`@isExpanded` with `@onToggle` on each `TreeNode` keeps the expansion in your state. The Expand all and Collapse all buttons change it from outside the tree.

```gts
// As in an example above: TreeNodes, NODES.

import { trackedMap } from '@ember/reactive/collections';
import { Button, TreeView } from 'carbon-components-ember/components';
import DocumentIcon from 'carbon-components-ember/components/icons/document';
import Folder from 'carbon-components-ember/components/icons/folder';

import type { TOC } from '@ember/component/template-only';
import type { IconComponent } from 'carbon-components-ember/components/icon';
import type { TreeViewSignature } from 'carbon-components-ember/components/tree-view';

type TreeNodeComponent = TreeViewSignature['Blocks']['default'][0];

type NodeDef = {
  id: string;
  label: string;
  isExpanded?: boolean;
  disabled?: boolean;
  icon?: IconComponent;
  href?: string;
  children?: NodeDef[];
};

const stayOnPage = (event: MouseEvent) => event.preventDefault();

const noop = () => {};

// Expansion state for WithControlledExpansion, keyed by node id.
type Expansion = {
  get(id: string): boolean | undefined;
  set(id: string, expanded: boolean): void;
};

const isExpanded = (
  node: NodeDef,
  expansion: Expansion | undefined,
): boolean | undefined => expansion?.get(node.id) ?? node.isExpanded;

const leaf = (id: string, label: string): NodeDef => ({
  id,
  label,
  icon: DocumentIcon,
});

const parent = (
  id: string,
  label: string,
  children: NodeDef[],
  extra: Partial<NodeDef> = {},
): NodeDef => ({ id, label, icon: Folder, children, ...extra });

const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);

const map = trackedMap<string, boolean>();
const expansion: Expansion = {
  get: (id) => map.get(id),
  set: (id, expanded) => {
    map.set(id, expanded);
  },
};

const setAll = (expanded: boolean) => {
  const visit = (nodes: NodeDef[]) =>
    nodes.forEach((node) => {
      if (node.children) {
        expansion.set(node.id, expanded);
        visit(node.children);
      }
    });

  visit(NODES);
};

const expandAll = () => setAll(true);
const collapseAll = () => setAll(false);

<template>
  <div class="tree-view-story__controls">
    <Button {{on "click" expandAll}}>Expand all</Button>
    <Button {{on "click" collapseAll}}>Collapse all</Button>
  </div>
  <TreeView
    @label="Tree View"
    @size="sm"
    @onSelect={{onSelect}}
    @hideLabel={{false}}
    as |Node|
  >
    <TreeNodes
      @nodes={{NODES}}
      @Node={{Node}}
      @withIcons={{true}}
      @expansion={{expansion}}
    />
  </TreeView>
</template>
```

### Controlled node

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Button, TreeView } from 'carbon-components-ember/components';

const state = trackedObject({ cloudExpanded: true });

const toggleCloud = () => {
  state.cloudExpanded = !state.cloudExpanded;
};

const onToggle = (expanded: boolean) => {
  state.cloudExpanded = expanded;
};

<template>
  <Button {{on "click" toggleCloud}}>Toggle "Cloud computing"</Button>
  <br />
  <br />
  <TreeView @label="Tree View" as |Node|>
    <Node
      @id="cloud"
      @label="Cloud computing"
      @isExpanded={{state.cloudExpanded}}
      @onToggle={{onToggle}}
      as |Child|
    >
      <Child @id="iaas" @label="IaaS" />
      <Child @id="paas" @label="PaaS" />
    </Node>
    <Node @id="security" @label="Security" />
  </TreeView>
</template>
```

### With Complex Nesting

```gts
import { TreeView } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { TreeViewSignature } from 'carbon-components-ember/components/tree-view';

type TreeNodeComponent = TreeViewSignature['Blocks']['default'][0];

const NestedNode: TOC<{ Args: { Node: TreeNodeComponent } }> = <template>
  <@Node @id="21" @label="Nested" />
</template>;

const selected = ['1-1'];
const onSelect = (...values: unknown[]) => console.log('onSelect', ...values);

<template>
  <TreeView
    @label="Tree View with Complex Nesting"
    @hideLabel={{true}}
    @multiselect={{true}}
    @selected={{selected}}
    @onSelect={{onSelect}}
    @size="sm"
    as |Node|
  >
    <Node @id="1" @label="A.I." @isExpanded={{true}} as |Child|>
      <Child @id="1-1" @label="Sub 1" />
      <Child @id="1-2" @label="Sub 2 (direct child)" as |GrandChild|>
        <GrandChild @id="1-2-1" @label="Sub 2.1" />
      </Child>
    </Node>
    <Node @id="2" @label="Analytics" @isExpanded={{true}} as |Child|>
      {{! A TreeNode rendered from another component }}
      <NestedNode @Node={{Child}} />
    </Node>
    <Node @id="3" @label="Trust" />
  </TreeView>
</template>
```

### With Links

A node with `@href` is a link, or with `@route` a link to one of the app's routes, which is the active node while its route is current. Enter follows it. Here the links only pretend to navigate, and the page shows the selected one.

```gts
// As in an example above: TreeNodes, NODES.

import { trackedObject } from '@ember/reactive/collections';
import { TreeView } from 'carbon-components-ember/components';
import DocumentIcon from 'carbon-components-ember/components/icons/document';
import Folder from 'carbon-components-ember/components/icons/folder';

import type { TOC } from '@ember/component/template-only';
import type { IconComponent } from 'carbon-components-ember/components/icon';
import type { TreeViewSignature } from 'carbon-components-ember/components/tree-view';

type TreeNodeComponent = TreeViewSignature['Blocks']['default'][0];

type NodeDef = {
  id: string;
  label: string;
  isExpanded?: boolean;
  disabled?: boolean;
  icon?: IconComponent;
  href?: string;
  children?: NodeDef[];
};

type StoryArgs = TreeViewSignature['Args'] & {
  nodes: NodeDef[];
  withIcons?: boolean;
};

const stayOnPage = (event: MouseEvent) => event.preventDefault();

const noop = () => {};

// Expansion state for WithControlledExpansion, keyed by node id.
type Expansion = {
  get(id: string): boolean | undefined;
  set(id: string, expanded: boolean): void;
};

const isExpanded = (
  node: NodeDef,
  expansion: Expansion | undefined,
): boolean | undefined => expansion?.get(node.id) ?? node.isExpanded;

const leaf = (id: string, label: string): NodeDef => ({
  id,
  label,
  icon: DocumentIcon,
});

const parent = (
  id: string,
  label: string,
  children: NodeDef[],
  extra: Partial<NodeDef> = {},
): NodeDef => ({ id, label, icon: Folder, children, ...extra });

const link = (node: NodeDef, href: string): NodeDef => ({ ...node, href });

const LINK_NODES: NodeDef[] = [
  link(leaf('1', 'Artificial intelligence'), '/artificial-intelligence'),
  link(leaf('2', 'Blockchain'), '/blockchain'),
  link(
    parent('3', 'Business automation', [
      link(
        leaf('3-1', 'Business process automation'),
        '/business-process-automation',
      ),
      link(
        leaf('3-2', 'Business process mapping'),
        '/business-process-mapping',
      ),
    ]),
    '/business-automation',
  ),
  link(leaf('4', 'Business operations'), '/business-operations'),
  link(
    parent(
      '5',
      'Cloud computing',
      [
        link(leaf('5-1', 'Containers'), '/containers'),
        link(leaf('5-2', 'Databases'), '/databases'),
        link(
          parent(
            '5-3',
            'DevOps',
            [
              link(leaf('5-4', 'Solutions'), '/solutions'),
              link(
                parent(
                  '5-5',
                  'Case studies',
                  [link(leaf('5-6', 'Resources'), '/resources')],
                  { isExpanded: true },
                ),
                '/case-studies',
              ),
            ],
            { isExpanded: true },
          ),
          '/devops',
        ),
      ],
      { isExpanded: true },
    ),
    '/cloud-computing',
  ),
  link(
    parent('6', 'Data & Analytics', [
      link(leaf('6-1', 'Big data'), '/big-data'),
      link(leaf('6-2', 'Business intelligence'), '/business-intelligence'),
    ]),
    '/data-analytics',
  ),
  link(
    parent(
      '7',
      'Models',
      [
        link(leaf('7-1', 'Audit'), '/audit'),
        link(leaf('7-2', 'Monthly data'), '/monthly-data'),
        link(
          parent(
            '8',
            'Data warehouse',
            [
              link(leaf('8-1', 'Report samples'), '/report-samples'),
              link(leaf('8-2', 'Sales performance'), '/sales-performance'),
            ],
            { isExpanded: true },
          ),
          '/data-warehouse',
        ),
      ],
      { isExpanded: true, disabled: true },
    ),
    '/models',
  ),
];

const args: StoryArgs = {
  label: 'Tree View',
  hideLabel: true,
  multiselect: false,
  size: 'sm',
  nodes: NODES,
  withIcons: false,
  onSelect: (...values: unknown[]) => console.log('onSelect', ...values),
  onActivate: (...values: unknown[]) => console.log('onActivate', ...values),
};

const page = trackedObject({
  current: 'Artificial intelligence',
  id: '1',
});

const selectPage: TreeViewSignature['Args']['onSelect'] = (selected, node) => {
  page.current = node.args.label;
  page.id = node.nodeId;
  args.onSelect?.(selected, node);
};

const selectedPage = () => [page.id];

<template>
  <div class="tree-view-story__page">
    <TreeView
      @label="Tree View"
      @hideLabel={{true}}
      @size="sm"
      @active={{page.id}}
      @selected={{(selectedPage)}}
      @onSelect={{selectPage}}
      as |Node|
    >
      <TreeNodes
        @nodes={{LINK_NODES}}
        @Node={{Node}}
        @withIcons={{true}}
        @withLinks={{true}}
      />
    </TreeView>
    <main>
      <h3>The current page is: {{page.current}}</h3>
    </main>
  </div>
</template>
```
