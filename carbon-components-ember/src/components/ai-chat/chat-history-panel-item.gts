/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import OverflowMenu from '../overflow-menu.gts';
import ChatHistoryPanelItemInput from './chat-history-panel-item-input.gts';
import { keepFocus } from '../../utils/keep-focus.ts';
import { textDefaults } from '../../utils/translator.ts';
import './chat-history.scss';

import type Owner from '@ember/owner';
import type { IconComponent } from '../icon.gts';

export type ChatHistoryItemAction = {
  text: string;
  icon?: IconComponent;
  /** Renders the option disabled in the overflow menu. */
  disabled?: boolean;
  /** Renders as a destructive option in the overflow menu. */
  delete?: boolean;
  /** Renders a divider above this item in the overflow menu. */
  divider?: boolean;
};

export interface ChatHistoryPanelItemSignature {
  Element: HTMLLIElement;
  Args: {
    /**
     * `true` if this item is the currently-selected chat.
     * @default false
     */
    selected?: boolean;
    /** Id of this chat history item, threaded through to every callback. */
    id?: string;
    /** The chat's name, shown as the item's label. */
    name?: string;
    /**
     * `true` shows a text field to rename the item. Saving or cancelling closes
     * it at once, without waiting for this to change: set it back to `false` in
     * `@onRenameSave` and `@onRenameCancel`.
     * @default false
     */
    rename?: boolean;
    /** The options in the item's overflow menu. Choosing one calls `@onMenuAction` with its `text`. */
    actions?: ChatHistoryItemAction[];
    /**
     * The label of the button that opens the item's overflow menu.
     * @default 'Options'
     */
    overflowMenuLabel?: string;
    /**
     * `true` to always show the overflow-actions menu (usually bound from `ChatHistoryPanel`/`ChatHistoryPanelItems`).
     * @default false
     */
    showActions?: boolean;
    /**
     * `true` to mark the rename field invalid, showing `@renameInvalidMessage`.
     * @default false
     */
    renameInvalid?: boolean;
    /** The text shown under the rename field while `@renameInvalid` is `true`. */
    renameInvalidMessage?: string;
    /**
     * `true` if this item's parent `ChatHistoryPanelMenu` group is expanded
     * (or if it has no parent group). Controls whether the overflow menu is
     * even reachable while collapsed - bound down from `ChatHistoryPanelMenu`.
     * @default true
     */
    parentMenuExpanded?: boolean;
    /** Called with `{ itemId, itemName }` when the item is clicked. */
    onSelect?: (detail: { itemId?: string; itemName?: string }) => void;
    /** Called with the new value on every edit in the rename field. */
    onRenameChange?: (value: string) => void;
    /** Called when renaming is cancelled. */
    onRenameCancel?: () => void;
    /** Called with the new name when renaming is saved. */
    onRenameSave?: (newName: string) => void;
    /**
     * Called when an action is chosen from the item's menu, with the action's
     * text and the item's id and name.
     */
    onMenuAction?: (detail: {
      action?: string;
      itemId?: string;
      itemName?: string;
    }) => void;
  };
  Blocks: {
    /** Replaces the overflow menu, and is always shown. */
    actions: [];
  };
}

/**
 * A single chat history entry: a selectable row with a name and an
 * overflow-actions menu, or (when `@rename` is set) a
 * `ChatHistoryPanelItem` swapped for a `ChatHistoryPanelItemInput`.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-history-panel-item`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-history).
 *
 * Two deliberate structural departures from upstream's DOM, both
 * documented here rather than reproduced faithfully:
 * - Upstream nests its `cds-overflow-menu` trigger *inside* the same
 *   `<button>` that selects the item, and needs an explicit
 *   `composedPath()`-based click guard (`_handleClick`'s
 *   `isOverflowMenuClick` check) to stop a menu-trigger click from also
 *   selecting the row. This port puts the `OverflowMenu` beside the row
 *   button rather than in it - both to avoid invalid nested
 *   interactive-content HTML, and because it makes the guard unnecessary:
 *   a click on the trigger never bubbles through the row button at all.
 * - Upstream's `OverflowMenuVertical16`-triggered menu doesn't support
 *   flipping to open upward when there isn't room below (its own
 *   `_adjustMenuPosition` is a documented workaround for that gap). This
 *   addon's `OverflowMenu` already opens on the other side when its own
 *   doesn't fit the *viewport*, so the workaround isn't ported. The one
 *   real divergence: upstream flips relative to the nearest
 *   `cds-aichat-history-content` ancestor's bounds, so in a history panel
 *   shorter than the viewport this menu can still open downward and
 *   overflow the panel.
 * - Upstream's host also listens for `Enter` at the keydown level and
 *   re-dispatches its click handler (with `preventDefault()` first, so
 *   the button's own native Enter-triggered click doesn't double-fire).
 *   This port's row is a real `<button>`, which already activates via
 *   Enter/Space natively - no separate keydown handling is needed to get
 *   the same end-user behavior.
 *
 * The menu is `@flipped`, lined up with the trigger's end edge: the trigger
 * sits against the end of the (usually narrow) history panel, so the menu
 * grows back over the panel instead of out of it.
 */
export default class ChatHistoryPanelItem extends Component<ChatHistoryPanelItemSignature> {
  defaultText = textDefaults(this, 'ai-chat.chat-history-panel-item', {
    'overflow-menu-label': 'Options',
  });

  @tracked internalRename: boolean;

  constructor(owner: Owner, args: ChatHistoryPanelItemSignature['Args']) {
    super(owner, args);
    this.internalRename = args.rename ?? false;
  }

  get rename() {
    return this.internalRename;
  }

  get parentMenuExpanded() {
    return this.args.parentMenuExpanded ?? true;
  }

  // Mirrors `@rename` onto `internalRename` on every change (in both
  // directions), so a host resetting `@rename` back to `false` - e.g.
  // because it switched to renaming a different item - closes this
  // item's rename UI too. A local save/cancel still exits immediately
  // without waiting for a matching `@rename` change, see the class doc
  // above.
  watchRename = modifier<{
    Element: HTMLLIElement;
    Args: { Positional: [boolean | undefined] };
  }>((element, [rename]) => {
    this.#element = element;
    this.internalRename = Boolean(rename);

    if (rename) {
      // Entering rename tears the menu down without an `onClose`.
      this.#menuIsOpen = false;
      this.#focusedAction = undefined;
      this.menuOpen = false;
    }
  });

  #element?: HTMLLIElement;
  // Plain, so the modifier below reads them without re-running on every open.
  #menuIsOpen = false;
  // The action that has focus in the open menu, by position and text.
  #focusedAction: { index: number; text: string } | undefined;
  @tracked menuOpen = false;

  handleMenuOpen = () => {
    this.#menuIsOpen = true;
    this.menuOpen = true;
  };

  handleMenuClose = () => {
    this.#menuIsOpen = false;
    this.#focusedAction = undefined;
    this.menuOpen = false;
  };

  rememberFocusedAction = (event: FocusEvent) => {
    const option = (event.target as HTMLElement).closest(
      '.cds--overflow-menu-options__option',
    );
    const index = option
      ? [...(option.parentElement?.children ?? [])].indexOf(option)
      : -1;
    const text = this.args.actions?.[index]?.text;

    this.#focusedAction = text === undefined ? undefined : { index, text };
  };

  // As upstream's willUpdate: an action that becomes disabled under focus
  // drops it to the page, so the open menu closes and the trigger has it.
  // So does another action taking the focused one's place, which upstream
  // leaves focused: Enter would run it. Actions have no id, so relabelling
  // the focused one counts as that too. A different action changing leaves
  // the menu alone.
  watchActions = modifier(
    (
      element: HTMLElement,
      [actions]: [ChatHistoryItemAction[] | undefined],
    ) => {
      const focused = this.#focusedAction;

      if (!this.#menuIsOpen || !focused) {
        return;
      }

      const action = actions?.[focused.index];

      if (action && !action.disabled && action.text === focused.text) {
        return;
      }

      this.menuOpen = false;
      element.querySelector<HTMLElement>('button[aria-haspopup]')?.focus();
    },
  );

  handleClick = () => {
    this.args.onSelect?.({ itemId: this.args.id, itemName: this.args.name });
  };

  handleRenameChange = (value: string) => {
    this.args.onRenameChange?.(value);
  };

  // Ending a rename removes the field: the row gets the focus it had.
  #endRename(callback: () => void) {
    keepFocus(
      this.#element,
      () => {
        this.internalRename = false;
        callback();
      },
      () => this.#element?.querySelector<HTMLElement>('.cds--side-nav__link'),
    );
  }

  handleRenameCancel = () => {
    this.#endRename(() => this.args.onRenameCancel?.());
  };

  handleRenameSave = (newName: string) => {
    this.#endRename(() => this.args.onRenameSave?.(newName));
  };

  handleMenuAction = (actionText: string | undefined) => {
    this.args.onMenuAction?.({
      action: actionText,
      itemId: this.args.id,
      itemName: this.args.name,
    });
  };

  <template>
    <li
      class="cds-aichat-history-panel-item
        {{if this.rename 'cds-aichat-history-panel-item--rename'}}"
      data-selected={{if @selected ""}}
      data-parent-menu-expanded={{if this.parentMenuExpanded ""}}
      {{this.watchRename @rename}}
      ...attributes
    >
      {{#if this.rename}}
        <ChatHistoryPanelItemInput
          @value={{@name}}
          @itemId={{@id}}
          @invalid={{@renameInvalid}}
          @invalidMessage={{@renameInvalidMessage}}
          @onChange={{this.handleRenameChange}}
          @onCancel={{this.handleRenameCancel}}
          @onSave={{this.handleRenameSave}}
        />
      {{else}}
        <button
          type="button"
          class="cds--side-nav__link
            {{if @selected 'cds--side-nav__link--current'}}"
          {{on "click" this.handleClick}}
        >
          <span class="cds--side-nav__link-text">{{@name}}</span>
        </button>
        {{#if (has-block "actions")}}
          <span
            class="cds-aichat-history-panel-item__actions cds-aichat-history-panel-item__actions--always-show"
          >
            {{yield to="actions"}}
          </span>
        {{else}}
          <span
            {{this.watchActions @actions}}
            {{on "focusin" this.rememberFocusedAction}}
            class="cds-aichat-history-panel-item__actions
              {{if
                @showActions
                'cds-aichat-history-panel-item__actions--always-show'
              }}"
          >
            <OverflowMenu
              @iconDescription={{or
                @overflowMenuLabel
                (this.defaultText "overflow-menu-label")
              }}
              @size="sm"
              @flipped={{true}}
              @open={{this.menuOpen}}
              @onOpen={{this.handleMenuOpen}}
              @onClose={{this.handleMenuClose}}
              as |Item|
            >
              {{#each @actions key="@index" as |menuAction|}}
                <Item
                  @disabled={{menuAction.disabled}}
                  @isDelete={{menuAction.delete}}
                  @hasDivider={{menuAction.divider}}
                  {{on "click" (fn this.handleMenuAction menuAction.text)}}
                >
                  <div class="cds--overflow-menu-options__option-content">
                    {{~menuAction.text~}}
                  </div>
                  {{#if menuAction.icon}}
                    <span class="cds--overflow-menu-options__option-icon">
                      <menuAction.icon @size={{16}} />
                    </span>
                  {{/if}}
                </Item>
              {{/each}}
            </OverflowMenu>
          </span>
        {{/if}}
      {{/if}}
    </li>
  </template>
}
