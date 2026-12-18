import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import Checkbox from './icons/checkbox.ts';
import CheckboxCheckedFilled from './icons/checkbox-checked-filled.ts';
import ChevronDown from './icons/chevron-down.ts';
import Link from './link.gts';
import { observeResize } from '../utils/resize-observer.ts';
import { isActivationKey } from '../utils/keyboard.ts';
import { textDefaults } from '../utils/translator.ts';

import type { LinkSignature } from './link.gts';
import type { RouteArgs } from './-private/router-link.gts';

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

export interface TileSignature {
  Element: HTMLDivElement | LinkSignature['Element'];
  Args: RouteArgs & {
    selectable?: boolean;
    /**
     * A clickable tile: Carbon React's `ClickableTile`, a `Link` styled as
     * a tile. Without `@href` or `@route`, it's focusable, and Enter and
     * Space click it, for an `{{on "click"}}` handler.
     */
    clickable?: boolean;
    /**
     * The URL a `@clickable` tile links to. `@route` links it to one of the
     * app's routes.
     */
    href?: string;
    /**
     * Disables a `@clickable` tile: it's no link, can't be focused, and
     * stops clicks before any `{{on "click"}}` handler.
     */
    disabled?: boolean;
    expandable?: boolean;
    /** Names an `@expandable` tile's chevron button while it's collapsed. */
    tileCollapsedIconText?: string;
    /** Names an `@expandable` tile's chevron button while it's expanded. */
    tileExpandedIconText?: string;
    /**
     * Text beside an `@expandable` tile's chevron while it's collapsed. The
     * chevron button then takes its name from it, with
     * `@tileCollapsedIconText` as its `title`.
     */
    tileCollapsedLabel?: string;
    /** Text beside an `@expandable` tile's chevron while it's expanded. */
    tileExpandedLabel?: string;
    onSelect?: () => null;
    /**
     * Only applies to `@selectable` tiles - matches @carbon/react's
     * `SelectableTile#tabIndex`, defaulting to `'0'`. `@expandable` tiles
     * ignore this arg entirely: upstream's own `ExpandableTile` destructures
     * its `tabIndex` prop out before spreading `...rest` onto its interactive
     * (root `<div>`) branch's DOM node, so the prop has no effect there
     * either - it's only ever applied on the non-interactive (root `<button>`)
     * branch this port doesn't render. Passing `@tabindex` to an `@expandable`
     * tile is a silent no-op, matching upstream's own behavior rather than a
     * port gap.
     */
    tabindex?: string;
    /**
     * The id of the `@selectable` tile's root element, also used as the
     * `for` target of its content `<label>`. Matches @carbon/react's
     * `SelectableTile#id` - undefined by default, in which case neither
     * attribute is rendered (upstream leaves both unset too).
     */
    id?: string;
  };
  Blocks: {
    /**
     * The tile's content, as Carbon React's children. An `@expandable` tile
     * takes `<:above>` and `<:below>` instead.
     */
    default: [];
    /** An `@expandable` tile's content above the fold, as `TileAboveTheFoldContent`. */
    above: [];
    /** An `@expandable` tile's content below the fold, as `TileBelowTheFoldContent`. */
    below: [];
  };
}

export default class Tile extends Component<TileSignature> {
  @tracked selected = false;
  @tracked expanded: boolean = false;

  defaultText = textDefaults(this, 'tile', {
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

  get default() {
    return (
      !this.args.selectable && !this.args.expandable && !this.args.clickable
    );
  }

  // Matches @carbon/react's SelectableTile: tabIndex defaults to 0 (a
  // native `<input>` was always in the tab order by default before this
  // branch dropped it in favor of upstream's ARIA-role approach - defaulting
  // here keeps that default behavior rather than silently regressing it).
  get tabindex() {
    return this.args.tabindex ?? '0';
  }

  get clickableIsLink() {
    return Boolean(
      this.args.href || this.args.route || this.args.externalRoute,
    );
  }

  // As Carbon React's, which only calls onClick while enabled: a click on
  // a disabled tile goes no further. Listening in the capture phase runs
  // this before the caller's handlers on the same element.
  stopDisabledClick = (event: MouseEvent) => {
    if (!this.args.disabled) {
      return;
    }

    event.preventDefault();
    event.stopImmediatePropagation();
  };

  // As Carbon React's: a clickable tile without a link clicks on Enter and
  // Space.
  clickOnKey = (event: KeyboardEvent) => {
    if (this.clickableIsLink || this.args.disabled) {
      return;
    }

    if (event.key !== 'Enter' && event.key !== ' ') {
      return;
    }

    event.preventDefault();
    (event.currentTarget as HTMLElement).click();
  };

  onSelectableClick = (event: Event) => {
    event.preventDefault();
    this.selected = !this.selected;
    this.args.onSelect?.();
  };

  onSelectableKeyDown = (event: KeyboardEvent) => {
    if (isActivationKey(event)) {
      event.preventDefault();
      this.selected = !this.selected;
      this.args.onSelect?.();
    }
  };

  toggleExpanded = () => {
    this.expanded = !this.expanded;
  };

  <template>
    {{#if @selectable}}
      {{! Matches @carbon/react's SelectableTile: a role=checkbox div
        with keyboard handling and a persistent Checkbox/CheckboxCheckedFilled
        icon pair, not a native input type=checkbox - see the tile.gts
        module comment in dom-parity/lib/components.mjs for the DOM-shape
        history here. The nested icon/label are decorative/labeling
        content for this custom widget, not independently interactive, so
        the two a11y lint rules flagging "semantic descendants of
        role=checkbox" are suppressed - this is upstream's own real ARIA
        pattern, not an accessibility regression. ~}}
      <div
        id={{@id}}
        class="cds--tile cds--tile--selectable
          {{if this.selected 'cds--tile--is-selected'}}"
        role="checkbox"
        aria-checked={{if this.selected "true" "false"}}
        {{! Forwards @tabindex, as Carbon React's tabIndex prop does. }}
        {{! eslint-disable-next-line ember/template-no-positive-tabindex }}
        tabindex={{this.tabindex}}
        {{on "click" this.onSelectableClick}}
        {{on "keydown" this.onSelectableKeyDown}}
        ...attributes
      >
        <span class="cds--tile__checkmark cds--tile__checkmark--persistent">
          {{#if this.selected}}
            <CheckboxCheckedFilled @size="16" />
          {{else}}
            <Checkbox @size="16" />
          {{/if}}
        </span>
        {{! eslint-disable-next-line ember/template-require-presentational-children, ember/template-no-nested-interactive }}
        <label for={{@id}} class="cds--tile-content" dir="auto">
          {{~yield~}}
        </label>
      </div>
    {{~/if}}
    {{#if @expandable}}
      {{! Matches @carbon/react's ExpandableTile's interactive branch (a
        root div with a separate, always-focusable chevron button
        carrying aria-expanded/aria-controls on itself) rather than its
        non-interactive branch (a root button wrapping arbitrary yielded
        content, which would produce invalid nested-interactive markup for
        any caller putting a real button/link in the above/below blocks) -
        see the tile.gts module comment in dom-parity/lib/components.mjs.
        The below-the-fold content is now always rendered - clipped via a
        real measured max-height (see clipExpandableTile above), matching
        upstream, not just CSS alone - rather than only once @expanded is
        true. ~}}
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
    {{~/if}}
    {{#if this.default~}}
      <div class="cds--tile" ...attributes>
        {{~yield~}}
      </div>
    {{~/if}}
    {{#if @clickable~}}
      <Link
        @href={{@href}}
        @route={{@route}}
        @externalRoute={{@externalRoute}}
        @models={{@models}}
        @query={{@query}}
        @disabled={{@disabled}}
        class="cds--tile cds--tile--clickable"
        tabindex={{unless (or this.clickableIsLink @disabled) "0"}}
        {{on "click" this.stopDisabledClick capture=true}}
        {{on "keydown" this.clickOnKey}}
        ...attributes
      >
        {{~yield~}}
      </Link>
    {{~/if}}
  </template>
}
