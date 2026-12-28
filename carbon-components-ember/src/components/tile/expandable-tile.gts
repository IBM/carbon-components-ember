/**
 * Copyright IBM Corp. 2019, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import AILabel from '../ai-label.gts';
import ChevronDown from '../icons/chevron-down.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import { afterRender } from '../../utils/after-render.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { WithBoundArgs } from '@glint/template';

// While collapsed, clamps the tile's max-height to the above-the-fold
// content (or @tileMaxHeight) plus the tile's padding (or @tilePadding), as
// Carbon React does, so the below-the-fold content is clipped, not only hidden.
const clipExpandableTile = modifier<{
  Element: HTMLElement;
  Args: {
    Positional: [
      expanded: boolean,
      tileMaxHeight: number | undefined,
      tilePadding: number | undefined,
    ];
  };
}>((aboveFoldElement, [expanded, tileMaxHeight, tilePadding]) => {
  const tile = aboveFoldElement.closest<HTMLElement>('.cds--tile--expandable');

  if (!tile) {
    return;
  }

  const applyHeight = () => {
    if (expanded) {
      tile.style.maxHeight = '';

      return;
    }

    const computed = window.getComputedStyle(tile);
    const measuredPadding =
      (parseInt(computed.paddingTop, 10) || 0) +
      (parseInt(computed.paddingBottom, 10) || 0);
    const height =
      tileMaxHeight && tileMaxHeight > 0
        ? tileMaxHeight
        : aboveFoldElement.scrollHeight;
    const padding =
      tilePadding && tilePadding > 0 ? tilePadding : measuredPadding;

    tile.style.maxHeight = `${height + padding}px`;
  };

  applyHeight();

  // Measure again when the above-the-fold content's size changes.
  return observeResize(aboveFoldElement, applyHeight);
});

export interface ExpandableTileSignature {
  /**
   * `...attributes`, and a caller's `{{on}}`, go on the tile's root `<div>`,
   * where Carbon React spreads its rest props. `@onClick` and `@onKeyUp`
   * are the chevron button's.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * Whether the tile is expanded. The chevron button toggles it, and a
     * change to the argument sets it again.
     * @default false
     */
    expanded?: boolean;
    /**
     * **Experimental:** rounds the tile's corners. Only applies with a
     * `decorator`.
     */
    hasRoundedCorners?: boolean;
    /** The id of the tile. */
    id?: string;
    /**
     * Called with the event when the chevron button is clicked, before the
     * tile toggles. `event.preventDefault()` keeps it from toggling.
     */
    onClick?: (event: MouseEvent) => void;
    /** Called with the event when a key is released on the chevron button. */
    onKeyUp?: (event: KeyboardEvent) => void;
    /**
     * The tab index of the chevron button, the control that expands the tile.
     * Carbon React applies it to the tile's root button, which this tile
     * never renders: its content can hold interactive elements.
     * @default 0
     */
    tabIndex?: number;
    /**
     * The height in pixels the collapsed tile shows, in place of its
     * above-the-fold content's height.
     * @default 0
     */
    tileMaxHeight?: number;
    /**
     * The vertical padding in pixels added to the collapsed tile's height,
     * in place of its measured padding.
     * @default 0
     */
    tilePadding?: number;
    /**
     * Names the chevron button while the tile is collapsed.
     * @default 'Interact to expand Tile'
     */
    tileCollapsedIconText?: string;
    /**
     * Names the chevron button while the tile is expanded.
     * @default 'Interact to collapse Tile'
     */
    tileExpandedIconText?: string;
    /**
     * Text beside the chevron while the tile is collapsed. The chevron
     * button then takes its name from it, with `@tileCollapsedIconText` as
     * its `title`.
     */
    tileCollapsedLabel?: string;
    /** Text beside the chevron while the tile is expanded. */
    tileExpandedLabel?: string;
  };
  Blocks: {
    /**
     * The content above the fold, as Carbon React's first child, usually in
     * a `TileAboveTheFoldContent`.
     */
    above: [];
    /**
     * The content below the fold, as Carbon React's second child, usually in
     * a `TileBelowTheFoldContent`.
     */
    below: [];
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the
     * tile's corner. Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  };
}

export default class ExpandableTile extends Component<ExpandableTileSignature> {
  defaultText = textDefaults(this, 'expandable-tile', {
    'tile-collapsed-icon-text': 'Interact to expand Tile',
    'tile-expanded-icon-text': 'Interact to collapse Tile',
  });

  // What the chevron made it, and the `@expanded` it had then.
  @tracked toggled?: { expanded: boolean; against: boolean };
  #lastExpanded = this.expandedArg;

  // Unset is collapsed, as React's default `expanded = false`.
  get expandedArg() {
    return Boolean(this.args.expanded);
  }

  // As Carbon React's state: `@expanded`, or what the chevron made it since
  // `@expanded` last changed.
  get expanded() {
    const { expandedArg, toggled } = this;

    return toggled && toggled.against === expandedArg
      ? toggled.expanded
      : expandedArg;
  }

  get chevronText() {
    return this.expanded
      ? (this.args.tileExpandedIconText ??
          this.defaultText('tile-expanded-icon-text'))
      : (this.args.tileCollapsedIconText ??
          this.defaultText('tile-collapsed-icon-text'));
  }

  get chevronLabel() {
    return this.expanded
      ? this.args.tileExpandedLabel
      : this.args.tileCollapsedLabel;
  }

  @cached
  get guid() {
    return guidFor(this);
  }

  // As Carbon React's `composeEventHandlers`: the caller's handler first,
  // and the toggle is skipped if it prevented the default. As React's state
  // updater, the toggle starts from before the handler, so a handler that
  // sets `@expanded` isn't undone.
  handleClick = (event: MouseEvent) => {
    const toggled = { expanded: !this.expanded, against: this.expandedArg };

    this.args.onClick?.(event);

    if (!event.defaultPrevented) {
      this.toggled = toggled;
    }
  };

  handleKeyUp = (event: KeyboardEvent) => {
    this.args.onKeyUp?.(event);
  };

  // Forgets the chevron's state once `@expanded` changes, as React does, so
  // it can't come back when `@expanded` changes back.
  syncExpanded = modifier(
    (_tile: HTMLDivElement, [expanded]: [expanded: boolean]) => {
      if (expanded === this.#lastExpanded) {
        return;
      }

      this.#lastExpanded = expanded;
      afterRender(this, () => {
        if (this.toggled && this.toggled.against !== expanded) {
          this.toggled = undefined;
        }
      });
    },
  );

  <template>
    <div
      id={{@id}}
      class="cds--tile cds--tile--expandable cds--tile--expandable--interactive
        {{if this.expanded 'cds--tile--is-expanded'}}
        {{if (has-block 'decorator') 'cds--tile--decorator'}}
        {{if
          (and (has-block 'decorator') @hasRoundedCorners)
          'cds--tile--decorator-rounded'
        }}"
      ...attributes
      {{this.syncExpanded this.expandedArg}}
    >
      <div>
        {{~#if (has-block "decorator")~}}
          <div class="cds--tile--inner-decorator">
            {{~yield (component AILabel size="xs") to="decorator"~}}
          </div>
        {{~/if~}}
        <div
          class="cds--tile-content"
          {{clipExpandableTile this.expanded @tileMaxHeight @tilePadding}}
        >
          {{~yield to="above"~}}
        </div>
        <button
          type="button"
          aria-expanded={{if this.expanded "true" "false"}}
          aria-controls="tile-below-{{this.guid}}"
          aria-label={{unless this.chevronLabel this.chevronText}}
          title={{if this.chevronLabel this.chevronText}}
          class="cds--tile__chevron cds--tile__chevron--interactive"
          {{! eslint-disable-next-line ember/template-no-positive-tabindex }}
          tabindex={{@tabIndex}}
          {{on "click" this.handleClick}}
          {{on "keyup" this.handleKeyUp}}
        >
          {{~#if this.chevronLabel~}}
            <span>{{this.chevronLabel}}</span>
          {{~/if~}}
          <ChevronDown />
        </button>
        <div class="cds--tile-content" id="tile-below-{{this.guid}}">
          {{~yield to="below"~}}
        </div>
      </div>
    </div>
  </template>
}
