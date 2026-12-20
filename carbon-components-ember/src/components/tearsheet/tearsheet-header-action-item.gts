/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { modifier } from 'ember-modifier';
import { afterRender } from '../../utils/after-render.ts';

import type Owner from '@ember/owner';
import type { IconComponent } from '../icon.gts';
import type TearsheetHeaderActions from './tearsheet-header-actions.gts';

export interface TearsheetHeaderActionItemSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The actions it's in: `TearsheetHeaderActions` yields this part bound to
     * them.
     */
    actions: TearsheetHeaderActions;
    /** The label of its item in the menu, once it doesn't fit. */
    overflowItemLabel?: string;
    /**
     * The icon of its item in the menu, which Carbon React takes from the
     * `renderIcon` of the button it's given.
     */
    renderIcon?: IconComponent;
  };
  Blocks: {
    /** The action, usually a `Button`. */
    default: [];
  };
}

/**
 * One of a Tearsheet's header actions. Once it doesn't fit, it's an item in
 * the actions' menu, which activates the action's button.
 */
export default class TearsheetHeaderActionItem extends Component<TearsheetHeaderActionItemSignature> {
  @tracked element?: HTMLElement;

  constructor(owner: Owner, args: TearsheetHeaderActionItemSignature['Args']) {
    super(owner, args);
    // The actions read their items during this render; register after it.
    afterRender(this, () => {
      args.actions.register(this);
      registerDestructor(this, () => args.actions.unregister(this));
    });
  }

  capture = modifier((element: HTMLElement) => {
    const cancel = afterRender(this, () => {
      this.element = element;
    });

    return () => {
      cancel();
      this.element = undefined;
    };
  });

  get label() {
    return this.args.overflowItemLabel ?? '';
  }

  // The menu item does what the action's button does.
  activate = () => {
    this.element?.querySelector<HTMLElement>('button, a[href]')?.click();
  };

  <template>
    <div
      class="cds--tearsheet__header-action-item"
      ...attributes
      {{this.capture}}
    >{{yield}}</div>
  </template>
}
