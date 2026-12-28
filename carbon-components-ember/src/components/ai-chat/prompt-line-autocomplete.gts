/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { task, timeout } from 'ember-concurrency';
import { guidFor } from '@ember/object/internals';
import SendFilled from '../icons/send-filled.ts';
import { resetTriggerChangeState } from './-prompt-line/tiptap/trigger-utils.ts';
import { textDefaults } from '../../utils/translator.ts';
import { afterRender } from '../../utils/after-render.ts';
import './prompt-line-autocomplete.scss';
import './prompt-line.scss';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type { IconComponent } from '../icon.gts';
import type { PromptLineApi } from './prompt-line.gts';
import type {
  AutocompleteConfig,
  BaseSuggestionConfig,
  StartersConfig,
  SuggestionItem,
  SuggestionItemGroup,
  TriggerChangeEventDetail,
  TriggerSuggestionConfig,
} from './-prompt-line/tiptap/types.ts';

/** Optional header shown above the list. */
export interface HeaderConfig {
  showHeader: boolean;
  title: string;
}

/**
 * Localized strings. All fields are required so callers explicitly provide
 * every user-visible/announced string when overriding.
 */
export interface AutocompleteI18n {
  noSuggestions: string;
  suggestionsAvailable: (count: number) => string;
  itemNavigation: (
    label: string,
    description: string | undefined,
    groupLabel: string | undefined,
    position: string,
  ) => string;
  itemInserted: (label: string) => string;
  itemSent: (label: string) => string;
  suggestionsClosed: string;
  listboxLabel: string;
  /** Label for the implicit group wrapping ungrouped items when real groups are also present. */
  nonGroupedItemsLabel: string;
}

export const defaultAutocompleteI18n: AutocompleteI18n = {
  noSuggestions: 'No suggestions.',
  suggestionsAvailable: (count) =>
    `${count} suggestion${count === 1 ? '' : 's'}. Use up and down arrows to move, Enter to pick, Escape to close.`,
  itemNavigation: (label, description, groupLabel, position) =>
    `${label}${description ? `, ${description}` : ''}${groupLabel ? `, ${groupLabel}` : ''}, ${position}`,
  itemInserted: (label) => `${label} inserted.`,
  itemSent: (label) => `${label} sent.`,
  suggestionsClosed: 'Suggestions closed.',
  listboxLabel: 'Autocomplete options',
  nonGroupedItemsLabel: 'Non-grouped options',
};

/** What a `renderCustomList` block gets. */
export interface PromptLineCustomListArgs {
  /** Which suggestions these are: the config they come from. */
  type: 'mention' | 'command' | 'autocomplete' | 'starter';
  /** The suggestions, in the order the arrow keys go through them. */
  items: SuggestionItem[];
  /** The text typed after the trigger. */
  query: string;
  /**
   * The suggestion the arrow keys are on, which Enter picks. The keys work as
   * in the default list, while focus stays in the editor: mark this one as
   * active. With `role="option"` and `aria-selected="true"`, it's also
   * scrolled into view.
   */
  activeItem: SuggestionItem | undefined;
  /** Inserts a suggestion into the editor. */
  onSelect: (item: SuggestionItem) => void;
  /** Sends text to the chat without the editor, through `@onItemSend`. */
  onSend: (text: string) => void;
  /** Closes the list. */
  onDismiss: () => void;
}

export interface PromptLineAutocompleteSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The `PromptLineApi` handle from the paired `PromptLine`'s `@onReady`.
     * Read only inside event handlers (click, keydown, outside-click) — never
     * during render/modifier setup — so there is no ordering requirement
     * against when the paired `PromptLine`'s `@onReady` actually fires.
     */
    promptLine?: PromptLineApi;
    /** `@`-style mention trigger config. */
    mention?: TriggerSuggestionConfig;
    /** `/`-style command trigger config. */
    command?: TriggerSuggestionConfig;
    /** Live-typeahead autocomplete config (no trigger character). */
    autocomplete?: AutocompleteConfig;
    /** Starter prompts shown while the editor is empty and focused. */
    starters?: StartersConfig;
    /**
     * When `true`, the "send directly" click path (see `BaseSuggestionConfig.disableDirectSend`) becomes a no-op instead of firing `@onItemSend`.
     * @default false
     */
    isSendDisabled?: boolean;
    /** Overrides the suggestions' announcements and labels. Each entry left out keeps its default: the app's translation (`carbon.i18n`), else English. */
    i18n?: Partial<AutocompleteI18n>;
    /** Shows a header above the suggestions: `showHeader` turns it on and `title` is its text. */
    headerConfig?: HeaderConfig;
    /**
     * Whether the list is attached to another element, such as the editor
     * below it. When `true`, the default, its bottom corners aren't rounded.
     * @default true
     */
    attached?: boolean;
    /**
     * Fires after a starter is inserted into the editor (the
     * `disableDirectSend: true` path only) with the editor's full raw text, so
     * the host can trigger send. Skipped when `@isSendDisabled`.
     */
    onStarterSelected?: (text: string) => void;
    /** Fires after any item is inserted into the editor (the `disableDirectSend: true` path, all trigger types). */
    onItemSelected?: (item: SuggestionItem) => void;
    /**
     * Fires when an item is activated on the default "send directly" path
     * (`disableDirectSend` unset/false) with the item's `value ?? label` —
     * this component never touches the editor for this path, the host owns
     * actually sending. Skipped (and the popup stays open) when `@isSendDisabled`.
     */
    onItemSend?: (text: string) => void;
    /**
     * Ancestor element to listen on for the bubbling `cds-aichat-trigger-change`
     * DOM event, editor keydown forwarding, and outside-click/focusout
     * detection. Defaults to the closest `.cds-aichat-prompt-line-shell`
     * ancestor, or this component's own parent element if there isn't one —
     * override for standalone use (a `PromptLine` not inside a
     * `PromptLineShell`), same spirit as `Menu`'s `@target`/`DatePicker`'s
     * `@appendTo`.
     */
    target?: HTMLElement;
  };
  Blocks: {
    /**
     * Replaces the list of suggestions, as upstream's `renderCustomList`,
     * while there are any. `<Default />` renders the list as it would without
     * the block, to wrap it or leave some lists as they are, and takes its own
     * `@headerConfig` and `@attached`.
     */
    renderCustomList: [
      list: PromptLineCustomListArgs,
      Default: WithBoundArgs<
        typeof SuggestionList,
        | 'groups'
        | 'hasGroups'
        | 'activeIndex'
        | 'activeOptionId'
        | 'label'
        | 'onItemClick'
        | 'onItemMouseEnter'
      >,
    ];
  };
}

interface ListEntry {
  item: SuggestionItem;
  index: number;
  optionId: string;
  isDisabled: boolean;
  isFirst: boolean;
  isLast: boolean;
  avatarUrl?: string;
  avatarIcon?: IconComponent;
  showSendIcon: boolean;
}

interface ListGroup {
  key: string;
  title?: string;
  ariaLabel?: string;
  labelId?: string;
  entries: ListEntry[];
}

interface ItemRowSignature {
  Element: HTMLLIElement;
  Args: {
    entry: ListEntry;
    isActive: boolean;
    hasHeader?: boolean;
    onItemClick: (item: SuggestionItem) => void;
    onItemMouseEnter: (index: number) => void;
  };
}

const ItemRow: TOC<ItemRowSignature> = <template>
  <li
    id={{@entry.optionId}}
    role="option"
    tabindex="-1"
    aria-selected={{if @isActive "true" "false"}}
    aria-disabled={{if @entry.isDisabled "true" "false"}}
    class="cds-aichat-autocomplete-item
      {{if @isActive 'cds-aichat-autocomplete-item--active'}}
      {{if @entry.isDisabled 'cds-aichat-autocomplete-item--disabled'}}
      {{if
        (and @entry.isFirst (not @hasHeader))
        'cds-aichat-autocomplete-item--first'
      }}
      {{if @entry.isLast 'cds-aichat-autocomplete-item--last'}}"
    {{on "click" (fn @onItemClick @entry.item)}}
    {{on "mouseenter" (fn @onItemMouseEnter @entry.index)}}
    ...attributes
  >
    <div class="cds-aichat-autocomplete-item__content">
      {{#if @entry.avatarUrl}}
        <div class="cds-aichat-autocomplete-item__avatar">
          <img src={{@entry.avatarUrl}} alt="" />
        </div>
      {{else if @entry.avatarIcon}}
        <div class="cds-aichat-autocomplete-item__avatar">
          <@entry.avatarIcon @size={{16}} />
        </div>
      {{/if}}
      <div class="cds-aichat-autocomplete-item__text">
        <div class="cds-aichat-autocomplete-item__label">
          {{! Upstream's typed/remainder label split is permanently dead code (see class doc) - always rendered plain, under __label-remainder so the disabled-state color rule still applies. }}
          <span
            class="cds-aichat-autocomplete-item__label-remainder"
          >{{@entry.item.label}}</span>
        </div>
        {{#if @entry.item.description}}
          <div
            class="cds-aichat-autocomplete-item__description"
          >{{@entry.item.description}}</div>
        {{/if}}
      </div>
    </div>
    {{#if @entry.showSendIcon}}
      <span aria-hidden="true" class="cds-aichat-autocomplete-item__send-icon">
        <SendFilled @size="16" />
      </span>
    {{/if}}
  </li>
</template>;

interface SuggestionListSignature {
  Element: HTMLDivElement;
  Args: {
    groups: ListGroup[];
    hasGroups: boolean;
    activeIndex: number;
    activeOptionId?: string;
    label: string;
    headerConfig?: HeaderConfig;
    attached?: boolean;
    onItemClick: (item: SuggestionItem) => void;
    onItemMouseEnter: (index: number) => void;
  };
}

const SuggestionList: TOC<SuggestionListSignature> = <template>
  <div
    class="cds-aichat-autocomplete
      {{unless (eq @attached false) 'cds-aichat-autocomplete--attached'}}"
    ...attributes
  >
    {{#if @headerConfig.showHeader}}
      <div class="cds-aichat-autocomplete__header">
        <span
          class="cds-aichat-autocomplete__title"
        >{{@headerConfig.title}}</span>
      </div>
    {{/if}}
    <ul
      class="cds-aichat-autocomplete__items"
      role="listbox"
      tabindex="0"
      aria-label={{@label}}
      aria-activedescendant={{@activeOptionId}}
    >
      {{#each @groups key="key" as |group|}}
        {{#if @hasGroups}}
          <ul
            role="group"
            class="cds-aichat-autocomplete-item-group__items"
            aria-label={{group.ariaLabel}}
            aria-labelledby={{group.labelId}}
          >
            {{#if group.title}}
              <li
                role="presentation"
                id={{group.labelId}}
                class="cds-aichat-autocomplete-item-group__title"
              >
                {{~group.title~}}
              </li>
            {{/if}}
            {{#each group.entries key="optionId" as |entry|}}
              <ItemRow
                @entry={{entry}}
                @isActive={{eq entry.index @activeIndex}}
                @hasHeader={{@headerConfig.showHeader}}
                @onItemClick={{@onItemClick}}
                @onItemMouseEnter={{@onItemMouseEnter}}
              />
            {{/each}}
          </ul>
        {{else}}
          {{#each group.entries key="optionId" as |entry|}}
            <ItemRow
              @entry={{entry}}
              @isActive={{eq entry.index @activeIndex}}
              @hasHeader={{@headerConfig.showHeader}}
              @onItemClick={{@onItemClick}}
              @onItemMouseEnter={{@onItemMouseEnter}}
            />
          {{/each}}
        {{/if}}
      {{/each}}
    </ul>
  </div>
</template>;

/**
 * Partition a flat `SuggestionItem[]` into ungrouped items and derived
 * `SuggestionItemGroup[]`, preserving first-occurrence order of each
 * `groupId`. Ported from `@carbon/ai-chat-components`' `autocomplete-controller.ts`'s
 * `itemsToGroups`, unchanged in substance.
 */
function itemsToGroups(flat: SuggestionItem[]): {
  items: SuggestionItem[];
  groups: SuggestionItemGroup[];
} {
  const items: SuggestionItem[] = [];
  const groupMap = new Map<string, SuggestionItemGroup>();
  const groupOrder: string[] = [];

  for (const item of flat) {
    if (!item.groupId) {
      items.push(item);
      continue;
    }

    let group = groupMap.get(item.groupId);

    if (!group) {
      group = { id: item.groupId, title: item.groupTitle ?? '', items: [] };
      groupMap.set(item.groupId, group);
      groupOrder.push(item.groupId);
    }

    group.items.push(item);
  }

  return {
    items,
    groups: groupOrder
      .map((id) => groupMap.get(id))
      .filter((g): g is SuggestionItemGroup => g !== undefined),
  };
}

/** Resolve a config's `items` field (array or async resolver), applying `minQueryLength` filtering. Ported unchanged. */
async function resolveConfigItems(
  config: BaseSuggestionConfig,
  query: string,
): Promise<SuggestionItem[]> {
  const minQueryLength = config.minQueryLength ?? 0;

  if (query.length < minQueryLength) {
    return [];
  }

  if (typeof config.items === 'function') {
    return Promise.resolve(config.items(query));
  }

  if (!query) {
    return config.items;
  }

  const lower = query.toLowerCase();

  return config.items.filter((item) =>
    item.label.toLowerCase().includes(lower),
  );
}

/**
 * The suggestion overlay for `PromptLine`'s mention (`@`), command (`/`),
 * autocomplete, and starter-prompt Tiptap extensions — typically rendered
 * inside a `PromptLineShell`'s `<:autocompleteContent>` block, paired with
 * exactly one `PromptLine` via `@promptLine` (its `@onReady` handle).
 *
 * Ember port of `@carbon/ai-chat-components`' `autocomplete-controller.ts`
 * (`AutocompleteController` + `<cds-aichat-autocomplete-controller>`) and
 * `prompt-line/autocomplete/src/autocomplete.ts` (`<cds-aichat-autocomplete>`)
 * — upstream's own two-layer split (a framework-agnostic controller class
 * wrapped by a thin Lit element, driving a *separate* Lit list element)
 * exists so the controller can be reused from a React hook too. Ember has no
 * such reuse pressure, so both layers are merged into this one component:
 * there's no `setListElement`/synthetic-keydown-forwarding indirection
 * upstream needs to bridge two separate custom elements — keydown is
 * handled directly against this component's own state.
 *
 * Also simplified rather than reproduced:
 * - **Event wiring uses direct DOM ancestry, not upstream's `closest('cds-aichat-prompt-line-shell')`-or-fallback-to-`this` custom-element-tag lookup.**
 *   `@target` (defaulting to the closest `.cds-aichat-prompt-line-shell`, or
 *   this component's own parent) is resolved once, from a plain no-args
 *   modifier on this component's own root — never from `@promptLine`
 *   itself, which would make the listener-attach modifier depend on a
 *   tracked value the paired `PromptLine`'s `@onReady` can write in the very
 *   same render pass (a backtracking-rerender hazard, since this component
 *   renders earlier in `PromptLineShell`'s DOM than `<:editor>` does).
 *   `@promptLine` is only ever read inside event handlers, at interaction
 *   time, well outside that render pass.
 * - **Selection for mention/command/autocomplete calls `PromptLineApi.selectSuggestion(item)`** —
 *   added in the previous port specifically as "the counterpart to a
 *   host-rendered popup's click/Enter handling" — rather than re-deriving
 *   the chip/text `insertContentAt` logic those extensions' own `command`
 *   callbacks (and `config.onSelect`) already implement and this component
 *   would otherwise have to duplicate.
 * - **Escape/outside-click calls `PromptLineApi.dismissSuggestion()`**
 *   (`@tiptap/suggestion`'s real `exitSuggestion`), genuinely closing the
 *   Suggestion plugin's own match-tracking state — upstream's raw JS
 *   equivalent (`AutocompleteController.dismiss()`) only clears its own
 *   local UI state and never touches the Suggestion plugin at all, so typing
 *   another character within the same still-open match range would
 *   immediately reopen it. `dismissSuggestion()` exists in this port
 *   precisely to close that gap.
 * - **The typed/remainder label-highlight split is dropped.** Upstream's own
 *   `<cds-aichat-autocomplete-controller>` never actually binds `.inputText=`
 *   on the list it renders, so the split (`_getLabelParts`, keyed off
 *   `inputText`) is permanently inert in the real, shipped wiring — always
 *   `{ typed: '', remainder: label }`. Rendering the plain label under the
 *   `__label-remainder` class (see `ItemRow`) reproduces the actual behavior
 *   exactly, without the dead comparison logic.
 *
 * A same-transaction race between independent trigger extensions is real
 * (see .claude/skills/port-ai-chat-component/SKILL.md) — installing more than
 * one of mention/command/autocomplete/starters can dispatch a same-tick
 * sequence like `starter(active) → mention(onStart) → null(starter's own
 * exit)`, where the *last* raw event is `null` even though a trigger is
 * genuinely active. This component defers ingestion of
 * `cds-aichat-trigger-change` events to a microtask, batches everything that
 * arrives before the flush, and resolves the batch to its last non-null
 * detail (clearing only when every event in the batch was `null`) — this is
 * new reconciliation logic with no upstream reference, since upstream's own
 * `AutocompleteController.handleTriggerChange` is last-event-wins and
 * reproduces the exact same race rather than fixing it. An explicit user
 * action (select/send/cancel) still updates local state and clears the
 * pending batch immediately/synchronously, so a stale queued event can't
 * fight a state change the user just caused.
 */
export default class PromptLineAutocomplete extends Component<PromptLineAutocompleteSignature> {
  defaultText = textDefaults(this, 'ai-chat.prompt-line-autocomplete', {
    'listbox-label': defaultAutocompleteI18n.listboxLabel,
    'no-suggestions': defaultAutocompleteI18n.noSuggestions,
    'non-grouped-items-label': defaultAutocompleteI18n.nonGroupedItemsLabel,
    'suggestions-closed': defaultAutocompleteI18n.suggestionsClosed,
  });

  countText = textDefaults<'suggestions-available', { count: number }>(
    this,
    'ai-chat.prompt-line-autocomplete',
    (_, { count }) => defaultAutocompleteI18n.suggestionsAvailable(count),
  );

  itemText = textDefaults<'item-inserted' | 'item-sent', { label: string }>(
    this,
    'ai-chat.prompt-line-autocomplete',
    (id, { label }) =>
      id === 'item-inserted'
        ? defaultAutocompleteI18n.itemInserted(label)
        : defaultAutocompleteI18n.itemSent(label),
  );

  positionText = textDefaults<
    'item-position',
    { index: number; total: number }
  >(
    this,
    'ai-chat.prompt-line-autocomplete',
    (_, { index, total }) => `${index} of ${total}`,
  );

  @tracked private trigger: TriggerChangeEventDetail | null = null;
  @tracked private items: SuggestionItem[] = [];
  /** The trigger `items` are for: `trigger` is ahead of it while they load. */
  @tracked private shown: TriggerChangeEventDetail | null = null;
  // -1 until the user moves through the list: nothing is active, and Enter
  // keeps sending the prompt.
  @tracked private focusedIndex = -1;
  @tracked private userHasNavigated = false;
  @tracked private regionA = '';
  @tracked private regionB = '';

  private useRegionA = true;
  private openAnnounced = false;
  private previousTotalItems = 0;
  private resolveToken = 0;
  private pendingBatch: Array<TriggerChangeEventDetail | null> = [];
  private batchScheduled = false;
  private popupElement: HTMLElement | null = null;
  private listenTarget: HTMLElement | null = null;
  private readonly labelIdBase = guidFor(this);

  private get i18n(): AutocompleteI18n {
    return {
      noSuggestions: this.defaultText('no-suggestions'),
      suggestionsAvailable: (count) =>
        this.countText('suggestions-available', { count }),
      // Joins what it's given, so it has nothing to translate.
      itemNavigation: defaultAutocompleteI18n.itemNavigation,
      itemInserted: (label) => this.itemText('item-inserted', { label }),
      itemSent: (label) => this.itemText('item-sent', { label }),
      suggestionsClosed: this.defaultText('suggestions-closed'),
      listboxLabel: this.defaultText('listbox-label'),
      nonGroupedItemsLabel: this.defaultText('non-grouped-items-label'),
      ...this.args.i18n,
    };
  }

  private get partition() {
    return itemsToGroups(this.items);
  }

  get hasGroups(): boolean {
    return this.partition.groups.length > 0;
  }

  // Cached and independent of `focusedIndex`, so moving the active option
  // (hover, arrow keys) doesn't rebuild every entry and re-render the list.
  @cached
  get listGroups(): ListGroup[] {
    const { items, groups } = this.partition;
    const showSendIcon = !this.disableDirectSend;
    let runningIndex = 0;

    const makeEntry = (item: SuggestionItem): ListEntry => {
      const index = runningIndex++;

      return {
        item,
        index,
        optionId: `${item.id}--option`,
        isDisabled: !!item.disabled,
        isFirst: false,
        isLast: false,
        avatarUrl: typeof item.avatar === 'string' ? item.avatar : undefined,
        avatarIcon:
          typeof item.avatar === 'string' || !item.avatar
            ? undefined
            : item.avatar,
        showSendIcon,
      };
    };

    const result: ListGroup[] = [];

    if (items.length > 0) {
      result.push({
        key: '__ungrouped__',
        ariaLabel:
          groups.length > 0 ? this.i18n.nonGroupedItemsLabel : undefined,
        entries: items.map(makeEntry),
      });
    }

    for (const [index, group] of groups.entries()) {
      result.push({
        key: group.id,
        title: group.title,
        // Not from the group's id, which may hold spaces.
        labelId: group.title ? `${this.labelIdBase}-group-${index}` : undefined,
        entries: group.items.map(makeEntry),
      });
    }

    // The first item has the list's top corners, unless a group's title does.
    const first = items.length > 0 ? result[0]?.entries[0] : undefined;
    const last = result.at(-1)?.entries.at(-1);

    if (first) {
      first.isFirst = true;
    }

    if (last) {
      last.isLast = true;
    }

    return result;
  }

  private get flatEntries(): ListEntry[] {
    return this.listGroups.flatMap((g) => g.entries);
  }

  get totalItemCount(): number {
    return this.flatEntries.length;
  }

  get hasItems(): boolean {
    return this.totalItemCount > 0;
  }

  get shownType() {
    return this.shown?.type as PromptLineCustomListArgs['type'];
  }

  get shownQuery(): string {
    return this.shown?.query ?? '';
  }

  // Cached, so moving through the list keeps the array.
  @cached
  get listItems(): SuggestionItem[] {
    return this.flatEntries.map((entry) => entry.item);
  }

  get activeItem(): SuggestionItem | undefined {
    return this.getItemAtIndex(this.activeIndex);
  }

  get activeOptionId(): string | undefined {
    if (!this.userHasNavigated) {
      return undefined;
    }

    return this.flatEntries[this.focusedIndex]?.optionId;
  }

  /** The index highlighted in the list: none until the user navigates. */
  get activeIndex(): number {
    return this.userHasNavigated ? this.focusedIndex : -1;
  }

  /** Tells the shell (the send control, in particular) whether the list is being navigated. */
  private setUserHasNavigated(value: boolean) {
    if (this.userHasNavigated === value) {
      return;
    }

    this.userHasNavigated = value;
    this.popupElement?.dispatchEvent(
      new CustomEvent('cds-aichat-autocomplete-navigated', {
        detail: { navigated: value },
        bubbles: true,
        composed: true,
      }),
    );
  }

  private getItemAtIndex(index: number): SuggestionItem | undefined {
    return this.flatEntries[index]?.item;
  }

  private groupTitleAt(index: number): string | undefined {
    let running = 0;

    for (const group of this.listGroups) {
      if (index < running + group.entries.length) {
        return group.title || group.ariaLabel;
      }

      running += group.entries.length;
    }

    return undefined;
  }

  private get disableDirectSend(): boolean | undefined {
    const trigger = this.trigger;

    if (!trigger) {
      return undefined;
    }

    switch (trigger.type) {
      case 'starter':
        return this.args.starters?.disableDirectSend;
      case 'mention':
      case 'command':
        return true;
      default:
        return this.args.autocomplete?.disableDirectSend;
    }
  }

  private configFor(
    type: string,
  ): BaseSuggestionConfig | TriggerSuggestionConfig | undefined {
    switch (type) {
      case 'mention':
        return this.args.mention;
      case 'command':
        return this.args.command;
      case 'autocomplete':
        return this.args.autocomplete;
      default:
        return undefined;
    }
  }

  private announce(message: string) {
    if (this.useRegionA) {
      this.regionA = message;
      this.regionB = '';
    } else {
      this.regionB = message;
      this.regionA = '';
    }

    this.useRegionA = !this.useRegionA;
  }

  // ---------------------------------------------------------------------
  // Trigger-change ingestion (batched — see class doc)
  // ---------------------------------------------------------------------

  private readonly handleTriggerChangeEvent = (event: Event) => {
    const detail =
      (event as CustomEvent<TriggerChangeEventDetail | null>).detail ?? null;

    this.pendingBatch.push(detail);

    if (this.batchScheduled) {
      return;
    }

    this.batchScheduled = true;
    void Promise.resolve().then(() => this.flushTriggerBatch());
  };

  private flushTriggerBatch() {
    this.batchScheduled = false;
    const batch = this.pendingBatch;

    this.pendingBatch = [];

    if (batch.length === 0 || this.isDestroying) {
      return;
    }

    let winner: TriggerChangeEventDetail | null = null;

    for (let i = batch.length - 1; i >= 0; i -= 1) {
      const candidate = batch[i];

      if (candidate) {
        winner = candidate;
        break;
      }
    }

    this.handleTriggerChange(winner);
  }

  private handleTriggerChange(detail: TriggerChangeEventDetail | null) {
    this.trigger = detail;

    if (!detail) {
      this.items = [];
      this.resolveToken++;
      this.openAnnounced = false;
      this.previousTotalItems = 0;
      this.focusedIndex = -1;
      this.setUserHasNavigated(false);
      void this.announceFilter.cancelAll();

      return;
    }

    // Another trigger's items can't complete this one while its own load.
    if (this.shown && this.shown.type !== detail.type) {
      this.items = [];
      this.openAnnounced = false;
    }

    this.kickoffResolve(detail);
  }

  private kickoffResolve(trigger: TriggerChangeEventDetail) {
    const token = ++this.resolveToken;

    void (async () => {
      const items = await this.resolveItems(trigger);

      if (this.isDestroying || this.resolveToken !== token) {
        return;
      }

      this.items = items;
      this.shown = trigger;
      this.focusedIndex = -1;
      this.setUserHasNavigated(false);

      if (items.length === 0) {
        this.openAnnounced = false;
        this.previousTotalItems = 0;
        void this.announceFilter.cancelAll();
        this.announce(this.i18n.noSuggestions);
      } else if (!this.openAnnounced) {
        this.openAnnounced = true;
        this.previousTotalItems = items.length;
        this.announce(this.i18n.suggestionsAvailable(items.length));
      } else if (items.length !== this.previousTotalItems) {
        // Debounced, so typing isn't interrupted by an announcement per key.
        this.previousTotalItems = items.length;
        void this.announceFilter.perform(items.length);
      }
    })();
  }

  private async resolveItems(
    trigger: TriggerChangeEventDetail,
  ): Promise<SuggestionItem[]> {
    if (trigger.type === 'starter') {
      return this.args.starters?.items ?? [];
    }

    const config = this.configFor(trigger.type);

    if (!config) {
      return [];
    }

    return resolveConfigItems(config, trigger.query);
  }

  /** Clears local state (and, unless `keepCoalesced`, the trigger-utils coalescing cache) immediately, dropping any queued-but-unflushed batch — used by every explicit user action so a stale event can't fight it. */
  private closeImmediately(keepCoalesced = false) {
    this.pendingBatch = [];
    this.trigger = null;
    this.items = [];
    this.resolveToken++;
    this.openAnnounced = false;
    this.previousTotalItems = 0;
    this.focusedIndex = -1;
    this.setUserHasNavigated(false);
    void this.announceFilter.cancelAll();

    if (!keepCoalesced) {
      const editor = this.args.promptLine?.getEditor();

      if (editor) {
        resetTriggerChangeState(editor);
      }
    }
  }

  readonly cancel = () => {
    if (!this.trigger && this.items.length === 0) {
      return;
    }

    this.announce(this.i18n.suggestionsClosed);
    this.closeImmediately();
    this.args.promptLine?.dismissSuggestion();
  };

  // ---------------------------------------------------------------------
  // Selection
  // ---------------------------------------------------------------------

  readonly handleItemClick = (item: SuggestionItem) => {
    if (item.disabled) {
      return;
    }

    if (!this.disableDirectSend) {
      this.send(item.value ?? item.label, item.label);
    } else {
      this.handleSelect(item);
    }
  };

  readonly handleCustomSend = (text: string) => this.send(text, text);

  private send(text: string, label: string) {
    if (this.args.isSendDisabled) {
      return;
    }

    this.announce(this.i18n.itemSent(label));
    this.closeImmediately(true);
    this.args.onItemSend?.(text);
  }

  readonly handleSelect = (item: SuggestionItem) => {
    const trigger = this.trigger;

    if (!trigger) {
      return;
    }

    this.announce(this.i18n.itemInserted(item.label));

    if (trigger.type === 'starter') {
      const promptLine = this.args.promptLine;

      promptLine?.insertContent(item.value ?? item.label);
      this.closeImmediately();

      if (!this.args.isSendDisabled) {
        this.args.onStarterSelected?.(promptLine?.getValue() ?? '');
      }
    } else {
      this.args.promptLine?.selectSuggestion(item);
      this.closeImmediately();
    }

    this.args.onItemSelected?.(item);
  };

  readonly handleItemMouseEnter = (index: number) => {
    if (this.getItemAtIndex(index)?.disabled) {
      return;
    }

    this.focusedIndex = index;
  };

  // ---------------------------------------------------------------------
  // Keyboard (handled directly against this component's own state — see
  // class doc for why there's no separate list-element forwarding step)
  // ---------------------------------------------------------------------

  private navigateTo(from: number, direction: 1 | -1): number {
    const total = this.totalItemCount;
    // Nothing is active yet (-1): going up wraps to the last item.
    let next = (from === -1 && direction === -1 ? total : from) + direction;

    while (next >= 0 && next < total) {
      if (!this.getItemAtIndex(next)?.disabled) {
        return next;
      }

      next += direction;
    }

    return from;
  }

  private announceFilter = task(
    { restartable: true },
    async (total: number) => {
      await timeout(250);
      this.announce(this.i18n.suggestionsAvailable(total));
    },
  );

  private scheduleMoveAnnouncement() {
    void this.announceMove.perform(this.focusedIndex, this.totalItemCount);
  }

  private announceMove = task(
    { restartable: true },
    async (index: number, total: number) => {
      await timeout(50);
      const item = this.getItemAtIndex(index);

      if (!item) {
        return;
      }

      const position = this.positionText('item-position', {
        index: index + 1,
        total,
      });

      this.announce(
        this.i18n.itemNavigation(
          item.label,
          item.description,
          this.groupTitleAt(index),
          position,
        ),
      );
    },
  );

  private moveTo(index: number) {
    this.focusedIndex = index;
    this.setUserHasNavigated(index !== -1);
    this.scheduleMoveAnnouncement();
    this.scrollActiveItemIntoView();
  }

  private scrollActiveItemIntoView() {
    requestAnimationFrame(() => {
      if (this.isDestroying) {
        return;
      }

      this.popupElement
        ?.querySelector('[role="option"][aria-selected="true"]')
        ?.scrollIntoView({ block: 'nearest' });
    });
  }

  /** Keeps the list, which goes on the next render, out of this Shift+Tab. */
  private leaveBackwards() {
    for (const element of this.popupElement?.querySelectorAll<HTMLElement>(
      ':scope > :not(.cds-aichat-autocomplete__live-region)',
    ) ?? []) {
      element.inert = true;
    }

    this.cancel();
  }

  private readonly handleEditorKeyDown = (event: KeyboardEvent) => {
    // An IME composition's keys are the IME's. Safari's keydown after
    // compositionend has only the key code.
    if (event.isComposing || event.keyCode === 229) {
      return;
    }

    if (!this.trigger || this.totalItemCount === 0) {
      // Nothing to pick, so Enter sends, which an open trigger holds back.
      if (event.key === 'Enter' && !event.shiftKey) {
        this.args.promptLine?.dismissSuggestion();
      }

      // Escape should still close a trigger with zero resolved items yet -
      // matches upstream's own early return, which blocks Escape here too.
      return;
    }

    if (event.key === 'Tab' && event.shiftKey) {
      if (!this.popupElement?.contains(event.target as Node)) {
        this.leaveBackwards();
      }

      return;
    }

    switch (event.key) {
      case 'ArrowDown':
      case 'Tab':
        event.preventDefault();
        event.stopPropagation();
        this.moveTo(this.navigateTo(this.focusedIndex, 1));
        break;
      case 'ArrowUp':
        event.preventDefault();
        event.stopPropagation();
        this.moveTo(this.navigateTo(this.focusedIndex, -1));
        break;
      case 'Home':
      case 'End': {
        event.preventDefault();
        event.stopPropagation();
        // Scanning from -1 lands on the first enabled item going down, and
        // wraps to the last enabled one going up.
        const target = this.navigateTo(-1, event.key === 'Home' ? 1 : -1);

        this.moveTo(target === -1 ? this.focusedIndex : target);
        break;
      }
      case 'Escape':
        event.preventDefault();
        event.stopPropagation();
        this.cancel();
        break;
      case 'Enter': {
        // Until the user has moved through the list, Enter sends the prompt.
        if (!this.userHasNavigated) {
          this.closeImmediately();
          this.args.promptLine?.dismissSuggestion();

          return;
        }

        event.preventDefault();
        event.stopPropagation();
        const item = this.getItemAtIndex(this.focusedIndex);

        if (item) {
          this.handleItemClick(item);
        }

        break;
      }
      default:
        break;
    }
  };

  private readonly handleEditorFocusOut = (event: FocusEvent) => {
    const related = event.relatedTarget as Node | null;

    if (related && this.popupElement?.contains(related)) {
      return;
    }

    const editor = event.target as Node;

    // A render can take focus away, and `cancel` writes state it has read.
    afterRender(this, () => {
      const root = this.popupElement?.getRootNode() as
        Document | ShadowRoot | undefined;
      const active = root?.activeElement;

      if (
        active === editor ||
        (active && this.popupElement?.contains(active))
      ) {
        return;
      }

      this.cancel();
    });
  };

  private readonly handleDocumentClick = (event: MouseEvent) => {
    if (!this.trigger) {
      return;
    }

    const path = event.composedPath();

    if (this.popupElement && path.includes(this.popupElement)) {
      return;
    }

    if (this.listenTarget && path.includes(this.listenTarget)) {
      return;
    }

    this.cancel();
  };

  private readonly preventMousedown = (event: MouseEvent) => {
    // Prevent the click from stealing focus away from the editor before the
    // resulting `click` event (which actually performs the selection) fires.
    event.preventDefault();
  };

  attachListeners = modifier<{ Element: HTMLDivElement }>((element) => {
    this.popupElement = element;
    const target =
      this.args.target ??
      element.closest<HTMLElement>('.cds-aichat-prompt-line-shell') ??
      element.parentElement;

    this.listenTarget = target ?? null;

    if (target) {
      target.addEventListener(
        'cds-aichat-trigger-change',
        this.handleTriggerChangeEvent,
      );
      target.addEventListener('keydown', this.handleEditorKeyDown, true);
      target.addEventListener('focusout', this.handleEditorFocusOut);
    }

    element.addEventListener('mousedown', this.preventMousedown);
    document.addEventListener('click', this.handleDocumentClick);

    return () => {
      element.removeEventListener('mousedown', this.preventMousedown);

      if (target) {
        target.removeEventListener(
          'cds-aichat-trigger-change',
          this.handleTriggerChangeEvent,
        );
        target.removeEventListener('keydown', this.handleEditorKeyDown, true);
        target.removeEventListener('focusout', this.handleEditorFocusOut);
      }

      document.removeEventListener('click', this.handleDocumentClick);
      void this.announceMove.cancelAll();
      this.popupElement = null;
      this.listenTarget = null;
    };
  });

  private lastConfigs: unknown[] = [];

  // Re-resolves the active trigger's items against fresh configs, matching
  // upstream's `AutocompleteController.setConfigs`. It reads `this.trigger`
  // only when a config changed, so a trigger change, which
  // handleTriggerChange() resolves itself, doesn't re-run it.
  watchConfigs = modifier<{
    Element: HTMLDivElement;
    Args: {
      Positional: [
        TriggerSuggestionConfig | undefined,
        TriggerSuggestionConfig | undefined,
        AutocompleteConfig | undefined,
        StartersConfig | undefined,
      ];
    };
  }>((_element, [mention, command, autocomplete, starters]) => {
    const configs = [mention, command, autocomplete, starters];
    const changed = configs.some((config, i) => config !== this.lastConfigs[i]);

    this.lastConfigs = configs;

    if (changed && this.trigger) {
      this.kickoffResolve(this.trigger);
    }
  });

  <template>
    <div
      class="cds-aichat-autocomplete-controller"
      {{this.attachListeners}}
      {{this.watchConfigs @mention @command @autocomplete @starters}}
      ...attributes
    >
      <div
        class="cds-aichat-autocomplete__live-region"
        aria-live="polite"
        aria-atomic="false"
      >{{this.regionA}}</div>
      <div
        class="cds-aichat-autocomplete__live-region"
        aria-live="polite"
        aria-atomic="false"
      >{{this.regionB}}</div>
      {{#if this.hasItems}}
        {{#let
          (component
            SuggestionList
            groups=this.listGroups
            hasGroups=this.hasGroups
            activeIndex=this.activeIndex
            activeOptionId=this.activeOptionId
            label=this.i18n.listboxLabel
            headerConfig=@headerConfig
            attached=@attached
            onItemClick=this.handleItemClick
            onItemMouseEnter=this.handleItemMouseEnter
          )
          as |List|
        }}
          {{#if (has-block "renderCustomList")}}
            {{yield
              (hash
                type=this.shownType
                items=this.listItems
                query=this.shownQuery
                activeItem=this.activeItem
                onSelect=this.handleSelect
                onSend=this.handleCustomSend
                onDismiss=this.cancel
              )
              List
              to="renderCustomList"
            }}
          {{else}}
            <List />
          {{/if}}
        {{/let}}
      {{/if}}
    </div>
  </template>
}
