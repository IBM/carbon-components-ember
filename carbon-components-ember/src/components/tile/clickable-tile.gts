/**
 * Copyright IBM Corp. 2019, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Link from '../link.gts';
import AILabel from '../ai-label.gts';
import AILabelIcon from '../icons/ai-label.ts';
import ArrowRight from '../icons/arrow-right.ts';
import ErrorIcon from '../icons/error.ts';
import { ScopedFeatureFlags } from '../../utils/feature-flags.ts';
import { isActivationKey } from '../../utils/keyboard.ts';

import type { IconComponent } from '../icon.gts';
import type { LinkSignature } from '../link.gts';
import type { RouteArgs } from '../-private/router-link.gts';
import type { WithBoundArgs } from '@glint/template';

export interface ClickableTileSignature {
  Element: LinkSignature['Element'];
  Args: RouteArgs & {
    /**
     * Whether the tile has been clicked.
     * @default false
     */
    clicked?: boolean;
    /**
     * Disables the tile: it's no link, can't be focused, and stops clicks
     * before any `{{on "click"}}` handler.
     */
    disabled?: boolean;
    /**
     * The URL the tile links to. `@route` links it to one of the app's
     * routes. Without either, the tile is focusable, and Enter and Space
     * click it.
     */
    href?: string;
    /**
     * **Experimental:** `true` marks the tile as AI-generated with an AI
     * icon after its content. For an AI label, use the `decorator` block.
     */
    decorator?: boolean;
    /**
     * **Experimental:** rounds the tile's corners. Only applies with a
     * `decorator`.
     */
    hasRoundedCorners?: boolean;
    /** A component used to render an icon. */
    renderIcon?: IconComponent;
  };
  Blocks: {
    /** The tile's content. */
    default: [];
    /**
     * **Experimental:** an AI label, or any other decorator, shown beside the
     * tile, outside its link. Yields an `AILabel` already set up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  };
}

export default class ClickableTile extends Component<ClickableTileSignature> {
  featureFlags = new ScopedFeatureFlags(this);

  get defaultIcons() {
    return this.featureFlags.enabled('enable-v12-tile-default-icons');
  }

  // With `enable-v12-tile-default-icons`, as Carbon React's: an arrow when
  // `@renderIcon` gives none, and an error icon while disabled.
  get icon(): IconComponent | undefined {
    if (!this.defaultIcons) {
      return this.args.renderIcon;
    }

    return this.args.disabled
      ? ErrorIcon
      : (this.args.renderIcon ?? ArrowRight);
  }

  get iconClass() {
    return this.defaultIcons && this.args.disabled
      ? 'cds--tile--disabled-icon'
      : 'cds--tile--icon';
  }

  get isLink() {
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
    if (this.isLink || this.args.disabled || !isActivationKey(event)) {
      return;
    }

    event.preventDefault();
    (event.currentTarget as HTMLElement).click();
  };

  <template>
    {{~this.featureFlags.marker~}}
    {{#let (element (if (has-block "decorator") "div" "")) as |Wrapper|~}}
      <Wrapper class="cds--clickable-tile__wrapper">
        {{~! The link, then its decorator, as Carbon React's. ~}}
        <Link
          @href={{@href}}
          @route={{@route}}
          @externalRoute={{@externalRoute}}
          @models={{@models}}
          @query={{@query}}
          @disabled={{@disabled}}
          class="cds--tile cds--tile--clickable
            {{if @clicked 'cds--tile--is-clicked'}}
            {{if
              (or @decorator (has-block 'decorator'))
              'cds--tile--decorator'
            }}
            {{if
              (and (or @decorator (has-block 'decorator')) @hasRoundedCorners)
              'cds--tile--decorator-rounded'
            }}"
          tabindex={{unless (or this.isLink @disabled) "0"}}
          {{on "click" this.stopDisabledClick capture=true}}
          {{on "keydown" this.clickOnKey}}
          ...attributes
        >
          {{~#if (or @decorator (has-block "decorator"))~}}
            <div class="cds--tile-content">
              {{~yield~}}
            </div>
          {{~else~}}
            {{~yield~}}
          {{~/if~}}
          {{~#if @decorator~}}
            <AILabelIcon @size="24" @svgClass="cds--tile--ai-label-icon" />
          {{~/if~}}
          {{~#if this.icon~}}
            <this.icon @svgClass={{this.iconClass}} />
          {{~/if~}}
        </Link>
        {{~#if (has-block "decorator")~}}
          <div class="cds--tile--inner-decorator">
            {{~yield (component AILabel size="xs") to="decorator"~}}
          </div>
        {{~/if~}}
      </Wrapper>
    {{~/let}}
  </template>
}
