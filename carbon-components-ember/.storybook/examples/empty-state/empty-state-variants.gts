import Component from '@glimmer/component';

import Information from '../../../src/components/icons/information.ts';
import Tooltip from '../../../src/components/tooltip.gts';
import '#storybook/styles/examples/empty-state.css';
import {
  actionFor,
  actionType,
  linkFor,
  secondaryActionFor,
} from './actions.ts';
import { CUSTOM_ILLUSTRATION } from './assets.ts';
import EmptyState from './empty-state.gts';

import type { ActionFlags, ActionType } from './actions.ts';
import type { EmptyStateSignature } from './empty-state.gts';

// The Default story: the recipe with the story's controls turned into its
// arguments, as Carbon React's `getEmptyStateProps` does. Each flag works on
// its own, and the flags win over `@actionType`.

export interface EmptyStateVariantsSignature {
  Args: ActionFlags & {
    title?: string;
    subtitleType?: 'default' | 'withTooltip';
    headingAs?: EmptyStateSignature['Args']['headingAs'];
    size?: EmptyStateSignature['Args']['size'];
    actionType?: ActionType;
    /** Show the subtitle with an inline tooltip. */
    WithTooltipInSubtitle?: boolean;
    /** Render with a custom SVG illustration. */
    WithCustomIllustration?: boolean;
    onActionClick?: (event: MouseEvent) => void;
  };
}

export default class EmptyStateVariants extends Component<EmptyStateVariantsSignature> {
  get title() {
    return this.args.title ?? '';
  }

  // As React's `getEmptyStateProps`: the tooltip flag wins, and no subtitle
  // type means no subtitle.
  get subtitle() {
    return this.args.WithTooltipInSubtitle
      ? 'withTooltip'
      : this.args.subtitleType;
  }

  get illustration() {
    return this.args.WithCustomIllustration ? CUSTOM_ILLUSTRATION : undefined;
  }

  get illustrationDescription() {
    return this.args.WithCustomIllustration ? 'Test alt text' : undefined;
  }

  get action() {
    return actionFor(
      actionType(this.args, this.args.actionType),
      this.args.onActionClick,
    );
  }

  get secondaryAction() {
    return secondaryActionFor(this.args, this.args.onActionClick);
  }

  get link() {
    return linkFor(this.args);
  }

  <template>
    {{#let
      (component
        EmptyState
        title=this.title
        headingAs=@headingAs
        size=@size
        illustration=this.illustration
        illustrationDescription=this.illustrationDescription
        action=this.action
        secondaryAction=this.secondaryAction
        link=this.link
      )
      as |State|
    }}
      {{#if this.subtitle}}
        <State>
          <:subtitle>
            {{~! prettier-ignore ~}}
            {{~#if (eq this.subtitle "withTooltip")~}}
              Click <span>here</span> to upload your data<Tooltip @label="Facts and statistics collected together for reference or analysis" as |trigger|><button class="examples-empty-state-story__tooltip-trigger" type="button" {{trigger}}><Information /></button></Tooltip>
            {{~else~}}
              Click <span>Upload assets</span> to upload your data
            {{~/if~}}
          </:subtitle>
        </State>
      {{else}}
        <State />
      {{/if}}
    {{/let}}
  </template>
}
