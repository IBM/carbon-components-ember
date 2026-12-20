/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';

import AILabelActions from './ai-label/-actions.gts';
import AILabelContent from './ai-label/-content.gts';
import Button from './button.gts';
import Undo from './icons/undo.ts';
import Toggletip from './toggletip.gts';
import { textDefaults } from '../utils/translator.ts';

import type { ButtonSignature } from './button.gts';
import type { ToggletipSignature } from './toggletip.gts';
import type { PopoverAlignment } from './popover.gts';
import type { WithBoundArgs } from '@glint/template';

export type AILabelSize = 'mini' | '2xs' | 'xs' | 'sm' | 'md' | 'lg' | 'xl';

export interface AILabelSignature {
  Element: ToggletipSignature['Element'] | ButtonSignature['Element'];
  Args: {
    /**
     * Classes for the wrapper, as Carbon React's `className`. `class` and the
     * other attributes go on the toggletip, or on the revert button with
     * `@revertActive`.
     */
    className?: string;
    /** The text in the label's button. Defaults to `AI`. */
    aiText?: string;
    /**
     * With `@kind="inline"`, text shown after `@aiText`, which then also names
     * the button.
     */
    textLabel?: string;
    /** `default` is a small tag-like button; `inline` sits in running text. */
    kind?: 'default' | 'inline';
    /** Defaults to `xs`. Components that host an AI label pass their own. */
    size?: AILabelSize;
    /**
     * Where the label's content opens relative to its button. Defaults to
     * `bottom`.
     */
    align?: PopoverAlignment;
    /**
     * Offsets the content along its alignment axis when it floats. Defaults
     * to `-24` for the `mini`, `2xs` and `xs` sizes, otherwise `0`.
     */
    alignmentAxisOffset?: ToggletipSignature['Args']['alignmentAxisOffset'];
    /**
     * Keeps the content within the viewport, flipping it to another side when
     * it doesn't fit. Defaults to `true`.
     */
    autoAlign?: boolean;
    /** The element `@autoAlign` keeps the content within. */
    autoAlignBoundary?: ToggletipSignature['Args']['autoAlignBoundary'];
    /** Opens the content on first render. */
    defaultOpen?: boolean;
    /**
     * Read after `@aiText` to name the button. Defaults to
     * `Show information`.
     */
    ariaLabel?: string;
    /**
     * Shows a button that reverts AI-changed content, in place of the label,
     * for when the user has edited it.
     */
    revertActive?: boolean;
    /** Names the revert button. Defaults to `Revert to AI input`. */
    revertLabel?: string;
    onRevertClick?: () => void;
  };
  Blocks: {
    default: [
      {
        Content: WithBoundArgs<typeof AILabelContent, 'Content'>;
        Actions: typeof AILabelActions;
      },
    ];
  };
}

/**
 * Marks AI-generated content. Its button opens a toggletip explaining how AI
 * was used: put that explanation in the yielded `Content`, and any buttons in
 * `Actions` inside it.
 */
export default class AILabel extends Component<AILabelSignature> {
  id = guidFor(this);

  defaultText = textDefaults(this, 'ai-label', {
    'ai-text': 'AI',
    'aria-label': 'Show information',
    'revert-label': 'Revert to AI input',
  });

  revert = () => {
    this.args.onRevertClick?.();
  };

  get aiText() {
    return this.args.aiText ?? this.defaultText('ai-text');
  }

  get kind() {
    return this.args.kind ?? 'default';
  }

  get size() {
    return this.args.size ?? 'xs';
  }

  get autoAlign() {
    return this.args.autoAlign ?? true;
  }

  get alignmentAxisOffset() {
    return (
      this.args.alignmentAxisOffset ??
      (['mini', '2xs', 'xs'].includes(this.size) ? -24 : 0)
    );
  }

  get inlineText() {
    return this.kind === 'inline' ? this.args.textLabel : undefined;
  }

  // An inline label's visible text names it; a default one reads its
  // `@aiText` followed by `@textLabel` or `@ariaLabel`.
  get buttonLabel() {
    if (this.kind === 'inline') {
      return '';
    }

    return `${this.aiText} ${this.args.textLabel ?? this.args.ariaLabel ?? this.defaultText('aria-label')}`;
  }

  get revertLabel() {
    return this.args.revertLabel || this.defaultText('revert-label');
  }

  get buttonClasses() {
    const classes = [
      'cds--ai-label__button',
      `cds--ai-label__button--${this.size}`,
      `cds--ai-label__button--${this.kind}`,
    ];

    if (this.inlineText) {
      classes.push('cds--ai-label__button--inline-with-content');
    }

    return classes.join(' ');
  }

  <template>
    <div
      id={{this.id}}
      class="cds--ai-label
        {{if @revertActive 'cds--ai-label--revert'}}
        {{@className}}"
    >
      {{#if @revertActive}}
        <Button
          @kind="ghost"
          @hasIconOnly={{true}}
          @size="sm"
          @iconDescription={{this.revertLabel}}
          {{on "click" this.revert}}
          ...attributes
        >
          <Undo @size="16" />
        </Button>
      {{else}}
        <Toggletip
          @align={{@align}}
          @alignmentAxisOffset={{this.alignmentAxisOffset}}
          @autoAlign={{this.autoAlign}}
          @autoAlignBoundary={{@autoAlignBoundary}}
          @defaultOpen={{@defaultOpen}}
          ...attributes
          as |toggletip|
        >
          <toggletip.Button
            @label={{this.buttonLabel}}
            class={{this.buttonClasses}}
          >
            <span class="cds--ai-label__text">{{this.aiText}}</span>
            {{#if this.inlineText}}
              <span class="cds--ai-label__additional-text">
                {{~this.inlineText~}}
              </span>
            {{/if}}
          </toggletip.Button>
          {{~yield
            (hash
              Content=(component AILabelContent Content=toggletip.Content)
              Actions=AILabelActions
            )
          ~}}
        </Toggletip>
      {{/if}}
    </div>
  </template>
}
