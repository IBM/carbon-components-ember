/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { rawTimeout, task } from 'ember-concurrency';
import Copy from '../icons/copy.ts';
import Button from '../button.gts';
import type { ButtonSignature } from '../button.gts';
import Tooltip from '../tooltip.gts';
import RouterLink from '../-private/router-link.gts';
import type { TooltipSignature } from '../tooltip.gts';
import type { ToolbarAction } from './toolbar.gts';

export interface ToolbarActionButtonSignature {
  Element: TooltipSignature['Element'] | ButtonSignature['Element'];
  Args: {
    action: ToolbarAction;
  };
}

/**
 * A single toolbar action rendered as an icon-only ghost button (or, when
 * `href` or `route` is set, a matching-styled link), with a tooltip showing
 * its label.
 * Shared between `Toolbar`'s visible row and its offscreen measurement row -
 * see `toolbar.gts`.
 */
export default class ToolbarActionButton extends Component<ToolbarActionButtonSignature> {
  @tracked showingFeedback = false;

  get icon() {
    const { icon, feedback } = this.args.action;
    return icon ?? (feedback === undefined ? undefined : Copy);
  }

  get label() {
    const { text, feedback } = this.args.action;
    return this.showingFeedback && feedback !== undefined ? feedback : text;
  }

  hideFeedback = task({ restartable: true }, async () => {
    await rawTimeout(this.args.action.feedbackTimeout ?? 2000);
    this.showingFeedback = false;
  });

  handleClick = () => {
    this.args.action.onClick?.();
    if (this.args.action.feedback !== undefined) {
      this.showingFeedback = true;
      void this.hideFeedback.perform();
    }
  };

  // As upstream's, a link action calls its onClick too.
  handleLinkClick = (event: MouseEvent) => {
    if (this.args.action.disabled) {
      event.preventDefault();
      event.stopPropagation();
      return;
    }
    this.args.action.onClick?.();
  };

  <template>
    {{#if (or @action.href @action.route @action.externalRoute)~}}
      <Tooltip @label={{@action.text}} @align="bottom" ...attributes>
        {{! Disabled, it's a link to nowhere. }}
        <RouterLink
          @href={{unless @action.disabled @action.href}}
          @route={{unless @action.disabled @action.route}}
          @externalRoute={{unless @action.disabled @action.externalRoute}}
          @models={{@action.models}}
          @query={{@action.query}}
          target={{or @action.target "_self"}}
          class="cds--btn cds--btn--icon-only cds--btn--ghost cds--layout--size-{{or
              @action.size
              'md'
            }}
            {{if @action.disabled 'cds--btn--disabled'}}"
          role={{if @action.disabled "link"}}
          aria-disabled={{if @action.disabled "true"}}
          data-testid={{@action.testId}}
          {{on "click" this.handleLinkClick}}
        >
          {{#if this.icon}}<this.icon @size={{16}} />{{/if}}
        </RouterLink>
      </Tooltip>
    {{~else~}}
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription={{this.label}}
        @tooltipPosition="bottom"
        @size={{or @action.size "md"}}
        @isSelected={{@action.isSelected}}
        @disabled={{@action.disabled}}
        data-testid={{@action.testId}}
        ...attributes
        {{on "click" this.handleClick}}
      >
        {{#if this.icon}}<this.icon @size={{16}} />{{/if}}
      </Button>
    {{~/if}}
  </template>
}
