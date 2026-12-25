/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import ButtonSet from '../button-set.gts';
import setAttributes from '../../modifiers/set-attributes.ts';

import type { ActionSetAction } from '../-private/action-set.gts';
import type { ButtonSignature } from '../button.gts';
import type Tearsheet from '../tearsheet.gts';

/**
 * One of a Tearsheet footer's actions: a button, the size the footer's
 * `@buttonSize` gives them all, with the Button arguments a footer's button
 * takes.
 */
export type TearsheetFooterAction = Omit<
  ActionSetAction,
  'loading' | 'size' | 'isExpressive'
> &
  Pick<
    ButtonSignature['Args'],
    | 'dangerDescription'
    | 'href'
    | 'iconDescription'
    | 'isExpressive'
    | 'renderIcon'
  >;

// With the `class` in its attributes, which `setAttributes` leaves to us.
const classes = (action: TearsheetFooterAction) =>
  [action.className, action.attributes?.['class']].filter(Boolean).join(' ') ||
  undefined;

export interface TearsheetFooterSignature {
  Element: HTMLDivElement;
  Args: {
    /** The Tearsheet it's in: `Tearsheet` yields this part bound to itself. */
    tearsheet: Tearsheet;
    /**
     * The actions, each an object describing a button, laid out in a fluid
     * `ButtonSet` that orders them ghost, secondary, primary. The block takes
     * precedence.
     */
    actions?: TearsheetFooterAction[];
    /**
     * The size of every action's button. Defaults to `2xl` for a wide
     * tearsheet and `xl` for a narrow one.
     */
    buttonSize?: ButtonSignature['Args']['size'];
  };
  Blocks: {
    /** A custom footer, in place of the actions. */
    default: [];
  };
}

/** A Tearsheet's footer: its actions, as buttons. */
export default class TearsheetFooter extends Component<TearsheetFooterSignature> {
  get size() {
    return (
      this.args.buttonSize ??
      (this.args.tearsheet.variant === 'wide' ? '2xl' : 'xl')
    );
  }

  get hasActions() {
    return !!this.args.actions && this.args.actions.length > 0;
  }

  click = (action: TearsheetFooterAction, event: MouseEvent) => {
    action.onClick?.(event);
  };

  <template>
    <div class="cds--tearsheet__footer" ...attributes>
      {{~yield~}}
      {{~#if (and (not (has-block)) this.hasActions)~}}
        <ButtonSet
          @fluid={{true}}
          class="cds--tearsheet__footer-button-set"
          as |Button|
        >
          {{~#each @actions key="@index" as |action|~}}
            <Button
              @kind={{action.kind}}
              @size={{this.size}}
              @disabled={{action.disabled}}
              @isExpressive={{action.isExpressive}}
              @href={{action.href}}
              @renderIcon={{action.renderIcon}}
              @iconDescription={{action.iconDescription}}
              @dangerDescription={{action.dangerDescription}}
              class={{classes action}}
              {{on "click" (fn this.click action)}}
              {{setAttributes action.attributes}}
            >{{action.label}}</Button>
          {{~/each~}}
        </ButtonSet>
      {{~/if~}}
    </div>
  </template>
}
