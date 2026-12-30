/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { tracked } from '@glimmer/tracking';
import Search from '../search.gts';
import { afterBlur } from '../../utils/after-blur.ts';
import { afterRender } from '../../utils/after-render.ts';
import { translator } from '../../utils/translator.ts';

import type { SearchSignature } from '../search.gts';
import type { TableToolbarSignature } from './table-toolbar.gts';

export type TableToolbarSearchTranslationId =
  | 'carbon.table.toolbar.search.label'
  | 'carbon.table.toolbar.search.placeholder';

/** Expands or collapses the search, as the handlers `@onFocus` and `@onBlur` replace do. */
export type TableToolbarSearchHandleExpand = (
  event: Event,
  newValue?: boolean,
) => void;

export interface TableToolbarSearchSignature {
  Element: SearchSignature['Element'];
  Args: {
    /** Classes for the search's wrapper. `class` and other attributes go on the `<input>`. */
    className?: string;
    /**
     * Names the clear button.
     * @default 'Clear search input'
     */
    closeButtonLabelText?: SearchSignature['Args']['closeButtonLabelText'];
    /** Starts the search expanded, when `@expanded` isn't set. */
    defaultExpanded?: boolean;
    /** The field's initial value. Calls `@onChange` with it once, as Carbon React does. */
    defaultValue?: string;
    /** Disables the search. */
    disabled?: boolean;
    /** Whether the search is expanded. When set, it is yours to keep: update it from `@onExpand`. */
    expanded?: boolean;
    /** The input's id. Defaults to a generated one. */
    id?: string;
    /** Whether the search's clear button shows, as `@isExpanded` of `Search`. */
    isExpanded?: SearchSignature['Args']['isExpanded'];
    /**
     * The input's label.
     * @default 'Filter table'
     */
    labelText?: string;
    /** Replaces collapsing the search when it loses focus without a value. */
    onBlur?: (
      event: FocusEvent,
      handleExpand: TableToolbarSearchHandleExpand,
    ) => void;
    /**
     * Called with the `input` event and the field's value as it changes, and
     * once at first with `''` and `@defaultValue`, if there is one.
     */
    onChange?: (
      event: '' | (Event & { target: HTMLInputElement }),
      value?: string,
    ) => void;
    /** Called once the field is cleared. */
    onClear?: () => void;
    /** Called when the search expands or collapses, with whether it now expands. */
    onExpand?: (event: Event, newExpand: boolean) => void;
    /** Replaces expanding the search when it gains focus. */
    onFocus?: (
      event: FocusEvent,
      handleExpand: TableToolbarSearchHandleExpand,
    ) => void;
    /**
     * Keeps the search open, rather than expanding on focus.
     * @default false
     */
    persistent?: boolean;
    /** The magnifier's icon. Defaults to the search icon. */
    renderIcon?: SearchSignature['Args']['renderIcon'];
    /** More classes for the search's wrapper. */
    searchContainerClass?: string;
    /** The search's size. Defaults to the toolbar's. */
    size?: SearchSignature['Args']['size'];
    /**
     * The size of the `TableToolbar` it is in, used without `@size`. Set by
     * the `TableToolbarContent` that yields it.
     */
    toolbarSize?: TableToolbarSignature['Args']['size'];
    /**
     * Returns the text for each message, or `undefined` for the app's
     * translation (`carbon.i18n`), else Carbon's English.
     */
    translateWithId?: (
      id: TableToolbarSearchTranslationId,
    ) => string | undefined;
    /** The field's value. It goes back to this unless you update it as the user types. */
    value?: SearchSignature['Args']['value'];
  };
}

const defaultTranslations: Record<TableToolbarSearchTranslationId, string> = {
  'carbon.table.toolbar.search.label': 'Filter table',
  'carbon.table.toolbar.search.placeholder': 'Filter table',
};

/**
 * The filter field of a `TableToolbar`, as Carbon React's `TableToolbarSearch`:
 * a search that expands when focused, unless `@persistent`.
 */
export default class TableToolbarSearch extends Component<TableToolbarSearchSignature> {
  @tracked private expandedState: boolean;
  @tracked private value: string;
  private uniqueId = `table-toolbar-search-${guidFor(this)}`;

  constructor(
    owner: ConstructorParameters<typeof Component>[0],
    args: TableToolbarSearchSignature['Args'],
  ) {
    super(owner, args);
    this.expandedState = Boolean(args.defaultExpanded || args.defaultValue);
    this.value = args.defaultValue ?? '';

    // After the render, as the callback may set state the render read.
    if (args.defaultValue) {
      afterRender(this, () => this.args.onChange?.('', args.defaultValue));
    }
  }

  get expanded() {
    return this.args.expanded ?? this.expandedState;
  }

  get size() {
    return this.args.size ?? this.args.toolbarSize;
  }

  get classes() {
    const { args } = this;

    return [
      args.className,
      args.searchContainerClass,
      this.expanded && 'cds--toolbar-search-container-active',
      args.disabled && 'cds--toolbar-search-container-disabled',
      !args.persistent && 'cds--toolbar-search-container-expandable',
      args.persistent && 'cds--toolbar-search-container-persistent',
    ]
      .filter(Boolean)
      .join(' ');
  }

  private t = translator(
    this,
    'table-toolbar-search',
    () => this.args.translateWithId,
    defaultTranslations,
  );

  get labelText() {
    return this.args.labelText || this.t('carbon.table.toolbar.search.label');
  }

  get placeholder() {
    return this.t('carbon.table.toolbar.search.placeholder');
  }

  handleExpand: TableToolbarSearchHandleExpand = (
    event,
    newValue = !this.expanded,
  ) => {
    if (this.args.disabled) {
      return;
    }

    if (this.args.expanded === undefined && !this.args.persistent) {
      this.expandedState = newValue;
    }

    this.args.onExpand?.(event, newValue);
  };

  handleInput = (event: Event) => {
    const { value } = event.target as HTMLInputElement;

    this.value = value;
    this.args.onChange?.(event as Event & { target: HTMLInputElement }, value);
  };

  handleFocus = (event: FocusEvent) => {
    if (this.args.onFocus) {
      this.args.onFocus(event, this.handleExpand);
    } else {
      this.handleExpand(event, true);
    }
  };

  handleBlur = (event: FocusEvent) => {
    afterBlur(this, event, () => {
      if (this.args.onBlur) {
        this.args.onBlur(event, this.handleExpand);
      } else if (!this.value) {
        this.handleExpand(event, false);
      }
    });
  };

  <template>
    <Search
      @className={{this.classes}}
      @closeButtonLabelText={{@closeButtonLabelText}}
      @defaultValue={{@defaultValue}}
      @disabled={{@disabled}}
      @id={{if @id @id this.uniqueId}}
      @isExpanded={{@isExpanded}}
      @labelText={{this.labelText}}
      @onClear={{@onClear}}
      @renderIcon={{@renderIcon}}
      @size={{this.size}}
      @value={{@value}}
      placeholder={{this.placeholder}}
      tabindex="0"
      {{on "input" this.handleInput}}
      {{on "focus" this.handleFocus}}
      {{on "blur" this.handleBlur}}
      ...attributes
    />
  </template>
}
