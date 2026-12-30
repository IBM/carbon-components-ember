/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { rawTimeout, task } from 'ember-concurrency';
import Checkmark from './icons/checkmark.ts';
import WarningFilled from './icons/warning-filled.ts';
import WarningAltFilled from './icons/warning-alt-filled.ts';
import AILabel from './ai-label.gts';
import ListBox, { ListBoxMessage } from './-private/list-box/list-box.gts';
import ListBoxMenu from './-private/list-box/list-box-menu.gts';
import ListBoxMenuIcon from './-private/list-box/list-box-menu-icon.gts';
import ListBoxMenuItem from './-private/list-box/list-box-menu-item.gts';
import {
  defaultItemToString,
  enabledIndex,
  isItemDisabled,
  nextEnabledIndex,
  typeaheadIndex,
} from './-private/list-box/items.ts';
import {
  positionMenu,
  scrollToHighlighted,
} from './-private/list-box/menu-modifiers.ts';
import { fieldState } from './-private/field.gts';
import { floats, resolveAutoAlign } from '../utils/auto-align.ts';
import { ScopedFeatureFlags } from '../utils/feature-flags.ts';

import type Owner from '@ember/owner';
import type {
  ListBoxMenuArgs,
  ListBoxSize,
  ListBoxType,
} from './-private/list-box/list-box.gts';
import type { WithBoundArgs } from '@glint/template';
import type {
  FieldHelperArgs,
  FieldHelperBlocks,
  FieldLabelArgs,
  FieldTitleBlocks,
  FieldValidationArgs,
  FieldValidationBlocks,
} from './-private/field.gts';
import type { ListBoxMenuIconTranslationId } from './-private/list-box/list-box-menu-icon.gts';

/** The messages of a Dropdown, as Carbon React's. */
export type DropdownTranslationId = ListBoxMenuIconTranslationId;

export interface DropdownSignature<T> {
  Element: HTMLDivElement;
  Args: ListBoxMenuArgs &
    FieldValidationArgs &
    FieldHelperArgs &
    Pick<FieldLabelArgs, 'hideLabel'> & {
      /**
       * The list box's id, as in Carbon React. The ids of the label, the field
       * button and the menu derive from it, or from a generated one without it.
       */
      id?: string;
      /**
       * The list of items to choose from. An item with `disabled: true` can't
       * be chosen.
       */
      items: T[];
      /**
       * The field's label, rendered above the control.
       */
      titleText?: string;
      /**
       * Placeholder text shown in the field when nothing is selected.
       */
      label: string;
      /**
       * Convert an item to display text. Used for the field button's `title`,
       * each item's title when its text is cut off and, when no item block is
       * supplied, as the default rendering of each menu item. Defaults to
       * reading a `label` property off the item, falling back to an empty
       * string.
       */
      itemToString?: (item: T) => string;
      /**
       * The currently selected item (controlled). Wins over internal state
       * whenever it is defined. `null` selects none, which clears the field.
       */
      selectedItem?: T | null;
      /**
       * Seeds the initially selected item for the uncontrolled case.
       */
      initialSelectedItem?: T;
      /**
       * Called whenever the selection changes, with the newly selected item.
       */
      onChange?: (data: { selectedItem: T | null }) => void;
      /**
       * Specify if the control should be disabled, or not.
       * @default false
       */
      disabled?: boolean;
      /**
       * The field's height. Without it, the field follows an enclosing
       * Layout's size.
       */
      size?: ListBoxSize;
      /**
       * `default` renders the standalone field; `inline` lays the field out
       * next to its label (via flex layout classes) and suppresses the helper
       * text row. The label itself is always rendered - use `@hideLabel` to
       * visually hide it.
       * @default 'default'
       */
      type?: ListBoxType;
      /**
       * Returns the text for each message, or `undefined` for the app's
       * translation (`carbon.i18n`), else Carbon's English.
       */
      translateWithId?: (id: DropdownTranslationId) => string | undefined;
      /**
       * Set by FluidDropdown, as Carbon React's `FormContext`: the fluid style,
       * with a divider under the field.
       * @internal
       */
      isFluid?: boolean;
      /**
       * Which blocks `FluidDropdown` was given, which it passes on in full.
       * They replace what `has-block` finds.
       * @internal
       */
      hasBlocks?: {
        default?: boolean;
        selectedItem?: boolean;
        decorator?: boolean;
      };
    };
  Blocks: {
    /**
     * Customize how each item renders in the menu. Falls back to
     * `itemToString(item)` when no block is supplied. The field's own text
     * uses `itemToString` unless a `selectedItem` block renders it.
     */
    default: [item: T];
    /**
     * Customize how the selected item renders in the closed field, as Carbon
     * React's `renderSelectedItem`. Falls back to `itemToString(item)`; the
     * field button's `title` always uses it.
     */
    selectedItem: [item: T];
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the field.
     * Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  } & FieldTitleBlocks &
    FieldValidationBlocks &
    FieldHelperBlocks;
}

/**
 * `Dropdown` is a single-select field that opens a listbox of items on
 * click. Like Carbon React's, it's built on the internal ListBox parts;
 * Carbon's CSS positions the menu below (or, with `@direction="top"`, above)
 * the field, or Floating UI does with `@autoAlign` or the
 * `enable-v12-dynamic-floating-styles` flag, and focus stays on the
 * field while the arrow keys move the highlight (`aria-activedescendant`).
 *
 * ```gjs
 * import { Dropdown } from 'carbon-components-ember/components';
 *
 * <template>
 *   <Dropdown
 *     @titleText='Choose an option'
 *     @label='Select an option'
 *     @items={{array 'Option 1' 'Option 2' 'Option 3'}}
 *     @onChange={{this.handleChange}}
 *   />
 * </template>
 * ```
 */
export default class Dropdown<T> extends Component<DropdownSignature<T>> {
  @tracked isOpen = false;
  @tracked highlightedIndex = -1;
  @tracked isFocused = false;
  @tracked internalSelectedItem: T | null;

  featureFlags = new ScopedFeatureFlags(this);
  guid = guidFor(this);

  // What's typed within half a second of the last key is one search, as in
  // downshift. A raw timer, so tests don't wait it out.
  searchBuffer = '';

  resetSearchBuffer = task({ restartable: true }, async () => {
    await rawTimeout(500);
    this.searchBuffer = '';
  });

  constructor(owner: Owner, args: DropdownSignature<T>['Args']) {
    super(owner, args);
    this.internalSelectedItem = args.initialSelectedItem ?? null;
  }

  get id() {
    return this.args.id ?? `dropdown-${this.guid}`;
  }

  get labelId() {
    return `${this.id}-label`;
  }

  get buttonId() {
    return `${this.id}-toggle-button`;
  }

  get menuId() {
    return `${this.id}-menu`;
  }

  get field() {
    return fieldState(this.id, this.args);
  }

  get invalidId() {
    return this.field.invalidId;
  }

  get warnId() {
    return this.field.warnId;
  }

  get helperId() {
    return this.field.helperId;
  }

  describedBy = (hasHelperBlock: boolean) => {
    if (this.isInvalid) {
      return this.invalidId;
    }

    if (this.isWarn) {
      return this.warnId;
    }

    if (this.showHelperText(hasHelperBlock)) {
      return this.helperId;
    }

    return undefined;
  };

  itemId = (index: number): string => {
    return `${this.menuId}-item-${index}`;
  };

  // None while the highlight is past the end of `@items`, once they change.
  get activeDescendant(): string | undefined {
    return this.isOpen &&
      this.highlightedIndex >= 0 &&
      this.highlightedIndex < this.args.items.length
      ? this.itemId(this.highlightedIndex)
      : undefined;
  }

  // As in Carbon React, the invalid or warning text replaces the helper.
  showHelperText = (hasHelperBlock: boolean) =>
    (hasHelperBlock || !!this.args.helperText) &&
    !this.isInline &&
    !this.args.isFluid &&
    !this.isInvalid &&
    !this.isWarn;

  get selectedItem(): T | null {
    return this.args.selectedItem !== undefined
      ? this.args.selectedItem
      : this.internalSelectedItem;
  }

  get isInline() {
    return this.args.type === 'inline';
  }

  get isInvalid() {
    return this.field.invalid;
  }

  get isWarn() {
    return this.field.warn;
  }

  get isReadOnly() {
    return this.field.readOnly;
  }

  get direction() {
    return this.args.direction ?? 'bottom';
  }

  get autoAlign() {
    return resolveAutoAlign(this.featureFlags, this.args.autoAlign);
  }

  get floatsMenu() {
    return floats(this.featureFlags, this.args.autoAlign) && this.isOpen;
  }

  // For the `selectedItem` block, which only renders with a selection.
  get selection() {
    return this.selectedItem as T;
  }

  get triggerText() {
    return this.selectedItem !== null
      ? this.itemToString(this.selectedItem)
      : this.args.label;
  }

  get wrapperClasses() {
    const classes = ['cds--dropdown__wrapper', 'cds--list-box__wrapper'];

    if (this.isInline) {
      classes.push(
        'cds--dropdown__wrapper--inline',
        'cds--list-box__wrapper--inline',
      );

      if (this.isInvalid) {
        classes.push(
          'cds--dropdown__wrapper--inline--invalid',
          'cds--list-box__wrapper--inline--invalid',
        );
      }
    }

    if (this.args.isFluid && this.isInvalid) {
      classes.push('cds--list-box__wrapper--fluid--invalid');
    }

    return classes.join(' ');
  }

  // Dropdown's own classes; ListBox adds the list-box ones.
  get dropdownClasses() {
    // No size classes without @size, so the field follows an enclosing
    // Layout's size, as in Carbon React.
    const classes = ['cds--dropdown'];

    if (this.args.size) {
      classes.push(`cds--dropdown--${this.args.size}`);
    }

    if (this.isInvalid) {
      classes.push('cds--dropdown--invalid');
    }

    if (this.isWarn) {
      classes.push('cds--dropdown--warning');
    }

    if (this.isOpen) {
      classes.push('cds--dropdown--open');
    }

    // As in Carbon React, only while nothing is selected.
    if (this.isFocused && this.selectedItem === null) {
      classes.push('cds--dropdown--focus');
    }

    if (this.isInline) {
      classes.push('cds--dropdown--inline');
    }

    if (this.args.disabled) {
      classes.push('cds--dropdown--disabled');
    }

    if (this.isReadOnly) {
      classes.push('cds--dropdown--readonly');
    }

    if (this.args.direction === 'top') {
      classes.push('cds--list-box--up');
    }

    if (this.autoAlign) {
      classes.push('cds--autoalign');
    }

    return classes.join(' ');
  }

  itemToString = (item: T): string =>
    (this.args.itemToString ?? defaultItemToString)(item);

  // As in Carbon React (downshift's `useSelect`), the menu opens on the
  // selected item, else on nothing; ArrowDown opens it on the first item
  // unless that's disabled.
  openMenu({ highlightFirst = false } = {}) {
    this.isOpen = true;
    const items = this.args.items;
    const selectedIndex =
      this.selectedItem !== null ? items.indexOf(this.selectedItem) : -1;

    this.highlightedIndex =
      selectedIndex >= 0 ||
      !highlightFirst ||
      items.length === 0 ||
      isItemDisabled(items[0])
        ? selectedIndex
        : 0;
  }

  close() {
    this.isOpen = false;
    this.highlightedIndex = -1;
  }

  // As in Carbon React, choosing the selected item again only closes the menu.
  selectItem = (item: T) => {
    if (item !== this.selectedItem) {
      if (this.args.selectedItem === undefined) {
        this.internalSelectedItem = item;
      }

      this.args.onChange?.({ selectedItem: item });
    }

    this.close();
  };

  handleTriggerClick = () => {
    if (this.args.disabled || this.args.readOnly) {
      return;
    }

    if (this.isOpen) {
      this.close();
    } else {
      this.openMenu();
    }
  };

  handleTriggerKeydown = (event: KeyboardEvent) => {
    if (this.args.readOnly) {
      // As in Carbon React, they don't scroll the page either.
      if (['ArrowDown', 'ArrowUp', ' ', 'Enter'].includes(event.key)) {
        event.preventDefault();
      }

      return;
    }

    if (this.args.disabled) {
      return;
    }

    // As in Carbon React, the open menu's highlight takes the outline over.
    if (event.key === 'ArrowDown') {
      this.isFocused = false;
    } else if (event.key === 'Enter' && !this.isOpen) {
      this.isFocused = true;
    }

    const items = this.args.items;

    switch (event.key) {
      case 'ArrowDown':
      case 'ArrowUp':
        // As in Carbon React, ArrowUp on the closed field does nothing (the
        // page can scroll); only ArrowDown opens the menu.
        if (!this.isOpen && event.key === 'ArrowUp') {
          break;
        }

        event.preventDefault();

        if (!this.isOpen) {
          // Alt+ArrowDown only opens it.
          this.openMenu({ highlightFirst: !event.altKey });
        } else if (event.key === 'ArrowUp' && event.altKey) {
          this.selectHighlighted();
        } else {
          this.highlightedIndex = nextEnabledIndex(
            items,
            this.highlightedIndex,
            event.key === 'ArrowDown' ? 1 : -1,
            { loop: false },
          );
        }

        break;
      case 'Enter':
      case ' ':
        // Mid-typeahead in the open menu, a space is part of what's typed
        // ("Option 1"); on the closed field it opens the menu.
        if (event.key === ' ' && this.isOpen && this.searchBuffer) {
          event.preventDefault();
          this.handleCharacterKey(' ');
          break;
        }

        event.preventDefault();

        if (this.isOpen) {
          this.selectHighlighted();
        } else {
          this.openMenu();
        }

        break;
      case 'Escape':
        if (this.isOpen) {
          event.preventDefault();
          this.close();
        }

        break;
      case 'Home':
      case 'End':
        // As in Carbon React, these open the closed menu too.
        event.preventDefault();
        this.isOpen = true;
        this.highlightedIndex =
          event.key === 'Home'
            ? enabledIndex(items, 0)
            : enabledIndex(items, items.length - 1, true);
        break;
      case 'PageUp':
      case 'PageDown':
        if (this.isOpen) {
          event.preventDefault();
          this.highlightedIndex = nextEnabledIndex(
            items,
            this.highlightedIndex,
            event.key === 'PageDown' ? 10 : -10,
            { loop: false },
          );
        }

        break;
      case 'Tab':
        if (this.isOpen) {
          this.close();
        }

        break;
      default:
        if (
          event.key.length === 1 &&
          !event.altKey &&
          !event.ctrlKey &&
          !event.metaKey
        ) {
          this.handleCharacterKey(event.key);
        }

        break;
    }
  };

  // Enter, Space and Alt+ArrowUp in the open menu choose the highlighted
  // item, or only close the menu without one.
  selectHighlighted() {
    const item = this.args.items[this.highlightedIndex];

    if (
      this.highlightedIndex >= 0 &&
      item !== undefined &&
      !isItemDisabled(item)
    ) {
      this.selectItem(item);
    } else {
      this.close();
    }
  }

  // As in Carbon React, typing opens the menu on the next item that starts
  // with what's been typed, from the selected one while it's closed, without
  // choosing it.
  handleCharacterKey(key: string) {
    const items = this.args.items;
    const current =
      !this.isOpen && this.selectedItem !== null
        ? items.indexOf(this.selectedItem)
        : this.highlightedIndex;

    this.searchBuffer += key;
    void this.resetSearchBuffer.perform();
    this.isOpen = true;
    this.highlightedIndex = typeaheadIndex(
      items,
      items.map((item) => this.itemToString(item)),
      this.searchBuffer,
      current,
    );
  }

  handleItemClick = (item: T) => {
    if (this.args.disabled || this.args.readOnly || isItemDisabled(item)) {
      return;
    }

    this.selectItem(item);
  };

  // As in Carbon React, hovering an item only styles it, and leaving the
  // menu takes the highlight away.
  handleMenuMouseLeave = () => {
    this.highlightedIndex = -1;
  };

  handleFocus = () => {
    this.isFocused = true;
  };

  handleBlur = () => {
    this.isFocused = false;
    // Only the field button is ever focusable, so a blur means focus moved
    // somewhere else entirely (another field, Tab, or a click outside) -
    // `preventMenuMouseDown` below stops a click on a menu item from
    // triggering this in the first place.
    this.close();
  };

  preventMenuMouseDown = (event: MouseEvent) => {
    // Keeps focus on the field button when clicking an item, the same way
    // downshift does - otherwise the button would blur (and the menu would
    // close, see `handleBlur`) before the item's own click handler runs.
    event.preventDefault();
  };

  <template>
    {{~this.featureFlags.marker~}}
    <div
      class="{{this.wrapperClasses}}
        {{if
          (if @hasBlocks @hasBlocks.decorator (has-block 'decorator'))
          'cds--list-box__wrapper--decorator'
        }}"
      ...attributes
    >
      {{#if (or (has-block "titleText") @titleText)}}
        <label
          id={{this.labelId}}
          for={{this.buttonId}}
          class="cds--label
            {{if @disabled 'cds--label--disabled'}}
            {{if this.isReadOnly 'cds--label--readonly'}}
            {{if @hideLabel 'cds--visually-hidden'}}"
        >
          {{~unless (has-block "titleText") @titleText~}}
          {{~yield to="titleText"~}}
        </label>
      {{/if}}
      <ListBox
        id={{@id}}
        class={{this.dropdownClasses}}
        @size={{@size}}
        @disabled={{@disabled}}
        @isOpen={{this.isOpen}}
        @invalid={{this.isInvalid}}
        @warn={{this.isWarn}}
      >
        {{#if this.isInvalid}}
          <WarningFilled @size="16" @svgClass="cds--list-box__invalid-icon" />
        {{else if this.isWarn}}
          <WarningAltFilled
            @size="16"
            @svgClass="cds--list-box__invalid-icon cds--list-box__invalid-icon--warning"
          />
        {{/if}}
        <button
          type="button"
          id={{this.buttonId}}
          class="cds--list-box__field"
          title={{this.triggerText}}
          role="combobox"
          tabindex="0"
          aria-haspopup="listbox"
          aria-expanded={{if this.isOpen "true" "false"}}
          aria-controls={{this.menuId}}
          aria-activedescendant={{this.activeDescendant}}
          aria-labelledby={{if
            (or (has-block "titleText") @titleText)
            this.labelId
          }}
          aria-describedby={{this.describedBy (has-block "helperText")}}
          aria-disabled={{if @readOnly "true"}}
          disabled={{@disabled}}
          {{on "click" this.handleTriggerClick}}
          {{on "keydown" this.handleTriggerKeydown}}
          {{on "focus" this.handleFocus}}
          {{on "blur" this.handleBlur}}
        >
          <span class="cds--list-box__label">
            {{~#if
              (if @hasBlocks @hasBlocks.selectedItem (has-block "selectedItem"))
            ~}}
              {{~#if (eq this.selectedItem null)~}}
                {{@label}}
              {{~else~}}
                {{yield this.selection to="selectedItem"}}
              {{~/if~}}
            {{~else~}}
              {{this.triggerText}}
            {{~/if~}}
          </span>
          <ListBoxMenuIcon
            @isOpen={{this.isOpen}}
            @translateWithId={{@translateWithId}}
          />
        </button>
        {{#if (if @hasBlocks @hasBlocks.decorator (has-block "decorator"))}}
          <div class="cds--list-box__inner-wrapper--decorator">
            {{~yield (component AILabel size="mini") to="decorator"~}}
          </div>
        {{/if}}
        <ListBoxMenu
          @id={{this.menuId}}
          aria-labelledby={{if
            (or (has-block "titleText") @titleText)
            this.labelId
          }}
          {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- keeps focus on the field, see preventMenuMouseDown }}
          {{on "mousedown" this.preventMenuMouseDown}}
          {{on "mouseleave" this.handleMenuMouseLeave}}
          {{scrollToHighlighted this.highlightedIndex}}
          {{positionMenu
            enabled=this.floatsMenu
            placement=this.direction
            autoAlign=this.autoAlign
            fitHeight=true
          }}
        >
          {{~#if this.isOpen~}}
            {{#each @items key="@identity" as |item index|}}
              <ListBoxMenuItem
                id={{this.itemId index}}
                {{! eslint-disable-next-line ember/template-require-context-role -- ListBoxMenu is the role="listbox" }}
                role="option"
                aria-selected={{if (eq item this.selectedItem) "true" "false"}}
                aria-disabled={{if (isItemDisabled item) "true" "false"}}
                @disabled={{isItemDisabled item}}
                @isActive={{eq item this.selectedItem}}
                @isHighlighted={{eq index this.highlightedIndex}}
                @title={{this.itemToString item}}
                {{on "click" (fn this.handleItemClick item)}}
              >
                {{~#if (if @hasBlocks @hasBlocks.default (has-block))~}}
                  {{yield item}}
                {{~else~}}
                  {{this.itemToString item}}
                {{~/if~}}
                {{~#if (eq item this.selectedItem)~}}
                  <Checkmark
                    @size="16"
                    @svgClass="cds--list-box__menu-item__selected-icon"
                  />
                {{~/if~}}
              </ListBoxMenuItem>
            {{/each}}
          {{~/if~}}
        </ListBoxMenu>
      </ListBox><ListBoxMessage
        @isFluid={{@isFluid}}
        @invalid={{this.isInvalid}}
        @invalidTextId={{this.invalidId}}
        @warn={{this.isWarn}}
        @warnTextId={{this.warnId}}
      >
        <:invalidText>
          {{~unless (has-block "invalidText") @invalidText~}}
          {{~yield to="invalidText"~}}
        </:invalidText>
        <:warnText>
          {{~unless (has-block "warnText") @warnText~}}
          {{~yield to="warnText"~}}
        </:warnText>
      </ListBoxMessage>
      {{#if (this.showHelperText (has-block "helperText"))}}
        <div
          id={{this.helperId}}
          class="cds--form__helper-text
            {{if @disabled 'cds--form__helper-text--disabled'}}"
        >{{unless (has-block "helperText") @helperText}}{{yield
            to="helperText"
          }}</div>
      {{/if}}
    </div>
  </template>
}
