/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

/**
 * Ported verbatim from `@carbon/ai-chat-components`'
 * `code-snippet/src/codemirror/base-setup.ts`.
 *
 * Minimal editor affordances for snippets:
 *  - keep the layout oriented (gutters, folding)
 *  - preserve indentation and basic syntax cues
 *  - avoid heavier behaviors like search, autocomplete, multi-caret history
 *
 * `hideLineNumbers` drops the line-number gutter and `hideFold` drops the
 * folding affordances (gutter, marker key handler, and fold keymap) so callers
 * can render a leaner surface for short, static snippets.
 *
 * Unlike upstream's, its text is in a compartment of its own, so it can
 * change with the app's language, and CodeMirror's phrases are translated.
 * There is no `lintKeymap` either: with no linter, its shortcut opens an empty
 * panel.
 */
import { EditorState } from '@codemirror/state';
import { lineNumbers, drawSelection, keymap } from '@codemirror/view';
import {
  foldGutter,
  indentOnInput,
  syntaxHighlighting,
  defaultHighlightStyle,
  foldKeymap,
} from '@codemirror/language';
import { defaultKeymap } from '@codemirror/commands';
import { closeBrackets, closeBracketsKeymap } from '@codemirror/autocomplete';
import {
  createCarbonFoldMarker,
  carbonFoldMarkerKeyHandler,
} from './marker-utils.ts';
import { createCarbonHighlightStyle } from './theme.ts';
import { createDiffDecorator } from './diff-decorator.ts';

import type { Compartment, Extension } from '@codemirror/state';

/** The text CodeMirror shows, or announces to screen readers. */
export interface EditorText {
  foldCollapseLabel: string;
  foldExpandLabel: string;
  /** CodeMirror's own text, by its English. */
  phrases: Record<string, string>;
}

export interface BaseCodeMirrorSetupOptions {
  text: EditorText;
  textCompartment: Compartment;
  enableDiffDecorator?: boolean;
  hideLineNumbers?: boolean;
  hideFold?: boolean;
}

/** The extensions with text: CodeMirror's phrases and the fold gutter. */
export function editorText(
  { foldCollapseLabel, foldExpandLabel, phrases }: EditorText,
  hideFold: boolean,
): Extension {
  return [
    EditorState.phrases.of(phrases),
    ...(hideFold
      ? []
      : [
          foldGutter({
            markerDOM: createCarbonFoldMarker({
              collapseLabel: foldCollapseLabel,
              expandLabel: foldExpandLabel,
            }),
          }),
        ]),
  ];
}

export function baseCodeMirrorSetup(
  options: BaseCodeMirrorSetupOptions,
): Extension {
  const {
    text,
    textCompartment,
    enableDiffDecorator = false,
    hideLineNumbers = false,
    hideFold = false,
  } = options;

  return [
    // Line number column for navigation and copy context
    ...(hideLineNumbers ? [] : [lineNumbers()]),
    // Folding affordances: keyboard handler + Carbon chevron gutter. Dropped
    // together when folding is hidden so no open/close control survives.
    ...(hideFold ? [] : [carbonFoldMarkerKeyHandler()]),
    textCompartment.of(editorText(text, hideFold)),
    // Selection rendering that respects multiple carets
    drawSelection(),
    // Maintain indentation on new lines
    indentOnInput(),
    // Fallback syntax highlight style when no language-specific theme exists
    syntaxHighlighting(defaultHighlightStyle, { fallback: true }),
    // Add in Carbon theme
    createCarbonHighlightStyle(),
    // Auto-insert closing brackets and quotes
    closeBrackets(),
    // Bundle the keymaps we still rely on
    keymap.of([
      ...closeBracketsKeymap,
      ...defaultKeymap,
      ...(hideFold ? [] : foldKeymap),
    ]),
    // Conditionally add diff line decorator for diff language
    ...(enableDiffDecorator ? [createDiffDecorator()] : []),
  ];
}
