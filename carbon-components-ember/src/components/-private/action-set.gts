/**
 * Copyright IBM Corp. 2021, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Button from '../button.gts';
import InlineLoading from '../inline-loading.gts';
import setAttributes from '../../modifiers/set-attributes.ts';

import type { ButtonSignature } from '../button.gts';
import type { ElementAttributes } from '../../modifiers/set-attributes.ts';

export interface ActionSetAction {
  /** The button's text. */
  label: string;
  /**
   * The button's style.
   * @default 'primary'
   */
  kind?: ButtonSignature['Args']['kind'];
  /** Disables the button. */
  disabled?: boolean;
  /** Shows a loading indicator in the button, and disables it. */
  loading?: boolean;
  /**
   * Uses Carbon's expressive button style.
   * @default true
   */
  isExpressive?: boolean;
  /** The button's size, unless the set has a `@buttonSize`. */
  size?: ButtonSignature['Args']['size'];
  /** Classes added to the button. */
  className?: string;
  onClick?: (event: MouseEvent) => void;
  /**
   * Attributes for the button, such as an `id`, `type`, or `aria-` and
   * `data-` attributes. A `class` adds to its classes.
   */
  attributes?: ElementAttributes;
}

export type ActionSetSize = 'sm' | 'md' | 'lg' | 'xl' | '2xl';

export interface ActionSetSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The action buttons to show, each an object describing a Carbon button.
     */
    actions: ActionSetAction[];
    /**
     * The size of every button, overriding the `size` of each action.
     */
    buttonSize?: ActionSetSize;
    /**
     * Never stack the buttons, even where the size would: `sm`, or `md` with
     * three or more actions.
     */
    disableStacking?: boolean;
    /**
     * The size of the set. Different button arrangements fit different sizes.
     * @default 'md'
     */
    size?: ActionSetSize;
  };
}

// Ghost buttons first, then danger ghost, tertiary, most others, danger and
// primary last (the opposite when stacked).
const KIND_ORDER: Record<string, number> = {
  ghost: 1,
  'danger--ghost': 2,
  tertiary: 3,
  danger: 5,
  primary: 6,
};

function order(action: ActionSetAction) {
  return KIND_ORDER[action.kind ?? 'primary'] ?? 4;
}

/**
 * Carbon React's `ActionSet`, which `SidePanel` uses for its actions: a
 * `ButtonSet` of buttons laid out by the set's size and their kinds.
 */
export default class ActionSet extends Component<ActionSetSignature> {
  get size(): ActionSetSize {
    return this.args.size ?? 'md';
  }

  get stacking() {
    if (this.args.disableStacking) {
      return false;
    }

    return (
      this.size === 'sm' || (this.size === 'md' && this.args.actions.length > 2)
    );
  }

  // Keyed by their place in `@actions`, so a button stays its action's as
  // they're sorted again.
  get ordered() {
    const direction = this.stacking ? -1 : 1;

    return this.args.actions
      .map((action, index) => ({ action, index }))
      .sort((a, b) => (order(a.action) - order(b.action)) * direction);
  }

  get classes() {
    const count = this.args.actions.length;
    const row = this.stacking
      ? undefined
      : (['single', 'double', 'triple', 'quadruple'][Math.min(count, 4) - 1] ??
        undefined);

    return [
      'cds--btn-set',
      this.stacking && 'cds--btn-set--stacked',
      'cds--action-set',
      row && `cds--action-set--row-${row}`,
      this.stacking && 'cds--action-set--stacking',
      `cds--action-set--${this.size}`,
    ]
      .filter(Boolean)
      .join(' ');
  }

  get buttons() {
    return this.ordered.map(({ action, index }) => {
      const ghost = action.kind === 'ghost' || action.kind === 'danger--ghost';
      const expressive = action.isExpressive ?? true;

      return {
        action,
        index,
        size: this.args.buttonSize ?? action.size,
        disabled: Boolean(action.disabled || action.loading),
        expressive,
        classes: [
          'cds--action-set__action-button',
          ghost && 'cds--action-set__action-button--ghost',
          expressive && 'cds--action-set__action-button--expressive',
          action.className,
          action.attributes?.['class'],
        ]
          .filter(Boolean)
          .join(' '),
      };
    });
  }

  click = (action: ActionSetAction, event: MouseEvent) => {
    action.onClick?.(event);
  };

  <template>
    <div class={{this.classes}} role="presentation" ...attributes>
      {{#each this.buttons key="index" as |button|}}
        <Button
          @kind={{button.action.kind}}
          @size={{button.size}}
          @isExpressive={{button.expressive}}
          @disabled={{button.disabled}}
          class={{button.classes}}
          {{on "click" (fn this.click button.action)}}
          {{setAttributes button.action.attributes}}
        >
          {{button.action.label}}
          {{#if button.action.loading}}<InlineLoading />{{/if}}
        </Button>
      {{/each}}
    </div>
  </template>
}
