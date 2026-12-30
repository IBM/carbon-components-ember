/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { concat } from '@ember/helper';
import EmptyStateContent from './-empty-state-content.gts';
import './empty-state.scss';

import type { TOC } from '@ember/component/template-only';
import type { ButtonSignature } from '../button.gts';
import type { LinkSignature } from '../link.gts';
import type { RouteArgs } from '../-private/router-link.gts';
import type { ElementAttributes } from '../../modifiers/set-attributes.ts';

/** The button an empty state offers, as Carbon for IBM Products' `action`. */
export interface EmptyStateAction
  extends
    RouteArgs,
    Pick<
      ButtonSignature['Args'],
      'disabled' | 'href' | 'iconDescription' | 'isExpressive' | 'renderIcon'
    > {
  text: string;
  /**
   * The button's style.
   * @default 'tertiary'
   */
  kind?: 'primary' | 'secondary' | 'tertiary';
  onClick?: (event: MouseEvent) => void;
  /**
   * Attributes for the button, such as an `id`, `type`, or `aria-` and
   * `data-` attributes. A `class` adds to its classes.
   */
  attributes?: ElementAttributes;
}

/** The link an empty state offers, as Carbon for IBM Products' `link`. */
export interface EmptyStateLink
  extends
    RouteArgs,
    Pick<
      LinkSignature['Args'],
      | 'disabled'
      | 'href'
      | 'inline'
      | 'onClick'
      | 'renderIcon'
      | 'size'
      | 'target'
      | 'visited'
    > {
  text: string;
  /**
   * Attributes for the link, such as an `id`, `hreflang`, or `aria-` and
   * `data-` attributes. A `class` adds to its classes.
   */
  attributes?: ElementAttributes;
}

export interface EmptyStateSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * A button, shown when it has `text` and `onClick`, `href`, `route` or
     * `externalRoute`.
     */
    action?: EmptyStateAction;
    /** The `src` of an image to show. */
    illustration?: string;
    /** The image's alt text. */
    illustrationDescription?: string;
    /**
     * Where the image sits next to the text.
     * @default 'top'
     */
    illustrationPosition?: 'top' | 'right' | 'bottom' | 'left';
    /** A link, shown when it has `text` and `href`, `route` or `externalRoute`. */
    link?: EmptyStateLink;
    /**
     * The heading's element. Use `h1` on a page of its own.
     * @default 'h2'
     */
    headingAs?: 'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6';
    /**
     * The size of the illustration and the text.
     * @default 'lg'
     */
    size?: 'lg' | 'sm';
    /** The text under the title. Use the `<:subtitle>` block for a link or a tooltip. */
    subtitle?: string;
    /** The heading. */
    title: string;
  };
  Blocks: {
    /** Rich content in place of `@subtitle`, such as a link or a tooltip. */
    subtitle: [];
  };
}

/**
 * Tells people why a page or panel has nothing to show and what they can do
 * about it, as Carbon for IBM Products' `EmptyState`. For a ready-made
 * illustration, use one of its variants, such as `NoDataEmptyState`.
 */
const EmptyState: TOC<EmptyStateSignature> = <template>
  <div
    class="c4p--empty-state c4p--empty-state-type--default
      {{if
        @illustration
        (concat 'c4p--empty-state-position--' (or @illustrationPosition 'top'))
      }}"
    ...attributes
  >
    {{#if @illustration}}
      <img
        src={{@illustration}}
        alt={{@illustrationDescription}}
        class="c4p--empty-state__illustration c4p--empty-state__illustration--{{or
            @size
            'lg'
          }}"
        aria-hidden="true"
      />
    {{/if}}
    <EmptyStateContent
      @action={{@action}}
      @link={{@link}}
      @size={{@size}}
      @headingAs={{@headingAs}}
      @subtitle={{@subtitle}}
      @title={{@title}}
      @hasSubtitleBlock={{has-block "subtitle"}}
    >
      <:subtitle>{{yield to="subtitle"}}</:subtitle>
    </EmptyStateContent>
  </div>
</template>;

export default EmptyState;
