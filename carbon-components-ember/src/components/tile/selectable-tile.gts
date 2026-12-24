/**
 * Copyright IBM Corp. 2019, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import checkLabel from '../../modifiers/check-label.ts';
import Component from '@glimmer/component';
import { followTextDirection } from '../-private/text-direction.ts';
import Checkbox from '../icons/checkbox.ts';
import CheckboxCheckedFilled from '../icons/checkbox-checked-filled.ts';
import AILabel from '../ai-label.gts';
import { ArgState } from '../../utils/arg-state.ts';
import { isActivationKey } from '../../utils/keyboard.ts';

import type { WithBoundArgs } from '@glint/template';

export interface SelectableTileSignature {
  Element: HTMLDivElement;
  Args: {
    /** Disables the tile: it can't be focused, selected or clicked. */
    disabled?: boolean;
    /**
     * **Experimental:** rounds the tile's corners. Only applies with a
     * `decorator`.
     */
    hasRoundedCorners?: boolean;
    /**
     * The id of the tile, also the `for` of its content `<label>`, and
     * the third argument of `@onChange`.
     */
    id?: string;
    /**
     * Called when the tile is selected or deselected, by a click or by
     * Enter or Space. With `@selected` it's the source of truth: the tile
     * follows it, so `@onChange` must update it.
     */
    onChange?: (
      event: MouseEvent | KeyboardEvent,
      selected?: boolean,
      id?: string,
    ) => void;
    /** Whether the tile is selected. */
    selected?: boolean;
    /** The tab index of the tile. */
    tabIndex?: number;
    /** The `title` of the tile. */
    title?: string;
  };
  Blocks: {
    /** The tile's content, which must not be interactive. */
    default: [];
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the
     * tile's corner, outside its checkbox. Yields an `AILabel` already set
     * up for it.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  };
}

export default class SelectableTile extends Component<SelectableTileSignature> {
  #selected = new ArgState(() => this.args.selected);

  get controlled() {
    return Boolean(this.args.onChange) && this.args.selected !== undefined;
  }

  get isSelected() {
    const { value } = this.#selected;

    return Boolean(this.controlled ? this.args.selected : value);
  }

  get tabIndex() {
    return this.args.disabled ? undefined : (this.args.tabIndex ?? 0);
  }

  toggle = (event: MouseEvent | KeyboardEvent) => {
    const selected = !this.isSelected;

    if (!this.controlled) {
      this.#selected.value = selected;
    }

    this.args.onChange?.(event, selected, this.args.id);
  };

  // As Carbon React's, which attaches no handler to a disabled tile: stop
  // the caller's `{{on}}` handlers too, by listening before them.
  stopDisabled = (event: Event) => {
    if (this.args.disabled) {
      event.stopImmediatePropagation();
    }
  };

  onClick = (event: MouseEvent) => {
    if (!this.args.disabled) {
      event.preventDefault();
      this.toggle(event);
    }
  };

  onKeyDown = (event: KeyboardEvent) => {
    if (!this.args.disabled && isActivationKey(event)) {
      event.preventDefault();
      this.toggle(event);
    }
  };

  <template>
    {{#let (element (if (has-block "decorator") "div" "")) as |Wrapper|~}}
      <Wrapper
        class="cds--selectable-tile__wrapper cds--selectable-tile__wrapper--decorator"
      >
        {{~! A role=checkbox div, as Carbon React's, not a native input. Its label
          holds non-interactive content only, so the two a11y rules about
          descendants of role=checkbox don't apply. ~}}
        <div
          id={{@id}}
          class="cds--tile cds--tile--selectable
            {{if this.isSelected 'cds--tile--is-selected'}}
            {{if @disabled 'cds--tile--disabled'}}
            {{if (has-block 'decorator') 'cds--tile--decorator'}}
            {{if
              (and (has-block 'decorator') @hasRoundedCorners)
              'cds--tile--decorator-rounded'
            }}"
          role="checkbox"
          aria-checked={{if this.isSelected "true" "false"}}
          aria-disabled={{if @disabled "true"}}
          title={{@title}}
          {{! eslint-disable-next-line ember/template-no-positive-tabindex }}
          tabindex={{this.tabIndex}}
          {{on "click" this.stopDisabled capture=true}}
          {{on "keydown" this.stopDisabled capture=true}}
          {{on "click" this.onClick}}
          {{on "keydown" this.onKeyDown}}
          ...attributes
        >
          <span class="cds--tile__checkmark cds--tile__checkmark--persistent">
            {{#if this.isSelected}}
              <CheckboxCheckedFilled />
            {{else}}
              <Checkbox />
            {{/if}}
          </span>
          {{! eslint-disable-next-line ember/template-require-presentational-children, ember/template-no-nested-interactive }}
          <label
            for={{@id}}
            class="cds--tile-content"
            dir="auto"
            {{followTextDirection}}
            {{checkLabel "SelectableTile"}}
          >
            {{~yield~}}
          </label>
        </div>
        {{~#if (has-block "decorator")~}}
          <div class="cds--tile--inner-decorator">
            {{~yield (component AILabel size="xs") to="decorator"~}}
          </div>
        {{~/if~}}
      </Wrapper>
    {{~/let}}
  </template>
}
