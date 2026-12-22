/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import AILabel from '../ai-label.gts';
import { afterRender } from '../../utils/after-render.ts';
import { stopKey } from '../../utils/keyboard.ts';

import type Card from '../card.gts';

export interface CardHeaderSignature {
  Element: HTMLDivElement;
  Args: {
    /** @internal The card, bound by `Card`. */
    card?: Card;
  };
  Blocks: {
    /** The header's `Title`. */
    default: [];
    /**
     * Carbon React's `headerMedia`: an icon, avatar or tag in a row above
     * the title, beside the actions.
     */
    headerMedia: [];
    /** Carbon React's `actions`: the card's `Actions`, at the header's end. */
    actions: [];
    /**
     * Carbon React's `decorator` on `Card`, rendered here, where React's
     * header renders it, in the header's top corner. Put an `AILabel` in it:
     * the card takes its AI styles from the block.
     */
    decorator: [AILabel: typeof AILabel];
  };
}

/** The header of a `Card`: its media, title and actions. */
export default class CardHeader extends Component<CardHeaderSignature> {
  // As Carbon React's, the decorator's clicks and keys don't reach a
  // clickable card. The card styles itself for it once this has rendered.
  setUpDecorator = modifier((element: HTMLElement) => {
    const stop = (event: Event) => event.stopPropagation();

    element.addEventListener('click', stop);
    element.addEventListener('keydown', stopKey);
    const { card } = this.args;
    let counted = false;
    const cancel = afterRender(this, () => {
      if (!card) {
        return;
      }

      card.decorators += 1;
      counted = true;
    });

    return () => {
      element.removeEventListener('click', stop);
      element.removeEventListener('keydown', stopKey);
      cancel();

      if (card && counted) {
        afterRender(card, () => (card.decorators -= 1));
      }
    };
  });

  <template>
    <div class="cds--card__header" ...attributes>
      {{#if (has-block "headerMedia")}}
        <div class="cds--card__header-top-row">
          <div class="cds--card__header-media">{{yield to="headerMedia"}}</div>
          {{#if (has-block "actions")}}
            <div class="cds--card__actions-slot">{{yield to="actions"}}</div>
          {{/if}}
        </div>
        {{yield}}
      {{else}}
        {{yield}}
        {{#if (has-block "actions")}}
          <div class="cds--card__actions-slot">{{yield to="actions"}}</div>
        {{/if}}
      {{/if}}
      {{#if (has-block "decorator")}}
        <div
          class="cds--card__decorator"
          role="presentation"
          {{this.setUpDecorator}}
        >
          {{~yield AILabel to="decorator"~}}
        </div>
      {{/if}}
    </div>
  </template>
}
