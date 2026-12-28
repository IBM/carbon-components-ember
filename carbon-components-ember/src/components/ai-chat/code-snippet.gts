/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { waitForPromise } from '@ember/test-waiters';
import style from 'ember-style-modifier';
import Button from '../button.gts';
import SkeletonText from '../skeleton-text.gts';
import AiChatToolbar from './toolbar.gts';
import Copy from '../icons/copy.ts';
import ChevronDown from '../icons/chevron-down.ts';
import { writeToClipboard } from '../../utils/clipboard.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import {
  buildContainerStyles,
  evaluateShowMoreButton,
} from './-code-snippet/layout-utils.ts';
import { loadCodeMirrorRuntime } from './-code-snippet/codemirror-loader.ts';
import { textDefaults } from '../../utils/translator.ts';
import './code-snippet.scss';
import './rounded.scss';

import type Owner from '@ember/owner';
import type { EditorView } from '@codemirror/view';
import type { Compartment } from '@codemirror/state';
import type { ToolbarAction } from './toolbar.gts';
import type {
  LanguageController,
  LanguageStateUpdate,
} from './-code-snippet/language-controller.ts';
import type { EditorText } from './-code-snippet/base-setup.ts';
import type { ContentSyncHandle } from './-code-snippet/content-sync.ts';
import type { LineCountFormatter } from './-code-snippet/formatters.ts';
import type { CodeMirrorRuntimeModule } from './-code-snippet/codemirror-loader.ts';

export interface CodeSnippetSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The code to display/edit. The sole content source - see the class doc.
     * Setting the value it already has leaves what was typed in an editable one.
     */
    code?: string;
    /** Language used for syntax highlighting (an exact `@codemirror/language-data` name, or a common alias/extension - see `-code-snippet/language-utils.ts`). */
    language?: string;
    /**
     * Whether the snippet is an editable surface rather than a read-only display.
     * @default false
     */
    editable?: boolean;
    /**
     * Enables syntax highlighting (language detection/label-locking still runs either way).
     * @default false
     */
    highlight?: boolean;
    /**
     * Fallback language used for empty editable content when nothing else resolves one.
     * @default 'javascript'
     */
    defaultLanguage?: string;
    /**
     * Show the detected language label in the header. When `false` (the default), only an explicit `@language` renders a label.
     * @default false
     */
    detectLanguage?: boolean;
    /**
     * `true` to disable the editor, so its content can't be edited, and its show more button.
     * @default false
     */
    disabled?: boolean;
    /**
     * `true` to hide the copy button.
     * @default false
     */
    hideCopyButton?: boolean;
    /**
     * `true` to hide the header with the language label and toolbar.
     * @default false
     */
    hideHeader?: boolean;
    /**
     * `true` to hide the line numbers.
     * @default false
     */
    hideLineNumbers?: boolean;
    /**
     * Hides the fold gutter, removing the ability to collapse/expand code blocks (drops the fold keymap too).
     * @default false
     */
    hideFold?: boolean;
    /**
     * Max rows shown when collapsed. `0` (with `@maxExpandedNumberOfRows` also `0`) enables fill-container mode; `Infinity` grows with content instead of scrolling.
     * @default 15
     */
    maxCollapsedNumberOfRows?: number;
    /**
     * Max rows shown when expanded (`0` = unlimited).
     * @default 0
     */
    maxExpandedNumberOfRows?: number;
    /**
     * Min rows shown when collapsed.
     * @default 3
     */
    minCollapsedNumberOfRows?: number;
    /**
     * Min rows shown when expanded.
     * @default 16
     */
    minExpandedNumberOfRows?: number;
    /**
     * Text of the button that collapses the snippet.
     * @default 'Show less'
     */
    showLessText?: string;
    /**
     * Text of the button that expands the snippet.
     * @default 'Show more'
     */
    showMoreText?: string;
    /**
     * The copy button's tooltip.
     * @default 'Copy to clipboard'
     */
    copyButtonTooltipContent?: string;
    /**
     * Feedback text shown after copying.
     * @default 'Copied!'
     */
    feedback?: string;
    /**
     * How long the feedback stays, in milliseconds.
     * @default 2000
     */
    feedbackTimeout?: number;
    /**
     * Label of a fold gutter marker that collapses a block.
     * @default 'Collapse code block'
     */
    foldCollapseLabel?: string;
    /**
     * Label of a fold gutter marker that expands a block.
     * @default 'Expand code block'
     */
    foldExpandLabel?: string;
    /**
     * Aria-label for the editable surface. `{language}` is replaced with the detected/declared language once locked in.
     * @default 'Code editor'
     */
    ariaLabelEditable?: string;
    /**
     * Aria-label for the read-only surface. `{language}` is replaced with the detected/declared language once locked in.
     * @default 'Code snippet'
     */
    ariaLabelReadOnly?: string;
    /** Formats the line-count label. Defaults to `${count} lines`. */
    getLineCountText?: LineCountFormatter;
    /** Extra toolbar actions, rendered after the copy button (unless `@hideCopyButton`). */
    actions?: ToolbarAction[];
    /**
     * Enables responsive overflow on the toolbar - see `Toolbar`'s own `@overflow`.
     * @default false
     */
    overflow?: boolean;
    /** Fires with the new content on every edit. Only meaningful with `@editable={{true}}` - a read-only snippet never changes its own doc. */
    onChange?: (content: string) => void;
  };
  Blocks: {
    /** Header actions that always stay visible, after the others. */
    fixedActions: [];
    /** An AI label, before the header's actions. */
    decorator: [];
  };
}

/**
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-code-snippet`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/code-snippet) -
 * a CodeMirror 6 powered code display/editor with language detection,
 * folding, and a collapse/expand affordance for long snippets. It's exported
 * from `carbon-components-ember/ai-chat`, next to Carbon's own `CodeSnippet`
 * in `carbon-components-ember/components`.
 *
 * **CodeMirror itself is entirely dynamically imported** - `code-snippet.gts`
 * never statically imports `@codemirror/*`/`@lezer/*`; every real import
 * lives in `-code-snippet/codemirror-runtime.ts`, reached only through
 * `-code-snippet/codemirror-loader.ts`'s `loadCodeMirrorRuntime()`, so a
 * bundler splits CodeMirror's core into its own lazy chunk (same pattern as
 * `PromptLine`'s Tiptap `rich-controller.ts`). Each of the 23
 * `@codemirror/lang-*` grammars (plus `@codemirror/legacy-modes`) is a
 * *further*, separate lazy chunk of its own - see the class doc on
 * `-code-snippet/languages.ts` for why this port uses the real
 * `@codemirror/language-data` (whose own `LanguageDescription.load()`
 * bodies already do their own per-language `import()`) instead of
 * vendoring upstream's ~1,250-line forked copy.
 *
 * **Scope cuts from upstream, all deliberate:**
 * - **`@code` is the sole content source.** Upstream also accepts plain
 *   light-DOM/slotted text for backward compatibility with a pre-`code`-
 *   property era of the widget, watched via a `StreamingManager`
 *   (`MutationObserver` + `<slot>` machinery) so a `<cds-aichat-code-snippet>`
 *   streaming raw text nodes into its light DOM stays in sync. Nothing in a
 *   Glimmer template can "stream text nodes into a component's DOM" the way
 *   raw custom-element HTML usage could - a consumer just reassigns a
 *   tracked `@code` string each token, which is what `@code` is for. Ported
 *   `createContentSync`'s throttled diff-apply (append-only/prefix-shrink
 *   fast paths, full replace otherwise) so that streaming still updates the
 *   live doc incrementally instead of resetting scroll/selection every
 *   token; dropped `StreamingManager`/`adoptLightDomCode`/`copyText`
 *   entirely (`copyText` only ever applied when slotted content was empty
 *   in upstream's own `_slottedContent || copyText` fallback - with `@code`
 *   the sole source there is no scenario where it would ever be consulted,
 *   so it would be dead surface here).
 * - **No `focusEditor()`/`@onReady` imperative API and no
 *   `code-snippet-render-end` event.** Both exist upstream for the message
 *   list around it, which follows the scroll itself here (`MessagesShell`).
 * - **Modern Clipboard API + a `document.execCommand('copy')` fallback**,
 *   matching upstream, through the addon's shared `writeToClipboard`
 *   (`utils/clipboard.ts`), which also falls back when the API rejects.
 * - **`wrap-text` (a `:host([wrap-text])` rule in upstream's own SCSS) has
 *   no backing property anywhere in upstream's own `code-snippet.ts`
 *   either** - a pre-existing dead CSS hook, not something this port
 *   dropped. Not reproduced.
 *
 * Container CSS custom properties (`--cds-snippet-max-height`/`-min-height`)
 * are set with the `{{style}}` modifier rather than upstream's
 * dynamic-stylesheet helper, for the same reason as the copy fallback above.
 */
export default class CodeSnippet extends Component<CodeSnippetSignature> {
  defaultText = textDefaults(this, 'ai-chat.code-snippet', {
    'aria-label-editable': 'Code editor',
    'aria-label-read-only': 'Code snippet',
    'copy-button-tooltip-content': 'Copy to clipboard',
    feedback: 'Copied!',
    'fold-collapse-label': 'Collapse code block',
    'fold-expand-label': 'Expand code block',
    'folded-code': 'folded code',
    'folded-lines': 'Folded lines',
    'selection-deleted': 'Selection deleted',
    'show-less-text': 'Show less',
    'show-more-text': 'Show more',
    'to-line': 'to',
    unfold: 'unfold',
    'unfolded-lines': 'Unfolded lines',
  });

  lineText = textDefaults<'get-line-count-text', { count: number }>(
    this,
    'ai-chat.code-snippet',
    (_, { count }) => `${count} lines`,
  );

  @tracked private detectedLanguage: string | null = null;
  @tracked private languageLabelLocked = false;
  @tracked private lineCount: number | null = null;
  @tracked private isEditorLoading = true;
  @tracked private expandedCode = false;
  @tracked private shouldShowMoreLessButton = false;

  private container: HTMLElement | null = null;
  private editorContainer: HTMLElement | null = null;
  private editorView: EditorView | undefined;
  private contentSync: ContentSyncHandle | undefined;
  private languageController: LanguageController | null = null;
  private codemirrorRuntime: CodeMirrorRuntimeModule | null = null;
  private codemirrorRuntimePromise: Promise<CodeMirrorRuntimeModule> | null =
    null;
  private languageCompartment: Compartment | null = null;
  private readOnlyCompartment: Compartment | null = null;
  private wrapCompartment: Compartment | null = null;
  private contentAttributesCompartment: Compartment | null = null;
  private textCompartment: Compartment | null = null;
  /** The text the editor has now. */
  private shownText: EditorText | null = null;
  private isCreatingEditor = false;
  // What `mountEditor` last built the editor with, and the last `@code` it got.
  #builtWith?: string;
  #appliedCode?: string;
  #languageRequest = 0;
  private fontSettleScheduled = false;
  private readonly rowHeightInPixels = 16;

  constructor(owner: Owner, args: CodeSnippetSignature['Args']) {
    super(owner, args);
  }

  private get code(): string {
    return this.args.code ?? '';
  }

  private get maxCollapsedNumberOfRows(): number {
    return this.args.maxCollapsedNumberOfRows ?? 15;
  }

  private get maxExpandedNumberOfRows(): number {
    return this.args.maxExpandedNumberOfRows ?? 0;
  }

  private get minCollapsedNumberOfRows(): number {
    return this.args.minCollapsedNumberOfRows ?? 3;
  }

  private get minExpandedNumberOfRows(): number {
    return this.args.minExpandedNumberOfRows ?? 16;
  }

  get isFillMode(): boolean {
    return (
      this.maxCollapsedNumberOfRows === 0 && this.maxExpandedNumberOfRows === 0
    );
  }

  get containerStyles() {
    return buildContainerStyles({
      expanded: this.expandedCode,
      maxCollapsed: this.maxCollapsedNumberOfRows,
      maxExpanded: this.maxExpandedNumberOfRows,
      minCollapsed: this.minCollapsedNumberOfRows,
      minExpanded: this.minExpandedNumberOfRows,
      rowHeight: this.rowHeightInPixels,
    });
  }

  get ariaLabelEditable(): string {
    return (
      this.args.ariaLabelEditable ?? this.defaultText('aria-label-editable')
    );
  }

  get ariaLabelReadOnly(): string {
    return (
      this.args.ariaLabelReadOnly ?? this.defaultText('aria-label-read-only')
    );
  }

  private get ariaLabel(): string {
    const language = this.detectedLanguage;
    const label = this.args.editable
      ? this.ariaLabelEditable
      : this.ariaLabelReadOnly;

    return language ? label.replace('{language}', language) : label;
  }

  @cached
  get editorText(): EditorText {
    return {
      foldCollapseLabel:
        this.args.foldCollapseLabel ?? this.defaultText('fold-collapse-label'),
      foldExpandLabel:
        this.args.foldExpandLabel ?? this.defaultText('fold-expand-label'),
      phrases: {
        'folded code': this.defaultText('folded-code'),
        'Folded lines': this.defaultText('folded-lines'),
        'Selection deleted': this.defaultText('selection-deleted'),
        to: this.defaultText('to-line'),
        unfold: this.defaultText('unfold'),
        'Unfolded lines': this.defaultText('unfolded-lines'),
      },
    };
  }

  get showLanguageLabel(): boolean {
    return (
      !!this.detectedLanguage &&
      this.languageLabelLocked &&
      (!!this.args.detectLanguage || !!this.args.language)
    );
  }

  get lineCountText(): string {
    const count = this.lineCount ?? 0;

    return (
      this.args.getLineCountText?.({ count }) ??
      this.lineText('get-line-count-text', { count })
    );
  }

  get expandButtonText(): string {
    return this.expandedCode
      ? (this.args.showLessText ?? this.defaultText('show-less-text'))
      : (this.args.showMoreText ?? this.defaultText('show-more-text'));
  }

  get toolbarActions(): ToolbarAction[] {
    const extra = this.args.actions ?? [];

    if (this.args.hideCopyButton) {
      return extra;
    }

    return [
      {
        text:
          this.args.copyButtonTooltipContent ??
          this.defaultText('copy-button-tooltip-content'),
        icon: Copy,
        feedback: this.args.feedback ?? this.defaultText('feedback'),
        feedbackTimeout: this.args.feedbackTimeout ?? 2000,
        onClick: () => void this.handleCopyClick(),
      },
      ...extra,
    ];
  }

  private async handleCopyClick() {
    try {
      await writeToClipboard(this.code);
    } catch (error) {
      console.error('Failed to copy text:', error);
    }
  }

  toggleExpanded = () => {
    this.expandedCode = !this.expandedCode;
  };

  private applyLanguageState(update: LanguageStateUpdate) {
    if ('detectedLanguage' in update) {
      this.detectedLanguage = update.detectedLanguage ?? null;
    }

    if (update.lockLabel !== undefined) {
      this.languageLabelLocked = update.lockLabel;
    }
  }

  private async ensureCodeMirrorRuntime(): Promise<boolean> {
    if (this.codemirrorRuntime && this.languageController) {
      return true;
    }

    if (!this.codemirrorRuntimePromise) {
      this.isEditorLoading = true;
      this.codemirrorRuntimePromise = loadCodeMirrorRuntime();
    }

    try {
      const runtime = await this.codemirrorRuntimePromise;

      if (!this.codemirrorRuntime) {
        this.codemirrorRuntime = runtime;
        this.languageCompartment = new runtime.Compartment();
        this.readOnlyCompartment = new runtime.Compartment();
        this.wrapCompartment = new runtime.Compartment();
        this.contentAttributesCompartment = new runtime.Compartment();
        this.textCompartment = new runtime.Compartment();
        this.languageController = new runtime.LanguageController({
          getLanguageAttribute: () => this.args.language ?? '',
          getContent: () => this.code,
          isHighlightEnabled: () => !!this.args.highlight,
          getEditorView: () => this.editorView,
          getLanguageCompartment: () => {
            if (!this.languageCompartment) {
              this.languageCompartment = new runtime.Compartment();
            }

            return this.languageCompartment;
          },
          isLanguageLabelLocked: () => this.languageLabelLocked,
          getDefaultLanguage: () => this.args.defaultLanguage ?? 'javascript',
          getDetectedLanguage: () => this.detectedLanguage,
          updateState: (update) => this.applyLanguageState(update),
        });
      }

      return true;
    } catch (error) {
      console.error('Failed to load CodeMirror runtime', error);
      this.isEditorLoading = false;
      this.codemirrorRuntimePromise = null;

      return false;
    }
  }

  private destroyEditor() {
    if (this.editorView) {
      this.editorView.destroy();
      this.editorView = undefined;
    }

    this.languageController?.reset();
  }

  private checkShowMoreButton() {
    const { shouldShowButton, shouldCollapse } = evaluateShowMoreButton({
      container: this.container,
      rowHeight: this.rowHeightInPixels,
      expanded: this.expandedCode,
      maxCollapsed: this.maxCollapsedNumberOfRows,
      maxExpanded: this.maxExpandedNumberOfRows,
      minExpanded: this.minExpandedNumberOfRows,
    });

    if (this.shouldShowMoreLessButton !== shouldShowButton) {
      this.shouldShowMoreLessButton = shouldShowButton;
    }

    if (shouldCollapse) {
      this.expandedCode = false;
    }
  }

  private scheduleFontSettle() {
    if (this.fontSettleScheduled || !document.fonts) {
      return;
    }

    this.fontSettleScheduled = true;
    void document.fonts.ready.then(() => {
      if (!this.editorView) {
        return;
      }

      this.checkShowMoreButton();
    });
  }

  private async createEditor() {
    const container = this.editorContainer;
    const runtime = this.codemirrorRuntime;
    const languageController = this.languageController;
    const languageCompartment = this.languageCompartment;
    const readOnlyCompartment = this.readOnlyCompartment;
    const wrapCompartment = this.wrapCompartment;
    const contentAttributesCompartment = this.contentAttributesCompartment;
    const textCompartment = this.textCompartment;

    if (
      !container ||
      !runtime ||
      !languageController ||
      !languageCompartment ||
      !readOnlyCompartment ||
      !wrapCompartment ||
      !contentAttributesCompartment ||
      !textCompartment
    ) {
      return;
    }

    this.isEditorLoading = true;

    let language: string | undefined;
    let highlight: boolean | undefined;
    let languageSupport;

    // `syncLanguage` has no editor to update yet, so resolve until current.
    do {
      ({ language, highlight } = this.args);
      languageSupport = await languageController.resolveLanguageSupport();
    } while (
      language !== this.args.language ||
      highlight !== this.args.highlight
    );

    // Removed while loading: nothing would destroy the view.
    if (!this.container) {
      return;
    }

    try {
      container.replaceChildren();
      this.shownText = this.editorText;
      this.#appliedCode = this.code;
      this.editorView = runtime.createEditorView({
        container,
        doc: this.#appliedCode,
        languageSupport,
        languageCompartment,
        readOnlyCompartment,
        wrapCompartment,
        contentAttributesCompartment,
        editable: !!this.args.editable,
        disabled: !!this.args.disabled,
        ariaLabel: this.ariaLabel,
        detectedLanguage: this.detectedLanguage,
        onDocChanged: ({ content, lineCount }) => {
          this.lineCount = lineCount;
          this.args.onChange?.(content);

          if (this.args.editable) {
            languageController.detectLanguageForEditable(content);
          }
        },
        setupOptions: {
          text: this.shownText,
          textCompartment,
          hideLineNumbers: !!this.args.hideLineNumbers,
          hideFold: !!this.args.hideFold,
        },
      });
    } finally {
      this.isEditorLoading = false;
    }

    this.lineCount = this.editorView.state.doc.lines;

    requestAnimationFrame(() => {
      this.checkShowMoreButton();
    });

    // IBM Plex Mono is a web font that can arrive after first paint and
    // reflow the code, changing height - re-measure once fonts are ready.
    this.scheduleFontSettle();

    languageController.handleStreamingLanguageDetection();
  }

  private async recreateEditor() {
    const ready = await this.ensureCodeMirrorRuntime();

    if (!ready || !this.codemirrorRuntime || !this.languageController) {
      return;
    }

    if (this.isCreatingEditor) {
      return;
    }

    this.isCreatingEditor = true;

    try {
      this.destroyEditor();
      await this.createEditor();
    } finally {
      this.isCreatingEditor = false;
    }
  }

  /**
   * Owns the outer container: setup that must happen exactly once
   * (observing its size, kicking off the CodeMirror runtime load) and final
   * teardown. Deliberately separate from `mountEditor` below (which reacts
   * to structural arg changes and tears down/rebuilds *just* the editor
   * view on every one of those) - mirrors `PromptLine`'s `mountSurface` vs.
   * `watchRich`/`watchExtensions`/`syncArgs` split for the same reason: a
   * modifier with reactive args re-runs its own returned teardown on every
   * reactive re-invocation, not just final removal, so one-shot setup has
   * to live in a modifier with no reactive args of its own.
   */
  mountContainer = modifier<{ Element: HTMLDivElement }>((element) => {
    this.container = element;
    const stopObserving = observeResize(element, () =>
      this.checkShowMoreButton(),
    );

    void this.ensureCodeMirrorRuntime();

    return () => {
      stopObserving();
      this.contentSync?.cancel();
      this.languageController?.dispose();
      this.destroyEditor();
      this.container = null;
    };
  });

  /**
   * Full recreate on structural changes, mirroring upstream's `updateEditor`
   * `needsRecreate` branch (`!editorView || editable/hideLineNumbers/hideFold
   * changed`). Fires on install too (a positional-arg modifier always runs
   * its body for the initial render), which is exactly what creates the
   * *first* editor once the CodeMirror runtime resolves - `recreateEditor`
   * itself awaits readiness and no-ops until then.
   */
  mountEditor = modifier<{
    Element: HTMLDivElement;
    Args: {
      Positional: [
        boolean | undefined,
        boolean | undefined,
        boolean | undefined,
      ];
    };
  }>((element, [editable, hideLineNumbers, hideFold]) => {
    this.editorContainer = element;

    // It re-runs for a value set again too, which mustn't lose what was typed.
    const builtWith = [!!editable, !!hideLineNumbers, !!hideFold].join();

    if (builtWith === this.#builtWith) {
      return;
    }

    this.#builtWith = builtWith;
    void waitForPromise(this.recreateEditor());
  });

  /** In-place diff-apply of `@code`, throttled - never a full recreate. */
  syncContent = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [string] };
  }>((_element, [code]) => {
    void (async () => {
      const ready = await this.ensureCodeMirrorRuntime();

      if (
        !ready ||
        !this.editorView ||
        !this.codemirrorRuntime ||
        !this.languageController ||
        // The same `@code` again mustn't replace what was typed.
        code === this.#appliedCode
      ) {
        return;
      }

      this.#appliedCode = code;

      const { createContentSync } = this.codemirrorRuntime;
      const languageController = this.languageController;

      if (!this.contentSync) {
        this.contentSync = createContentSync({
          getEditorView: () => this.editorView,
          onAfterApply: () => {
            if (this.editorView) {
              this.lineCount = this.editorView.state.doc.lines;
            }

            this.checkShowMoreButton();
          },
        });
      }

      this.contentSync.update(code);
      languageController.handleStreamingLanguageDetection();
    })();
  });

  /** In-place language-support swap on `@language`/`@highlight` changes. */
  syncLanguage = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [string | undefined, boolean | undefined] };
  }>((_element, [language, highlight]) => {
    // Destructuring the args re-runs the modifier when they change; the
    // body reads them after an await, which doesn't track them.
    void [language, highlight];

    // Grammars load in any order, and only the latest applies.
    const request = ++this.#languageRequest;

    void (async () => {
      const ready = await this.ensureCodeMirrorRuntime();

      if (
        !ready ||
        !this.editorView ||
        !this.codemirrorRuntime ||
        !this.languageController ||
        !this.languageCompartment
      ) {
        return;
      }

      const languageSupport =
        await this.languageController.resolveLanguageSupport();

      if (request !== this.#languageRequest) {
        return;
      }

      this.codemirrorRuntime.applyLanguageSupport(
        this.editorView,
        this.languageCompartment,
        languageSupport,
      );
    })();
  });

  /** In-place readonly-configuration swap on `@disabled` changes. */
  syncDisabled = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [boolean | undefined] };
  }>((_element, [disabled]) => {
    void (async () => {
      const ready = await this.ensureCodeMirrorRuntime();

      if (
        !ready ||
        !this.editorView ||
        !this.codemirrorRuntime ||
        !this.readOnlyCompartment
      ) {
        return;
      }

      this.codemirrorRuntime.updateReadOnlyConfiguration(
        this.editorView,
        this.readOnlyCompartment,
        { editable: !!this.args.editable, disabled: !!disabled },
      );
    })();
  });

  /**
   * In-place swap of the editor content's `aria-label`, keyed on everything
   * `ariaLabel` (above) reads, so it fires whenever the label could have
   * changed.
   */
  syncAriaAttrs = modifier<{
    Element: HTMLDivElement;
    Args: {
      Positional: [string | null, boolean | undefined, string, string];
    };
  }>((_element, [detectedLanguage, editable, readOnlyLabel, editableLabel]) => {
    // Destructuring the args re-runs the modifier when they change; the
    // body reads them after an await, which doesn't track them.
    void [detectedLanguage, editable, readOnlyLabel, editableLabel];

    void (async () => {
      const ready = await this.ensureCodeMirrorRuntime();

      if (
        !ready ||
        !this.editorView ||
        !this.codemirrorRuntime ||
        !this.contentAttributesCompartment
      ) {
        return;
      }

      this.codemirrorRuntime.updateContentAttributes(
        this.editorView,
        this.contentAttributesCompartment,
        this.ariaLabel,
      );
    })();
  });

  /** In-place swap of the editor's text, as when the app's language changes. */
  syncText = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [EditorText] };
  }>((_element, [text]) => {
    void (async () => {
      const ready = await this.ensureCodeMirrorRuntime();

      if (
        !ready ||
        !this.editorView ||
        !this.codemirrorRuntime ||
        !this.textCompartment ||
        this.shownText === text
      ) {
        return;
      }

      this.shownText = text;
      this.codemirrorRuntime.updateText(
        this.editorView,
        this.textCompartment,
        text,
        { hideFold: !!this.args.hideFold },
      );
    })();
  });

  <template>
    <div
      class="cds-aichat-code-snippet
        {{if this.isFillMode 'cds-aichat-code-snippet--fill-mode'}}
        {{if @disabled 'cds-aichat-code-snippet--disabled'}}"
      ...attributes
    >
      <div class="cds-aichat-snippet">
        {{#unless @hideHeader}}
          <AiChatToolbar
            class="cds-aichat-snippet__header"
            @actions={{this.toolbarActions}}
            @overflow={{@overflow}}
          >
            <:title>
              <div class="cds-aichat-snippet__meta">
                {{#if this.showLanguageLabel}}
                  <div
                    class="cds-aichat-snippet__language"
                  >{{this.detectedLanguage}}</div>
                {{/if}}
                {{#if (and this.showLanguageLabel this.lineCount)}}
                  <div
                    class="cds-aichat-snippet__header-separator"
                  >&mdash;</div>
                {{/if}}
                {{#if this.lineCount}}
                  <div
                    class="cds-aichat-snippet__linecount"
                  >{{this.lineCountText}}</div>
                {{/if}}
              </div>
            </:title>
            <:fixedActions>
              {{~yield to="fixedActions"~}}
            </:fixedActions>
            <:decorator>
              {{~yield to="decorator"~}}
            </:decorator>
          </AiChatToolbar>
        {{/unless}}

        <div
          class="cds-aichat-snippet-container
            {{if
              this.isFillMode
              'cds-aichat-snippet-container--fill-mode'
              (unless
                this.expandedCode 'cds-aichat-snippet-container--collapsed'
              )
            }}"
          {{style this.containerStyles}}
          role={{if @editable "textbox"}}
          {{! Upstream also labels the read-only container (with the whole code),
            but a role-less div can't carry a name; the editor content inside
            is labelled either way. }}
          aria-label={{if @editable this.ariaLabelEditable}}
          aria-readonly={{if @editable "false"}}
          aria-multiline={{if @editable "true"}}
          {{this.mountContainer}}
        >
          <div
            class="cds-aichat-code-editor"
            {{this.mountEditor @editable @hideLineNumbers @hideFold}}
            {{this.syncContent this.code}}
            {{this.syncLanguage @language @highlight}}
            {{this.syncDisabled @disabled}}
            {{this.syncAriaAttrs
              this.detectedLanguage
              @editable
              this.ariaLabelReadOnly
              this.ariaLabelEditable
            }}
            {{this.syncText this.editorText}}
          ></div>
          {{#if this.isEditorLoading}}
            <div class="cds-aichat-snippet__editor-skeleton" aria-hidden="true">
              <SkeletonText @paragraph={{true}} @lineCount={{4}} />
            </div>
          {{/if}}
        </div>

        {{#if this.shouldShowMoreLessButton}}
          <div class="cds-aichat-snippet__footer">
            <Button
              @kind="ghost"
              @size="sm"
              @disabled={{@disabled}}
              {{on "click" this.toggleExpanded}}
            >
              <span
                class="cds-aichat-snippet-btn--text"
              >{{this.expandButtonText}}</span>
              <ChevronDown
                @size={{16}}
                @svgClass="cds-aichat-snippet__icon cds-aichat-icon-chevron--down {{if
                  this.expandedCode
                  'cds-aichat-icon-chevron--down--expanded'
                }}"
              />
            </Button>
          </div>
        {{/if}}
      </div>
    </div>
  </template>
}
