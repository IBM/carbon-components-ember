/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Card from './card.gts';
import CodeSnippet from './code-snippet.gts';
import { textDefaults } from '../../utils/translator.ts';

import type { CardSignature } from './card.gts';
import type { CodeSnippetSignature } from './code-snippet.gts';
import type { MarkdownRendererCodeBlockArgs } from './-markdown-render.ts';

type SnippetArgs = CodeSnippetSignature['Args'];

/** `Markdown`'s arguments for the `CodeSnippet`s it renders code blocks in. */
export interface MarkdownCodeSnippetArgs {
  /**
   * Highlights the syntax of code blocks.
   * @default true
   */
  codeSnippetHighlight?: SnippetArgs['highlight'];
  /**
   * Text of the button that collapses a long code block.
   * @default 'Show less'
   */
  codeSnippetShowLessText?: SnippetArgs['showLessText'];
  /**
   * Text of the button that expands a long code block.
   * @default 'Show more'
   */
  codeSnippetShowMoreText?: SnippetArgs['showMoreText'];
  /**
   * The tooltip of a code block's copy button.
   * @default 'Copy code'
   */
  codeSnippetCopyButtonTooltipContent?: SnippetArgs['copyButtonTooltipContent'];
  /**
   * Feedback text shown after copying a code block.
   * @default 'Copied!'
   */
  codeSnippetFeedback?: SnippetArgs['feedback'];
  /**
   * How long that feedback stays, in milliseconds.
   * @default 2000
   */
  codeSnippetFeedbackTimeout?: SnippetArgs['feedbackTimeout'];
  /** Formats a code block's line count. Defaults to `${count} lines`. */
  codeSnippetGetLineCountText?: SnippetArgs['getLineCountText'];
  /**
   * Names a code block's content.
   * @default 'Code snippet'
   */
  codeSnippetAriaLabelReadOnly?: SnippetArgs['ariaLabelReadOnly'];
  /**
   * Accepted for parity: a code block in markdown can't be edited.
   * @default 'Code editor'
   */
  codeSnippetAriaLabelEditable?: SnippetArgs['ariaLabelEditable'];
}

export interface MarkdownCodeBlockSignature {
  Element: CardSignature['Element'];
  Args: {
    /** The code block, as the `codeBlock` block gets it. */
    codeBlock: MarkdownRendererCodeBlockArgs;
    /** `Markdown`'s own arguments. */
    options: MarkdownCodeSnippetArgs;
  };
}

/** What `Markdown` renders a fenced code block as. */
export default class MarkdownCodeBlock extends Component<MarkdownCodeBlockSignature> {
  defaultText = textDefaults(this, 'ai-chat.markdown', {
    'code-snippet-copy-button-tooltip-content': 'Copy code',
  });

  // markdown-it ends the code with a newline, and the snippet would show and
  // count the empty text after it as a line.
  get code() {
    return this.args.codeBlock.code.replace(/\n$/, '');
  }

  get highlight() {
    return this.args.options.codeSnippetHighlight ?? true;
  }

  get copyButtonTooltipContent() {
    return (
      this.args.options.codeSnippetCopyButtonTooltipContent ??
      this.defaultText('code-snippet-copy-button-tooltip-content')
    );
  }

  <template>
    <Card
      class="cds-aichat-markdown__code-block"
      @isFlush={{true}}
      ...attributes
    >
      <:body>
        <CodeSnippet
          data-rounded
          @code={{this.code}}
          @language={{@codeBlock.language}}
          @detectLanguage={{true}}
          @highlight={{this.highlight}}
          @showLessText={{@options.codeSnippetShowLessText}}
          @showMoreText={{@options.codeSnippetShowMoreText}}
          @copyButtonTooltipContent={{this.copyButtonTooltipContent}}
          @feedback={{@options.codeSnippetFeedback}}
          @feedbackTimeout={{@options.codeSnippetFeedbackTimeout}}
          @getLineCountText={{@options.codeSnippetGetLineCountText}}
          @ariaLabelReadOnly={{@options.codeSnippetAriaLabelReadOnly}}
          @ariaLabelEditable={{@options.codeSnippetAriaLabelEditable}}
        />
      </:body>
    </Card>
  </template>
}
