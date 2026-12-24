/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { Editor, Extension, JSONContent } from '@tiptap/core';
import type { FocusOrigin } from './focus-origin.ts';
import type { TokenHosts } from './tiptap/token-hosts.ts';
import type { SuggestionItem } from './tiptap/types.ts';

/**
 * Common shape both editing surfaces (`TextareaController` and the
 * dynamically-imported `RichController`) implement, mirroring
 * `@carbon/ai-chat-components`' own `TextareaController`/`RichController`
 * pair. `PromptLine` talks to whichever one is currently mounted through
 * this interface so the swap between them is a plain object reassignment.
 *
 * `import type` only — referencing `Extension`/`Editor` here doesn't pull a
 * real `@tiptap/core` import into this (eagerly-loaded) file.
 */
export interface EditingSurfaceInit {
  content: string | JSONContent;
  placeholder: string;
  disabled: boolean;
  ariaLabel?: string;
  testId?: string;
  /** Ignored by `TextareaController`; installed by `RichController` only. */
  extensions: Extension[];
  focusOrigin: FocusOrigin;
  /** Where the editor lists its chips. Ignored by `TextareaController`. */
  tokenHosts: TokenHosts;
  /** `byUser` is `false` for a change made through the `PromptLineApi`. */
  onChange: (value: string, document: JSONContent, byUser: boolean) => void;
  onSendIntent: () => void;
}

export interface EditingSurfaceController {
  mount(host: HTMLElement, init: EditingSurfaceInit): void;
  destroy(): void;
  getValue(): string;
  /** Controlled `@content` sync — must not itself invoke `onChange`. */
  setContent(content: string | JSONContent): void;
  insertContent(content: string | JSONContent, opts?: { at?: number }): void;
  clearContent(): void;
  getEditor(): Editor | null;
  /** `synchronous` focuses now rather than on a queue; for a focus restored after a disable. */
  focus(synchronous?: boolean): void;
  blur(): void;
  hasFocus(): boolean;
  getSelection(): { from: number; to: number };
  setTextSelection(pos: number | { from: number; to: number }): void;
  selectAll(): void;
  setEditable(editable: boolean): void;
  setPlaceholder(placeholder: string): void;
  setAriaLabel(ariaLabel?: string): void;
  setTestId(testId?: string): void;
  setExtensions(extensions: Extension[]): void;
  /**
   * Reports whether an IME composition is in flight, so a controller can
   * withhold a destructive rebuild (`RichController`'s `recreateEditor`)
   * until it ends rather than stranding the IME's candidate text.
   * `TextareaController` never rebuilds, so it's a no-op there.
   */
  setComposing(composing: boolean): void;
  /** Drops the undo history, keeping the content and focus. A no-op for a textarea, which keeps the browser's own stack. */
  resetHistory(): void;
  undo(): boolean;
  redo(): boolean;
  /**
   * Completes the active mention/command/autocomplete trigger with `item`
   * (see `ai-chat/-prompt-line/tiptap/active-suggestion.ts`). A no-op in
   * `TextareaController` — the mention/autocomplete extensions this drives
   * only ever install in rich mode.
   */
  selectSuggestion(item: SuggestionItem): boolean;
  /** Closes the active trigger without selecting. A no-op in `TextareaController`. */
  dismissSuggestion(): boolean;
}
