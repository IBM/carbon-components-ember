/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Close from '../../icons/close.ts';
import { translator } from '../../../utils/translator.ts';

/** The messages of a list box's clear button, as Carbon React's `ListBoxSelectionTranslationKey`. */
export type ListBoxSelectionTranslationId = 'clear.all' | 'clear.selection';

export interface ListBoxSelectionSignature {
  Element: HTMLButtonElement;
  Args: {
    clearSelection: (event: MouseEvent) => void;
    /**
     * How many items are selected, shown in a tag with the button (as
     * MultiSelect does), rather than the button alone.
     */
    selectionCount?: number;
    disabled?: boolean;
    readOnly?: boolean;
    /**
     * Returns the text for each message, or `undefined` for the app's
     * translation (`carbon.i18n`), else Carbon's English.
     */
    translateWithId?: (id: ListBoxSelectionTranslationId) => string | undefined;
  };
}

// As in Carbon React, the click clears the field and goes no further.
const clear = (clearSelection: (event: MouseEvent) => void, event: Event) => {
  event.stopPropagation();
  clearSelection(event as MouseEvent);
};

const defaultTranslations: Record<ListBoxSelectionTranslationId, string> = {
  'clear.all': 'Clear selected items',
  'clear.selection': 'Clear selected item',
};

/** The button that clears a list box field, as Carbon React's `ListBoxSelection`. */
export default class ListBoxSelection extends Component<ListBoxSelectionSignature> {
  t = translator(
    this,
    'list-box-selection',
    () => this.args.translateWithId,
    defaultTranslations,
  );

  get description() {
    return this.t(
      (this.args.selectionCount ?? 0) > 1 ? 'clear.all' : 'clear.selection',
    );
  }

  <template>
    {{~#if @selectionCount~}}
      <div
        class="cds--tag cds--tag--filter cds--tag--high-contrast
          {{if @disabled 'cds--tag--disabled'}}"
      >
        <span
          class="cds--tag__label"
          title={{@selectionCount}}
        >{{@selectionCount}}</span>
        <button
          ...attributes
          type="button"
          class="cds--tag__close-icon"
          tabindex="-1"
          aria-label={{this.description}}
          title={{this.description}}
          disabled={{or @disabled @readOnly}}
          aria-disabled={{if @readOnly "true"}}
          {{on "click" (fn clear @clearSelection)}}
        >
          <Close @size="16" />
        </button>
      </div>
    {{~else~}}
      <button
        ...attributes
        type="button"
        class="cds--list-box__selection"
        tabindex="-1"
        aria-label={{this.description}}
        title={{this.description}}
        disabled={{or @disabled @readOnly}}
        aria-disabled={{if @readOnly "true"}}
        {{on "click" (fn clear @clearSelection)}}
      >
        <Close @size="16" />
      </button>
    {{~/if~}}
  </template>
}
