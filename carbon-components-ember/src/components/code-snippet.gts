import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import style from 'ember-style-modifier';
import Button from './button.gts';
import Copy from './copy.gts';
import CopyButton from './copy-button.gts';
import ChevronDown from './icons/chevron-down.ts';
import copyToClipboard from '../modifiers/copy-to-clipboard.ts';
import { renderedTextOf } from '../utils/clipboard.ts';
import { observeResize } from '../utils/resize-observer.ts';
import { observeContent } from '../utils/truncation.ts';
import { textDefaults } from '../utils/translator.ts';

import type { CopySignature } from './copy.gts';
import type { PopoverAlignment } from './popover.gts';

export interface CodeSnippetSignature {
  Element: HTMLDivElement | HTMLSpanElement | CopySignature['Element'];
  Args: {
    /**
     * The variant: `single` (one line, the default), `multi` or `inline`.
     * @default 'single'
     */
    type?: 'single' | 'multi' | 'inline';
    /**
     * How the copy button's tooltip aligns with it. At
     * the edge of a Modal, which would cut it off, use `'bottom-end'`.
     * @default 'bottom'
     */
    align?: PopoverAlignment;
    /** **Experimental**: keeps the copy button's tooltip in view. */
    autoAlign?: boolean;
    /**
     * Labels the code's textbox, or an inline snippet's copy button.
     * Defaults to `'Copy to clipboard'`, as in Carbon React.
     * @default 'Copy to clipboard'
     */
    ariaLabel?: string;
    /**
     * The copy button's label and tooltip, except on an inline snippet, which
     * `@ariaLabel` labels.
     * @default 'Copy to clipboard'
     */
    copyButtonDescription?: string;
    /** The text to copy, instead of the code's. */
    copyText?: string;
    /** Disables the copy and Show more buttons, and takes the code out of the tab order. */
    disabled?: boolean;
    /**
     * Shown once the code is copied.
     * @default 'Copied!'
     */
    feedback?: string;
    /**
     * How long the feedback shows, in milliseconds.
     * @default 2000
     */
    feedbackTimeout?: number;
    /** Leaves out the copy button. */
    hideCopyButton?: boolean;
    /**
     * Called when the copy button is clicked, after the copy. Preventing the
     * default skips the feedback.
     */
    onClick?: (event: MouseEvent) => void;
    /**
     * Wraps long lines instead of scrolling them.
     * @default false
     */
    wrapText?: boolean;
    /**
     * The most rows a collapsed multi-line snippet shows; longer code gets
     * a Show more button. `0` removes the limit.
     * @default 15
     */
    maxCollapsedNumberOfRows?: number;
    /**
     * The most rows an expanded multi-line snippet shows; at or below
     * `@maxCollapsedNumberOfRows`, there's no Show more. Defaults to `0`, no
     * limit.
     * @default 0
     */
    maxExpandedNumberOfRows?: number;
    /**
     * The fewest rows a collapsed multi-line snippet takes.
     * @default 3
     */
    minCollapsedNumberOfRows?: number;
    /**
     * The fewest rows an expanded multi-line snippet takes.
     * @default 16
     */
    minExpandedNumberOfRows?: number;
    /**
     * The Show more button's text while collapsed.
     * @default 'Show more'
     */
    showMoreText?: string;
    /**
     * The Show more button's text while expanded.
     * @default 'Show less'
     */
    showLessText?: string;
  };
  Blocks: {
    default: [];
  };
}

const noop = () => '';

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

// Carbon React's row height, which the row limits multiply.
const ROW_HEIGHT = 16;

export default class CodeSnippet extends Component<CodeSnippetSignature> {
  @tracked expanded = false;
  codeElement?: HTMLElement;
  @tracked showMoreLess = false;

  codeId = `${guidFor(this)}-code`;

  defaultText = textDefaults(this, 'code-snippet', {
    'aria-label': 'Copy to clipboard',
    'show-less-text': 'Show less',
    'show-more-text': 'Show more',
  });

  captureCode = modifier((element: HTMLElement) => {
    this.codeElement = element;
  });

  textToCopy = () =>
    this.args.copyText ??
    (this.codeElement ? dedent(renderedTextOf(this.codeElement)) : '');

  toggleExpanded = () => {
    this.expanded = !this.expanded;
  };

  handleCopyClick = (event: MouseEvent) => {
    this.args.onClick?.(event);
  };

  get type() {
    return this.args.type ?? 'single';
  }

  get isMulti() {
    return this.type === 'multi';
  }

  // Which of the container and the <pre> takes focus; neither while disabled.
  get focusContainer() {
    return !this.isMulti && !this.args.disabled;
  }

  get focusPre() {
    return this.isMulti && !this.args.disabled;
  }

  // Only a multi-line snippet has Show more, whatever @type was before.
  get showMore() {
    return this.isMulti && this.showMoreLess;
  }

  get ariaLabel() {
    return this.args.ariaLabel ?? this.defaultText('aria-label');
  }

  get maxCollapsedNumberOfRows() {
    return this.args.maxCollapsedNumberOfRows ?? 15;
  }

  get maxExpandedNumberOfRows() {
    return this.args.maxExpandedNumberOfRows ?? 0;
  }

  get minCollapsedNumberOfRows() {
    return this.args.minCollapsedNumberOfRows ?? 3;
  }

  get minExpandedNumberOfRows() {
    return this.args.minExpandedNumberOfRows ?? 16;
  }

  get expandText() {
    return this.expanded
      ? (this.args.showLessText ?? this.defaultText('show-less-text'))
      : (this.args.showMoreText ?? this.defaultText('show-more-text'));
  }

  get classes() {
    const { disabled, hideCopyButton, wrapText } = this.args;

    return [
      'cds--snippet',
      `cds--snippet--${this.type}`,
      this.type !== 'inline' && disabled && 'cds--snippet--disabled',
      this.isMulti && this.expanded && 'cds--snippet--expand',
      hideCopyButton && 'cds--snippet--no-copy',
      wrapText && 'cds--snippet--wraptext',
    ]
      .filter(Boolean)
      .join(' ');
  }

  // Carbon React sets these inline, on the container and the <pre>.
  get heights() {
    if (!this.isMulti) {
      return {};
    }

    const [max, min] = this.expanded
      ? [this.maxExpandedNumberOfRows, this.minExpandedNumberOfRows]
      : [this.maxCollapsedNumberOfRows, this.minCollapsedNumberOfRows];
    const heights: Record<string, string> = {};

    if (max > 0) {
      heights['max-height'] = `${max * ROW_HEIGHT}px`;
    }

    if (min > 0) {
      heights['min-height'] = `${min * ROW_HEIGHT}px`;
    }

    return heights;
  }

  // As Carbon React: Show more only when the code is taller than the
  // collapsed snippet. Unlike it, an expanded one collapses only once its code
  // fits collapsed too. The <code> is inline, so its <pre> is what resizes,
  // though not once it's clipped, so changes to the code measure too.
  // offsetHeight, unlike getBoundingClientRect, ignores transforms.
  measureCode = modifier((code: HTMLElement) => {
    if (!this.isMulti) {
      return;
    }

    const measure = () => {
      const height = code.offsetHeight;
      const maxCollapsed = this.maxCollapsedNumberOfRows;
      const maxExpanded = this.maxExpandedNumberOfRows;
      const minExpanded = this.minExpandedNumberOfRows;

      this.showMoreLess =
        maxCollapsed > 0 &&
        (maxExpanded <= 0 || maxExpanded > maxCollapsed) &&
        height > maxCollapsed * ROW_HEIGHT;

      const rowsThatFit =
        maxCollapsed > 0 ? Math.min(minExpanded, maxCollapsed) : minExpanded;

      if (
        this.expanded &&
        rowsThatFit > 0 &&
        height <= rowsThatFit * ROW_HEIGHT
      ) {
        this.expanded = false;
      }
    };

    const stopResize = observeResize(code.parentElement ?? code, measure);
    const stopContent = observeContent(code, measure);

    return () => {
      stopResize();
      stopContent();
    };
  });

  <template>
    {{#if (eq this.type "inline")}}
      {{#if @hideCopyButton~}}
        <span class={{this.classes}} ...attributes>
          <code id={{this.codeId}}>{{yield}}</code>
        </span>
      {{~else~}}
        <Copy
          @align={{@align}}
          @ariaLabel={{this.ariaLabel}}
          @autoAlign={{@autoAlign}}
          @disabled={{@disabled}}
          @feedback={{@feedback}}
          @feedbackTimeout={{@feedbackTimeout}}
          class={{this.classes}}
          ...attributes
          aria-describedby={{this.codeId}}
          {{copyToClipboard text=this.textToCopy}}
          {{on "click" this.handleCopyClick}}
        >
          <code id={{this.codeId}} {{this.captureCode}}>
            {{~yield~}}
          </code>
        </Copy>
      {{~/if}}
    {{else~}}
      <div class={{this.classes}} ...attributes>
        {{! What scrolls is the focusable textbox, so a keyboard can scroll the
          code: a multi-line snippet's <pre>, as in Carbon React. }}
        <div
          class="cds--snippet-container"
          role={{unless this.isMulti "textbox"}}
          tabindex={{if this.focusContainer "0"}}
          aria-label={{unless this.isMulti this.ariaLabel}}
          aria-readonly={{unless this.isMulti "true"}}
          {{style this.heights}}
        >
          <pre
            role={{if this.isMulti "textbox"}}
            tabindex={{if this.focusPre "0"}}
            aria-label={{if this.isMulti this.ariaLabel}}
            aria-readonly={{if this.isMulti "true"}}
            aria-multiline={{if this.isMulti "true"}}
            {{style this.heights}}
          >
            {{~noop~}}
            <code {{this.captureCode}} {{this.measureCode}}>
              {{~yield~}}
            </code>
            {{~noop~}}
          </pre>
        </div>
        {{#unless @hideCopyButton}}
          <CopyButton
            @align={{@align}}
            @autoAlign={{@autoAlign}}
            @disabled={{@disabled}}
            @feedback={{@feedback}}
            @feedbackTimeout={{@feedbackTimeout}}
            @iconDescription={{@copyButtonDescription}}
            @size={{if this.isMulti "sm" "md"}}
            {{copyToClipboard text=this.textToCopy}}
            {{on "click" this.handleCopyClick}}
          />
        {{/unless}}
        {{#if this.showMore}}
          <Button
            @kind="ghost"
            @size="sm"
            @disabled={{@disabled}}
            class="cds--snippet-btn--expand"
            {{on "click" this.toggleExpanded}}
          >
            <span class="cds--snippet-btn--text">{{this.expandText}}</span>
            <ChevronDown
              @svgClass="cds--icon-chevron--down cds--snippet__icon"
            />
          </Button>
        {{/if}}
      </div>
    {{~/if}}
  </template>
}
