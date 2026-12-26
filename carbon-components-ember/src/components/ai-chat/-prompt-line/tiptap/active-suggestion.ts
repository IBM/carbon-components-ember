/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { exitSuggestion } from '@tiptap/suggestion';

import type { Editor } from '@tiptap/core';
import type { PluginKey } from '@tiptap/pm/state';
import type { SuggestionItem } from './types.ts';

/**
 * New in this port — no upstream equivalent. `@tiptap/suggestion` hands
 * `props.command`, the only way to complete a suggestion, to each factory's
 * `render()` closure. It's stashed here by editor, with the plugin's
 * `pluginKey`, which `exitSuggestion` needs to close the right trigger, so
 * `PromptLine.selectSuggestion()`/`dismissSuggestion()` reach whichever
 * trigger is active without `PromptLineAutocomplete` or a host touching
 * Tiptap internals.
 */
interface ActiveSuggestion {
  command: (item: SuggestionItem) => void;
  pluginKey: PluginKey;
  /** Whether a send has to wait for it, so a half-typed query isn't sent. */
  holdsSend: boolean;
}

const activeByEditor = new WeakMap<Editor, ActiveSuggestion>();

export function registerSuggestionCommand(
  editor: Editor,
  pluginKey: PluginKey,
  command: (item: SuggestionItem) => void,
  { holdsSend = true }: { holdsSend?: boolean } = {},
): void {
  activeByEditor.set(editor, { command, pluginKey, holdsSend });
}

/** No-ops unless `pluginKey` is still the one currently registered — avoids one trigger's `onExit` clobbering another's just-started state. */
export function unregisterSuggestionCommand(
  editor: Editor,
  pluginKey: PluginKey,
): void {
  if (activeByEditor.get(editor)?.pluginKey === pluginKey) {
    activeByEditor.delete(editor);
  }
}

export function hasSendHoldingSuggestion(editor: Editor): boolean {
  return activeByEditor.get(editor)?.holdsSend ?? false;
}

/** Completes the active mention/command/autocomplete trigger with `item`. Returns `false` if none is active. */
export function selectActiveSuggestion(
  editor: Editor,
  item: SuggestionItem,
): boolean {
  const active = activeByEditor.get(editor);

  if (!active) {
    return false;
  }

  active.command(item);

  return true;
}

/**
 * Closes the active trigger without selecting, via `@tiptap/suggestion`'s
 * own `exitSuggestion` (a metadata-only transaction — doesn't touch the
 * document, so it can't cause a mapping error). Returns `false` if none is
 * active.
 */
export function dismissActiveSuggestion(editor: Editor): boolean {
  const active = activeByEditor.get(editor);

  if (!active) {
    return false;
  }

  exitSuggestion(editor.view, active.pluginKey);

  return true;
}
