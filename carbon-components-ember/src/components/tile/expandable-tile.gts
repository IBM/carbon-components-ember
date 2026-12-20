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
import ChevronDown from '../icons/chevron-down.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import { textDefaults } from '../../utils/translator.ts';

// Matches @carbon/react's ExpandableTile: while collapsed, the tile's own
// max-height is clamped to the above-the-fold content's real height (plus
// the tile's own vertical padding) so the always-rendered below-the-fold
// content is actually clipped, not just visually hidden - `overflow:
// hidden`/opacity CSS alone (@carbon/styles' own _tile.scss) has nothing to
// clip against, since the below-the-fold block is still in normal flow and
// contributes to the tile's content-derived height. `expanded` is a
// declared positional arg (not read off `this` inside the body) so this
// re-measures synchronously - no flash of unclipped content - on every
// @expanded toggle, matching upstream's own layout-effect timing.
const clipExpandableTile = modifier<{
  Element: HTMLElement;
  Args: { Positional: [expanded: boolean] };
}>((aboveFoldElement, [expanded]) => {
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
    const paddingTop = parseInt(computed.paddingTop, 10) || 0;
    const paddingBottom = parseInt(computed.paddingBottom, 10) || 0;

    tile.style.maxHeight = `${aboveFoldElement.scrollHeight + paddingTop + paddingBottom}px`;
  };

  applyHeight();

  // Re-measure if the above-the-fold content's own size changes later (e.g.
  // async content, a window resize reflowing text).
  return observeResize(aboveFoldElement, applyHeight);
});

export interface ExpandableTileSignature {
  Element: HTMLDivElement;
  Args: {
    /** Names the chevron button while the tile is collapsed. */
    tileCollapsedIconText?: string;
    /** Names the chevron button while the tile is expanded. */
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
    /** The content above the fold. */
    above: [];
    /** The content below the fold. */
    below: [];
  };
}

export default class ExpandableTile extends Component<ExpandableTileSignature> {
  @tracked expanded: boolean = false;

  defaultText = textDefaults(this, 'expandable-tile', {
    'tile-collapsed-icon-text': 'Interact to expand Tile',
    'tile-expanded-icon-text': 'Interact to collapse Tile',
  });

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

  toggleExpanded = () => {
    this.expanded = !this.expanded;
  };

  <template>
    <div
      class="cds--tile cds--tile--expandable cds--tile--expandable--interactive
        {{if this.expanded 'cds--tile--is-expanded'}}"
      ...attributes
    >
      <div>
        <div class="cds--tile-content" {{clipExpandableTile this.expanded}}>
          {{~yield to="above"~}}
        </div>
        <button
          type="button"
          aria-expanded={{if this.expanded "true" "false"}}
          aria-controls="tile-below-{{this.guid}}"
          aria-label={{unless this.chevronLabel this.chevronText}}
          title={{if this.chevronLabel this.chevronText}}
          class="cds--tile__chevron cds--tile__chevron--interactive"
          {{on "click" this.toggleExpanded}}
        >
          {{~#if this.chevronLabel~}}
            <span>{{this.chevronLabel}}</span>
          {{~/if~}}
          <ChevronDown @size="16" />
        </button>
        <div class="cds--tile-content" id="tile-below-{{this.guid}}">
          <span class="cds--tile-content__below-the-fold">
            {{~yield to="below"~}}
          </span>
        </div>
      </div>
    </div>
  </template>
}
