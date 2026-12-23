/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

/**
 * Ported verbatim from `@carbon/ai-chat-components`'
 * `code-snippet/src/codemirror/editor-manager.ts`.
 */
import { EditorState } from '@codemirror/state';
import { EditorView } from '@codemirror/view';
import { createCarbonTheme, makeScrollerFocusable } from './theme.ts';
import { baseCodeMirrorSetup, editorText } from './base-setup.ts';
import { cspNonce } from '../../../utils/csp-nonce.ts';

import type { Compartment } from '@codemirror/state';
import type { LanguageSupport } from '@codemirror/language';
import type { BaseCodeMirrorSetupOptions, EditorText } from './base-setup.ts';

interface EditorDocChangePayload {
  content: string;
  lineCount: number;
}

interface EditorCreationOptions {
  container: HTMLElement;
  doc: string;
  languageSupport: LanguageSupport | null;
  languageCompartment: Compartment;
  readOnlyCompartment: Compartment;
  wrapCompartment: Compartment;
  contentAttributesCompartment: Compartment;
  editable: boolean;
  disabled: boolean;
  ariaLabel: string;
  detectedLanguage?: string | null;
  onDocChanged?: (payload: EditorDocChangePayload) => void;
  setupOptions: BaseCodeMirrorSetupOptions;
}

const emptyLanguageExtensions: never[] = [];

export function createEditorView({
  container,
  doc,
  languageSupport,
  languageCompartment,
  readOnlyCompartment,
  wrapCompartment,
  contentAttributesCompartment,
  editable,
  disabled,
  ariaLabel,
  detectedLanguage,
  onDocChanged,
  setupOptions,
}: EditorCreationOptions): EditorView {
  const languageExtensions = languageSupport
    ? [languageSupport]
    : emptyLanguageExtensions;

  const readOnlyExtensions = [
    EditorState.readOnly.of(!editable || disabled),
    EditorView.editable.of(editable && !disabled),
  ];

  const contentAttributesExtensions = EditorView.contentAttributes.of({
    'aria-label': ariaLabel,
  });

  const wrapTheme = createCarbonTheme();

  // Enable diff decorator only for diff language
  const isDiffLanguage = detectedLanguage === 'diff';

  // CodeMirror injects its styles as <style> elements, which need the nonce.
  const nonce = cspNonce();

  const state = EditorState.create({
    doc,
    extensions: [
      baseCodeMirrorSetup({
        ...setupOptions,
        enableDiffDecorator: isDiffLanguage,
      }),
      languageCompartment.of(languageExtensions),
      readOnlyCompartment.of(readOnlyExtensions),
      wrapCompartment.of(wrapTheme),
      contentAttributesCompartment.of(contentAttributesExtensions),
      makeScrollerFocusable(),
      nonce ? EditorView.cspNonce.of(nonce) : [],
      EditorView.updateListener.of((update) => {
        if (update.docChanged && onDocChanged) {
          onDocChanged({
            content: update.state.doc.toString(),
            lineCount: update.state.doc.lines,
          });
        }
      }),
    ],
  });

  return new EditorView({
    state,
    parent: container,
  });
}

export function applyLanguageSupport(
  view: EditorView | undefined,
  languageCompartment: Compartment,
  support: LanguageSupport | null,
) {
  if (!view) {
    return;
  }

  const extensions = support ? [support] : emptyLanguageExtensions;

  view.dispatch({
    effects: languageCompartment.reconfigure(extensions),
  });
}

export function updateReadOnlyConfiguration(
  view: EditorView | undefined,
  readOnlyCompartment: Compartment,
  { editable, disabled }: { editable: boolean; disabled: boolean },
) {
  if (!view) {
    return;
  }

  view.dispatch({
    effects: readOnlyCompartment.reconfigure([
      EditorState.readOnly.of(!editable || disabled),
      EditorView.editable.of(editable && !disabled),
    ]),
  });
}

export function updateText(
  view: EditorView | undefined,
  textCompartment: Compartment,
  text: EditorText,
  { hideFold }: { hideFold: boolean },
) {
  view?.dispatch({
    effects: textCompartment.reconfigure(editorText(text, hideFold)),
  });
}

export function updateContentAttributes(
  view: EditorView | undefined,
  contentAttributesCompartment: Compartment,
  ariaLabel: string,
) {
  if (!view) {
    return;
  }

  view.dispatch({
    effects: contentAttributesCompartment.reconfigure(
      EditorView.contentAttributes.of({
        'aria-label': ariaLabel,
      }),
    ),
  });
}
