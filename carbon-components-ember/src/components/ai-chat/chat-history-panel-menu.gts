/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import ChatHistoryPanelItem from './chat-history-panel-item.gts';
import ChevronDown from '../icons/chevron-down.ts';
import { ArgState } from '../../utils/arg-state.ts';
import './chat-history.scss';

import type { WithBoundArgs } from '@glint/template';

export interface ChatHistoryPanelMenuSignature {
  Element: HTMLDivElement;
  Args: {
    /** The group's heading, shown in its header. */
    title?: string;
    /**
     * Whether the group's items are shown. With
     * `@onToggle`, change it there, or the group stays as it is; without, the
     * group opens and closes on its own.
     * @default true
     */
    expanded?: boolean;
    /** Called with the new expanded state whenever the header is clicked. */
    onToggle?: (expanded: boolean) => void;
    /** Propagated down to every yielded `ChatHistoryPanelItem`. */
    showActions?: boolean;
  };
  Blocks: {
    default: [
      ChatHistoryPanelItem: WithBoundArgs<
        typeof ChatHistoryPanelItem,
        'showActions' | 'parentMenuExpanded'
      >,
    ];
    /** An icon before the title. */
    titleIcon: [];
  };
}

/**
 * A collapsible group of `ChatHistoryPanelItem`s (e.g. "Today",
 * "Yesterday"), rendered inside a `ChatHistoryPanelItems`.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-history-panel-menu`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-history),
 * which itself extends `@carbon/web-components`' `CDSSideNavMenu` -
 * ported as a real `<button>`+`<ul>` pair (`aria-expanded`/`aria-controls`,
 * plus the adjacent-sibling `[aria-expanded=true] + .cds--side-nav__menu`
 * CSS rule) matching that base class's own render() shape, since
 * `@carbon/styles`' compiled CSS already ships untagged rules for
 * `.cds--side-nav__submenu`/`.cds--side-nav__menu` that apply directly to
 * plain elements with those classes (verified before relying on it - see
 * the class doc on `ChatHistoryPanel` for why that verification mattered
 * here). Yields its own live expanded state down to every child item as
 * `@parentMenuExpanded`, replacing upstream's `cds-side-nav-menu-toggled`
 * event listener (`history-panel-item.ts`'s `connectedCallback`) with a
 * plain bound arg.
 */
export default class ChatHistoryPanelMenu extends Component<ChatHistoryPanelMenuSignature> {
  #own = new ArgState(() => this.args.expanded ?? true);

  get isControlled() {
    return Boolean(this.args.onToggle) && this.args.expanded !== undefined;
  }

  guid = guidFor(this);
  menuId = `cds-aichat-history-panel-menu-${this.guid}`;

  get expanded() {
    const own = this.#own.value;

    return this.isControlled ? Boolean(this.args.expanded) : own;
  }

  toggle = () => {
    const next = !this.expanded;

    if (!this.isControlled) {
      this.#own.value = next;
    }

    this.args.onToggle?.(next);
  };

  <template>
    <div role="listitem" class="cds-aichat-history-panel-menu" ...attributes>
      <button
        type="button"
        aria-haspopup="true"
        aria-expanded={{if this.expanded "true" "false"}}
        aria-controls={{this.menuId}}
        class="cds--side-nav__submenu"
        {{on "click" this.toggle}}
      >
        {{#if (has-block "titleIcon")}}
          <div class="cds--side-nav__icon">{{yield to="titleIcon"}}</div>
        {{/if}}
        <span class="cds--side-nav__submenu-title">{{@title}}</span>
        <div
          class="cds--side-nav__icon cds--side-nav__icon--small cds--side-nav__submenu-chevron"
        >
          <ChevronDown @size="20" />
        </div>
      </button>
      <ul id={{this.menuId}} class="cds--side-nav__menu">
        {{~yield
          (component
            ChatHistoryPanelItem
            showActions=@showActions
            parentMenuExpanded=this.expanded
          )
        ~}}
      </ul>
    </div>
  </template>
}
