/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { concat } from '@ember/helper';
import { stopKey } from '../../../utils/keyboard.ts';

import type { TOC } from '@ember/component/template-only';
import type { FieldValidationArgs, FieldValidationBlocks } from '../field.gts';

/** The list boxes' heights, as Carbon React's `listBoxSizes`. */
export const listBoxSizes = ['xs', 'sm', 'md', 'lg'] as const;

export type ListBoxSize = (typeof listBoxSizes)[number];

/** `inline` lays the field out next to its label, as Carbon React's `ListBoxType`. */
export type ListBoxType = 'default' | 'inline';

/** Where a list box's menu opens, which every list box takes. */
export interface ListBoxMenuArgs {
  /**
   * **Experimental:** position the menu with Floating UI, so it opens
   * above the field when there's no room below, and hides when the field
   * scrolls out of view. Without it, the `enable-v12-autoalign` flag
   * decides.
   */
  autoAlign?: boolean;
  /**
   * The side of the field the menu opens on.
   * @default 'bottom'
   */
  direction?: 'top' | 'bottom';
}

export interface ListBoxSignature {
  Element: HTMLDivElement;
  Args: Pick<FieldValidationArgs, 'invalid' | 'warn'> & {
    size?: ListBoxSize;
    disabled?: boolean;
    isOpen?: boolean;
    type?: ListBoxType;
  };
  Blocks: {
    default: [];
  };
}

// As Carbon React's ListBox, every Escape inside the box stops here, so
// closing the menu doesn't also close an enclosing Popover or Modal (nor
// does Escape on a closed field). React's ListBox also stops clicks; that
// would keep an open Popover elsewhere from closing on them, so it doesn't.
const stopEscape = (event: KeyboardEvent) => {
  if (event.key === 'Escape') {
    stopKey(event);
  }
};

/**
 * The box of a list box field (Dropdown, ComboBox and MultiSelect), as Carbon
 * React's internal `ListBox`, with a `ListBoxMessage` after it.
 */
const ListBox: TOC<ListBoxSignature> = <template>
  {{! eslint-disable-next-line ember/template-no-invalid-interactive -- the handler only stops Escape, as Carbon React's ListBox does ~}}
  <div
    class="cds--list-box
      {{if @size (concat 'cds--list-box--' @size ' cds--layout--size-' @size)}}
      {{if (eq @type 'inline') 'cds--list-box--inline'}}
      {{if @disabled 'cds--list-box--disabled'}}
      {{if @isOpen 'cds--list-box--expanded'}}
      {{if @invalid 'cds--list-box--invalid'}}
      {{if (and @warn (not @invalid)) 'cds--list-box--warning'}}"
    data-invalid={{if @invalid "true"}}
    ...attributes
    {{on "keydown" stopEscape}}
  >
    {{~yield~}}
  </div>
  {{~! No space before its ListBoxMessage. ~}}
</template>;

export interface ListBoxMessageSignature {
  Args: Pick<FieldValidationArgs, 'invalid' | 'warn'> & {
    invalidTextId?: string;
    warnTextId?: string;
    /** Renders the fluid divider, as Carbon React's ListBox in a fluid form. */
    isFluid?: boolean;
  };
  Blocks: FieldValidationBlocks;
}

/**
 * A list box field's invalid or warning text, which Carbon React's `ListBox`
 * renders after the box.
 */
export const ListBoxMessage: TOC<ListBoxMessageSignature> = <template>
  {{~#if @isFluid~}}<hr class="cds--list-box__divider" />{{~/if~}}
  {{~#if @invalid~}}
    <div id={{@invalidTextId}} class="cds--form-requirement">{{yield
        to="invalidText"
      }}</div>
  {{~else if @warn~}}
    <div id={{@warnTextId}} class="cds--form-requirement">{{yield
        to="warnText"
      }}</div>
  {{~/if~}}
</template>;

export default ListBox;
