import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { task, timeout } from 'ember-concurrency';
import captureElement from '../modifiers/capture-element.ts';
import copyToClipboard from '../modifiers/copy-to-clipboard.ts';
import { textOf } from '../utils/clipboard.ts';
import { textDefaults } from '../utils/translator.ts';
import CopyTrigger from './-private/copy-trigger.gts';
import CopyIcon from './icons/copy.ts';
import { LayoutConstraint } from './layout.gts';

import type { ButtonSignature } from './button.gts';
import type { IconButtonSignature } from './icon-button.gts';
import type { PopoverAlignment } from './popover.gts';

export interface CopyButtonSignature {
  Args: {
    targetElementId?: string;
    targetElement?: Element;
    /** Renders an inline CodeSnippet's button: the block as its content, with the snippet's classes. */
    inline?: boolean;
    align?: PopoverAlignment;
    autoAlign?: boolean;
    /** IconButton's `@badgeCount`. */
    badgeCount?: IconButtonSignature['Args']['badgeCount'];
    disabled?: boolean;
    feedback?: string;
    feedbackTimeout?: number;
    iconDescription?: string;
    /**
     * The button's kind. Without one it has no kind class and keeps the copy
     * button's own colors, as in Carbon React.
     */
    kind?: ButtonSignature['Args']['kind'];
    /** The button's size. Defaults to `'md'`, and to none when `@inline`. */
    size?: ButtonSignature['Args']['size'];
    /** The text to copy, instead of the target's or the block's. */
    copyText?: string;
  };
  Element: ButtonSignature['Element'];
  Blocks: {
    default: [];
  };
}

// Drops the template's own indentation around the copied text, keeping the
// code's.
function dedent(text: string) {
  const lines = text
    .replace(/^\s*\n/, '')
    .trimEnd()
    .split('\n');
  const indents = lines
    .filter((line) => line.trim())
    .map((line) => /^[ \t]*/.exec(line)![0].length);
  const indent = Math.min(...indents, Infinity);

  return lines
    .map((line) => line.slice(Number.isFinite(indent) ? indent : 0))
    .join('\n');
}

// As Carbon React's CopyButton.
const SIZE = { default: 'md', max: 'lg' } as const;

export default class CopyButton extends Component<CopyButtonSignature> {
  @tracked didCopy: boolean = false;
  codeElement?: HTMLElement;

  codeId = `${guidFor(this)}-code`;

  defaultText = textDefaults(this, 'copy-button', {
    feedback: 'Copied!',
    'icon-description': 'Copy to clipboard',
  });

  get align(): PopoverAlignment {
    return this.args.align ?? 'bottom';
  }

  get feedbackTimeout() {
    return this.args.feedbackTimeout ?? 2000;
  }

  get size() {
    return this.args.size ?? (this.args.inline ? undefined : 'md');
  }

  get label() {
    return this.didCopy
      ? (this.args.feedback ?? this.defaultText('feedback'))
      : (this.args.iconDescription ?? this.defaultText('icon-description'));
  }

  // As Carbon React: the feedback stays up for its timeout after the
  // pointer leaves.
  get leaveDelayMs() {
    return this.didCopy ? this.feedbackTimeout : 100;
  }

  captureCodeElement = (element: HTMLElement) => {
    this.codeElement = element;
  };

  hideFeedback = task({ restartable: true }, async () => {
    await timeout(this.feedbackTimeout);
    this.didCopy = false;
  });

  textToCopy = () => {
    if (this.args.copyText !== undefined) {
      return this.args.copyText;
    }

    const target =
      this.args.targetElement ??
      (this.args.targetElementId
        ? document.getElementById(this.args.targetElementId)
        : null) ??
      this.codeElement;

    return target ? dedent(textOf(target)) : '';
  };

  showFeedback = () => {
    this.didCopy = true;
    void this.hideFeedback.perform();
  };

  <template>
    {{#if @inline~}}
      <CopyTrigger
        @align={{this.align}}
        @autoAlign={{@autoAlign}}
        @badgeCount={{@badgeCount}}
        @disabled={{@disabled}}
        @label={{this.label}}
        @leaveDelayMs={{this.leaveDelayMs}}
        @size={{this.size}}
        class="cds--snippet cds--snippet--inline"
        aria-describedby={{this.codeId}}
        ...attributes
        {{copyToClipboard text=this.textToCopy onSuccess=this.showFeedback}}
      >
        <code id={{this.codeId}} {{captureElement this.captureCodeElement}}>
          {{~yield~}}
        </code>
      </CopyTrigger>
    {{~else~}}
      <LayoutConstraint @size={{SIZE}}>
        <CopyTrigger
          @align={{this.align}}
          @autoAlign={{@autoAlign}}
          @badgeCount={{@badgeCount}}
          @disabled={{@disabled}}
          @kind={{if @kind @kind ""}}
          @label={{this.label}}
          @leaveDelayMs={{this.leaveDelayMs}}
          @size={{this.size}}
          class="cds--copy-btn"
          ...attributes
          {{copyToClipboard text=this.textToCopy onSuccess=this.showFeedback}}
        >
          {{#if (has-block)}}
            <code
              class="cds--visually-hidden"
              {{captureElement this.captureCodeElement}}
            >
              {{~yield~}}
            </code>
          {{/if}}
          <CopyIcon @svgClass="cds--snippet__icon" />
        </CopyTrigger>
      </LayoutConstraint>
    {{~/if}}
  </template>
}
