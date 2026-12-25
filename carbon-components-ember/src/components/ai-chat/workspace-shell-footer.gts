/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import Button from '../button.gts';
import './rounded.scss';
import './workspace-shell.scss';
import { observeResize } from '../../utils/resize-observer.ts';

import type { ButtonSignature } from '../button.gts';
import type { IconComponent } from '../icon.gts';

export type WorkspaceShellFooterAction = {
  label: string;
  id?: string;
  kind?: ButtonSignature['Args']['kind'];
  disabled?: boolean;
  payload?: unknown;
  icon?: IconComponent;
};

export interface WorkspaceShellFooterSignature {
  Element: HTMLDivElement;
  Args: {
    /** The footer's buttons, ordered by `kind`. Each has a `label` and optionally an `id`, `kind`, `icon`, `disabled` and `payload`. */
    actions?: WorkspaceShellFooterAction[];
    /** Called with the action when its button is clicked. */
    onClick?: (action: WorkspaceShellFooterAction) => void;
  };
}

const RANK: Record<string, number> = {
  ghost: 1,
  'danger--ghost': 2,
  tertiary: 3,
  danger: 5,
  primary: 6,
};

const watchStacked = modifier(
  (element: HTMLElement, [onChange]: [(stacked: boolean) => void]) => {
    return observeResize(element, () => onChange(element.offsetWidth < 671));
  },
);

/**
 * The footer section of a `WorkspaceShell`: a row of action buttons that
 * reorders (ghost/tertiary actions lead, primary trails) and stacks
 * vertically once the shell narrows below 671px, matching upstream's own
 * breakpoint.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-workspace-shell-footer`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/workspace-shell).
 */
export default class WorkspaceShellFooter extends Component<WorkspaceShellFooterSignature> {
  @tracked isStacked = false;

  // Keyed by their place in `@actions`, so a button stays its action's as
  // they're sorted again.
  get sortedActions() {
    const rank = (a: WorkspaceShellFooterAction) =>
      RANK[a.kind ?? 'primary'] ?? 4;

    return (this.args.actions ?? [])
      .map((action, index) => ({ action, index }))
      .sort((a, b) => {
        const diff = rank(a.action) - rank(b.action);

        return this.isStacked ? -diff : diff;
      });
  }

  get isThreeButtons() {
    return (this.args.actions ?? []).length === 3;
  }

  setStacked = (stacked: boolean) => {
    this.isStacked = stacked;
  };

  handleClick = (footerAction: WorkspaceShellFooterAction) => {
    this.args.onClick?.(footerAction);
  };

  <template>
    <div
      data-rounded="bottom"
      data-stacked={{if this.isStacked ""}}
      class="cds-aichat-workspace-shell__footer
        {{if
          this.isThreeButtons
          'cds-aichat-workspace-shell__footer--three-buttons'
        }}"
      ...attributes
      {{watchStacked this.setStacked}}
    >
      {{#each this.sortedActions key="index" as |sorted|}}
        <Button
          @kind={{sorted.action.kind}}
          @size="2xl"
          @disabled={{sorted.action.disabled}}
          @renderIcon={{sorted.action.icon}}
          {{on "click" (fn this.handleClick sorted.action)}}
        >{{sorted.action.label}}</Button>
      {{/each}}
    </div>
  </template>
}
