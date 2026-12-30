/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { concat } from '@ember/helper';
import style from 'ember-style-modifier';
import { ArgState } from '../utils/arg-state.ts';
import { RovingFocus } from '../utils/roving-focus.ts';
import RouterLink from './-private/router-link.gts';
import { isActivationKey } from '../utils/keyboard.ts';

import type { WithBoundArgs } from '@glint/template';
import type { RouteArgs } from './-private/router-link.gts';
import type { IconComponent } from './icon.gts';
import type { TOC } from '@ember/component/template-only';

const labelOffset = (offset: number) => ({
  marginInlineStart: `-${offset}rem`,
  paddingInlineStart: `${offset}rem`,
});

export interface TreeNodeSignature {
  /** The `<li>`, or a link node's `<a>`. */
  Element: HTMLLIElement | HTMLAnchorElement;
  Args: RouteArgs & {
    treeView: TreeView;
    id?: string;
    label: string;
    disabled?: boolean;
    /**
     * Whether the node is expanded. Alone, it sets the state at first and
     * each time it changes, and the node still toggles itself. With
     * `@onToggle` too, it's the source of truth, which `@onToggle` should
     * update: see the "Controlled expansion" docs example.
     */
    isExpanded?: boolean;
    onToggle?: (expanded: boolean, node: TreeNode) => void;
    /**
     * Icon rendered before the node's label, e.g. `Folder`/`Document` from
     * `carbon-components-ember/icons`.
     */
    icon?: IconComponent;
    /**
     * Nesting depth of this node within the tree, starting at 0 for
     * top-level nodes. Set automatically when nodes are yielded — do not
     * pass this manually.
     */
    depth?: number;
    /**
     * Whether an ancestor is collapsed, which takes the node out of
     * keyboard navigation. Set automatically when nodes are yielded — do
     * not pass this manually.
     */
    hidden?: boolean;
    /**
     * Whether an ancestor has an icon, and how many of Carbon's 0.5rem
     * indents that gives this node. Set automatically when nodes are
     * yielded — do not pass these manually.
     */
    underIcon?: boolean;
    iconIndents?: number;
    /**
     * Makes the node a link to this URL, as Carbon React's `href`. With
     * `@route` instead, the router, not selection, makes it the active node:
     * while that route itself is current.
     */
    href?: string;
  };
  Blocks: {
    default: [TreeNode: WithBoundArgs<typeof TreeNode, 'treeView'>];
  };
}

// The parent node's treeitem: the <li> holding this node's group, or the
// <a> beside it in a link node's <li>. None for a top-level node.
function parentItem(node: HTMLElement) {
  const group = node.closest('[role="group"], [role="tree"]');

  if (!group || group.matches('[role="tree"]')) {
    return null;
  }

  const owner = group.parentElement;

  if (!owner) {
    return null;
  }

  return owner.matches('[role="treeitem"]')
    ? owner
    : owner.querySelector<HTMLElement>(':scope > [role="treeitem"]');
}

const NodeLabel: TOC<{
  Args: { node: TreeNode; hasChildren: boolean };
}> = <template>
  {{! eslint-disable-next-line ember/template-require-splattributes -- part of a TreeNode, which takes the attributes ~}}
  <div
    class="cds--tree-node__label"
    {{style (if @hasChildren @node.parentLabelStyles @node.leafLabelStyles)}}
  >
    {{#if @hasChildren}}
      {{! eslint-disable-next-line ember/template-no-invalid-interactive }}
      <span class="cds--tree-parent-node__toggle" {{on "click" @node.toggle}}>
        <svg
          class="cds--tree-parent-node__toggle-icon
            {{if
              @node.expanded
              'cds--tree-parent-node__toggle-icon--expanded'
            }}"
          focusable="false"
          preserveAspectRatio="xMidYMid meet"
          xmlns="http://www.w3.org/2000/svg"
          width="16"
          height="16"
          viewBox="0 0 32 32"
          aria-hidden="true"
        >
          <path d="M24 12 16 22 8 12z"></path>
        </svg>
      </span>
    {{/if}}
    <span class="cds--tree-node__label__details">
      {{#if @node.args.icon}}
        <@node.args.icon @svgClass="cds--tree-node__icon" />
      {{/if}}
      <span id="{{@node.nodeId}}__label" class="cds--tree-node__label__text">
        {{~@node.args.label~}}
      </span>
    </span>
  </div>
</template>;

class TreeNode extends Component<TreeNodeSignature> {
  #expanded = new ArgState(() => this.args.isExpanded);

  // As AGENTS.md's Case B: `@isExpanded` alone only sets the state, so a
  // plain `@isExpanded={{true}}` doesn't lock the node open.
  get controlled() {
    return Boolean(this.args.onToggle) && this.args.isExpanded !== undefined;
  }

  get expanded() {
    const { value } = this.#expanded;

    return Boolean(this.controlled ? this.args.isExpanded : value);
  }

  get nodeId() {
    return this.args.id ?? `tree-node-${guidFor(this)}`;
  }

  get isSelected() {
    return this.args.treeView.isSelected(this.nodeId);
  }

  get isActive() {
    return this.args.treeView.isActive(this.nodeId);
  }

  get isLink() {
    return Boolean(
      this.args.href || this.args.route || this.args.externalRoute,
    );
  }

  get depth() {
    return this.args.depth ?? 0;
  }

  get childDepth() {
    return this.depth + 1;
  }

  get childUnderIcon() {
    return Boolean(this.args.underIcon || this.args.icon);
  }

  get childIconIndents() {
    return (this.args.iconIndents ?? 0) + (this.childUnderIcon ? 1 : 0);
  }

  // Mirrors upstream Carbon's per-node negative margin/padding trick so the
  // row's hover/selected background spans the full row width (flush with
  // the tree's left edge) instead of just starting where the label text
  // begins. Each level adds 1rem, and Carbon's CSS 0.5rem more under a node
  // with an icon; a leaf has 2.5rem of its own, 2rem with an icon. Carbon
  // React keys the 0.5rem on the node's own icon, which only fits trees
  // where every node has one or none does.
  get indent() {
    return this.depth + (this.args.iconIndents ?? 0) * 0.5;
  }

  get parentLabelStyles() {
    return labelOffset(this.indent + 1);
  }

  get leafLabelStyles() {
    return labelOffset(this.indent + (this.args.icon ? 2 : 2.5));
  }

  select = (event: MouseEvent) => {
    // As Carbon React's: a disabled node's click doesn't reach its parent.
    event.stopPropagation();

    if (this.args.disabled) {
      return;
    }

    this.args.treeView.select(this, event);
  };

  setExpanded(expanded: boolean) {
    if (!this.controlled) {
      this.#expanded.value = expanded;
    }

    this.args.onToggle?.(expanded, this);
  }

  toggle = (event: MouseEvent) => {
    event.stopPropagation();

    // The toggle is inside a link node's link.
    if (this.isLink) {
      event.preventDefault();
    }

    this.setExpanded(!this.expanded);
  };

  // Up, Down, Home and End move between nodes in TreeView's RovingFocus.
  handleKeydown = (hasChildren: boolean, event: KeyboardEvent) => {
    if (this.args.disabled) {
      return;
    }

    const node = event.currentTarget as HTMLElement;
    const { rovingFocus } = this.args.treeView;

    if (['ArrowLeft', 'ArrowRight', 'Enter', ' '].includes(event.key)) {
      // Nodes nest, so the parent's handler would act on the same key.
      event.stopPropagation();
    }

    if (event.key === 'ArrowLeft') {
      event.preventDefault();

      if (hasChildren && this.expanded) {
        this.setExpanded(false);
      } else {
        const parent = parentItem(node);

        if (parent) {
          rovingFocus.focus(parent);
        }
      }
    } else if (event.key === 'ArrowRight' && hasChildren) {
      event.preventDefault();

      if (this.expanded) {
        // A link node's children are beside its link.
        const subtree = this.isLink ? node.parentElement : node;
        const firstChild = rovingFocus.items.find(
          (item) => item !== node && subtree?.contains(item),
        );

        if (firstChild) {
          rovingFocus.focus(firstChild);
        }
      } else {
        this.setExpanded(true);
      }
    } else if (isActivationKey(event)) {
      event.preventDefault();

      if (event.key === 'Enter' && hasChildren) {
        this.setExpanded(!this.expanded);
      }

      // A link node follows its link, and its click selects it.
      if (this.isLink) {
        node.click();
      } else {
        this.args.treeView.select(this, event);
      }
    }
  };

  <template>
    {{#if this.isLink}}
      {{! As Carbon React's: the treeitem is the link, and its group sits beside it. ~}}
      <li role="none" class={{if (has-block) "cds--tree-node-link-parent"}}>
        {{! eslint-disable-next-line ember/template-require-mandatory-role-attributes -- as Carbon React's, a link node navigates, so it has no aria-selected }}
        <RouterLink
          @href={{unless @disabled @href}}
          @route={{unless @disabled @route}}
          @externalRoute={{unless @disabled @externalRoute}}
          @models={{@models}}
          @query={{@query}}
          @isActive={{unless (or @route @externalRoute) this.isActive}}
          @exact={{true}}
          @activeClass="cds--tree-node--active"
          @ariaCurrent="page"
          role="treeitem"
          id={{this.nodeId}}
          aria-disabled={{if @disabled "true"}}
          aria-expanded={{if this.expanded "true" "false"}}
          aria-owns={{if (has-block) (concat this.nodeId "__subtree")}}
          class="cds--tree-node
            {{if this.isSelected 'cds--tree-node--selected'}}
            {{if @disabled 'cds--tree-node--disabled'}}
            {{if @icon 'cds--tree-node--with-icon'}}
            {{if (has-block) 'cds--tree-parent-node' 'cds--tree-leaf-node'}}"
          {{on "click" this.select}}
          {{on "keydown" (fn this.handleKeydown (has-block))}}
          {{@treeView.rovingFocus.item disabled=@disabled hidden=@hidden}}
          ...attributes
        >
          <NodeLabel @node={{this}} @hasChildren={{has-block}} />
        </RouterLink>
        {{#if (has-block)}}
          <ul
            id="{{this.nodeId}}__subtree"
            role="group"
            aria-labelledby="{{this.nodeId}}__label"
            class="cds--tree-node__children
              {{unless this.expanded 'cds--tree-node--hidden'}}"
          >
            {{~yield
              (component
                TreeNode
                treeView=@treeView
                depth=this.childDepth
                hidden=(or @hidden (not this.expanded))
                underIcon=this.childUnderIcon
                iconIndents=this.childIconIndents
              )
            ~}}
          </ul>
        {{/if}}
      </li>
    {{~else~}}
      <li
        role="treeitem"
        id={{this.nodeId}}
        aria-current={{if this.isActive "true"}}
        aria-selected={{unless @disabled (if this.isSelected "true" "false")}}
        aria-disabled={{if @disabled "true"}}
        aria-expanded={{if (has-block) (if this.expanded "true" "false")}}
        aria-owns={{if (has-block) (concat this.nodeId "__subtree")}}
        class="cds--tree-node
          {{if this.isSelected 'cds--tree-node--selected'}}
          {{if @disabled 'cds--tree-node--disabled'}}
          {{if this.isActive 'cds--tree-node--active'}}
          {{if @icon 'cds--tree-node--with-icon'}}
          {{if (has-block) 'cds--tree-parent-node' 'cds--tree-leaf-node'}}"
        {{on "click" this.select}}
        {{on "keydown" (fn this.handleKeydown (has-block))}}
        {{@treeView.rovingFocus.item disabled=@disabled hidden=@hidden}}
        ...attributes
      >
        <NodeLabel @node={{this}} @hasChildren={{has-block}} />
        {{#if (has-block)}}
          <ul
            id="{{this.nodeId}}__subtree"
            role="group"
            aria-labelledby="{{this.nodeId}}__label"
            class="cds--tree-node__children
              {{unless this.expanded 'cds--tree-node--hidden'}}"
          >
            {{~yield
              (component
                TreeNode
                treeView=@treeView
                depth=this.childDepth
                hidden=(or @hidden (not this.expanded))
                underIcon=this.childUnderIcon
                iconIndents=this.childIconIndents
              )
            ~}}
          </ul>
        {{/if}}
      </li>
    {{~/if}}
  </template>
}

export interface TreeViewSignature {
  Element: HTMLUListElement;
  Args: {
    /** Names the tree, in a label above it. */
    label: string;
    /**
     * Hides the label, which then names the tree with `aria-label`.
     * @default false
     */
    hideLabel?: boolean;
    /**
     * **Experimental:** lets Ctrl or Cmd plus a click select more than one
     * node.
     * @default false
     */
    multiselect?: boolean;
    /**
     * The ids of the selected nodes, at first and each time they change.
     * Selecting a node replaces them.
     */
    selected?: Array<string>;
    /**
     * The id of the active node, at first and each time this changes.
     * Selecting a node makes it the active one.
     */
    active?: string;
    /**
     * The nodes' size, `'xs'` or `'sm'`.
     * @default 'sm'
     */
    size?: 'xs' | 'sm';
    /**
     * Called when a node is selected, with the ids of all the selected nodes
     * and the node.
     */
    onSelect?: (selected: Array<string>, node: TreeNode) => void;
    /** Called with a node's id when the node is selected. */
    onActivate?: (active: string) => void;
  };
  Blocks: {
    default: [TreeNode: WithBoundArgs<typeof TreeNode, 'treeView'>];
  };
}

export default class TreeView extends Component<TreeViewSignature> {
  // By their ids, so a parent building the array again keeps what was picked.
  #selected = new ArgState(
    () => this.args.selected,
    (a, b) => a?.join('\n') === b?.join('\n'),
  );
  #active = new ArgState(() => this.args.active);

  // A tall tree usually scrolls in a panel.
  rovingFocus = new RovingFocus({
    orientation: 'vertical',
    scrollIntoView: true,
  });

  get labelId() {
    return `tree-view-${guidFor(this)}__label`;
  }

  get selectedIds() {
    return this.#selected.value ?? [];
  }

  isSelected(id: string) {
    return this.selectedIds.includes(id);
  }

  isActive(id: string) {
    return this.#active.value === id;
  }

  select = (node: TreeNode, event: Event) => {
    const id = node.nodeId;
    const isMultiselectClick =
      this.args.multiselect &&
      ((event as MouseEvent).metaKey || (event as MouseEvent).ctrlKey);

    let selectedIds = [id];

    if (isMultiselectClick) {
      selectedIds = this.isSelected(id)
        ? this.selectedIds.filter((selectedId) => selectedId !== id)
        : [...this.selectedIds, id];
    }

    this.#selected.value = selectedIds;
    this.#active.value = id;
    this.args.onSelect?.(selectedIds, node);
    this.args.onActivate?.(id);
  };

  <template>
    {{#unless @hideLabel~}}
      <label id={{this.labelId}} class="cds--label">{{@label}}</label>
    {{~/unless~}}
    <ul
      role="tree"
      aria-label={{if @hideLabel @label}}
      aria-labelledby={{unless @hideLabel this.labelId}}
      aria-multiselectable={{if @multiselect "true"}}
      class="cds--tree cds--tree--{{if @size @size 'sm'}}"
      {{this.rovingFocus.container}}
      ...attributes
    >
      {{~yield (component TreeNode treeView=this depth=0)~}}
    </ul>
  </template>
}
