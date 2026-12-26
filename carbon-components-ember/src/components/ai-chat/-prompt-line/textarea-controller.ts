/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { textToDoc, toText } from './text-utils.ts';

import type { Editor, JSONContent } from '@tiptap/core';
import type {
  EditingSurfaceController,
  EditingSurfaceInit,
} from './controller.ts';

/**
 * `<textarea>`-backed controller, ported from `@carbon/ai-chat-components`'
 * `TextareaController` (`prompt-line-controller.ts`) — Tiptap-free, so this
 * file (and everything it imports) is safe to import eagerly. Auto-grows via
 * a hidden mirror capped at the same block size the rich contenteditable
 * uses (`prompt-line.scss`'s `157px`), so the textarea→rich swap is
 * imperceptible. Enter-to-send matches the rich editor's keymap: plain Enter
 * sends on a non-empty field, Mod-Enter always sends, Shift-Enter inserts a
 * newline.
 */
export class TextareaController implements EditingSurfaceController {
  private wrap: HTMLDivElement | null = null;
  private textarea: HTMLTextAreaElement | null = null;
  private mirror: HTMLDivElement | null = null;
  private onChange: EditingSurfaceInit['onChange'] = () => {};
  private onSendIntent: () => void = () => {};

  private handleInput = () => {
    this.syncMirror();
    this.reportChange(true);
  };

  private handleKeydown = (event: KeyboardEvent) => {
    // Safari's keydown after compositionend has only the key code.
    if (event.isComposing || event.keyCode === 229) {
      return;
    }

    if (event.key === 'Enter' && !event.shiftKey) {
      const isModEnter = event.metaKey || event.ctrlKey;

      if (isModEnter || this.getValue() !== '') {
        event.preventDefault();
        this.onSendIntent();
      }

      return;
    }
  };

  private reportChange(byUser: boolean) {
    const value = this.getValue();

    this.onChange(value, textToDoc(value), byUser);
  }

  mount(host: HTMLElement, init: EditingSurfaceInit) {
    this.onChange = init.onChange;
    this.onSendIntent = init.onSendIntent;

    const wrap = document.createElement('div');

    wrap.className = 'cds-aichat-prompt-line__grow';

    const textarea = document.createElement('textarea');

    textarea.className = 'cds-aichat-prompt-line__field';
    textarea.rows = 1;
    textarea.name = 'message';
    textarea.spellcheck = true;
    textarea.placeholder = init.placeholder;
    textarea.value = toText(init.content);
    textarea.disabled = init.disabled;

    if (init.ariaLabel) {
      textarea.setAttribute('aria-label', init.ariaLabel);
    }

    if (init.testId) {
      textarea.setAttribute('data-testid', init.testId);
    }

    const mirror = document.createElement('div');

    mirror.className = 'cds-aichat-prompt-line__mirror';
    mirror.setAttribute('aria-hidden', 'true');

    wrap.appendChild(textarea);
    wrap.appendChild(mirror);
    host.appendChild(wrap);

    this.wrap = wrap;
    this.textarea = textarea;
    this.mirror = mirror;

    textarea.addEventListener('input', this.handleInput);
    textarea.addEventListener('keydown', this.handleKeydown);

    this.syncMirror();
  }

  destroy() {
    const textarea = this.textarea;

    textarea?.removeEventListener('input', this.handleInput);
    textarea?.removeEventListener('keydown', this.handleKeydown);
    this.wrap?.remove();
    this.wrap = null;
    this.textarea = null;
    this.mirror = null;
  }

  getValue(): string {
    return this.textarea?.value ?? '';
  }

  setContent(content: string | JSONContent) {
    const value = toText(content);

    if (!this.textarea || this.textarea.value === value) {
      return;
    }

    this.textarea.value = value;
    this.syncMirror();
  }

  insertContent(content: string | JSONContent, opts: { at?: number } = {}) {
    const ta = this.textarea;

    if (!ta) {
      return;
    }

    const text = toText(content);
    const value = ta.value;
    const at =
      typeof opts.at === 'number'
        ? Math.max(0, Math.min(opts.at, value.length))
        : (ta.selectionStart ?? value.length);
    const end = typeof opts.at === 'number' ? at : (ta.selectionEnd ?? at);
    const nextValue = value.slice(0, at) + text + value.slice(end);
    const caret = at + text.length;

    ta.value = nextValue;
    this.syncMirror();
    ta.setSelectionRange(caret, caret);
    this.reportChange(false);
  }

  clearContent() {
    if (!this.textarea) {
      return;
    }

    this.textarea.value = '';
    this.syncMirror();
    this.reportChange(false);
  }

  getEditor(): Editor | null {
    return null;
  }

  focus() {
    this.textarea?.focus();
  }

  blur() {
    this.textarea?.blur();
  }

  hasFocus(): boolean {
    const ta = this.textarea;

    if (!ta) {
      return false;
    }

    const root = ta.getRootNode() as Document | ShadowRoot;

    return root.activeElement === ta;
  }

  getSelection() {
    const ta = this.textarea;

    return { from: ta?.selectionStart ?? 0, to: ta?.selectionEnd ?? 0 };
  }

  setTextSelection(pos: number | { from: number; to: number }) {
    const ta = this.textarea;

    if (!ta) {
      return;
    }

    const len = ta.value.length;

    if (typeof pos === 'number') {
      const p = Math.max(0, Math.min(pos, len));

      ta.setSelectionRange(p, p);

      return;
    }

    ta.setSelectionRange(
      Math.max(0, Math.min(pos.from, len)),
      Math.max(0, Math.min(pos.to, len)),
    );
  }

  selectAll() {
    this.textarea?.select();
  }

  setEditable(editable: boolean) {
    const textarea = this.textarea;

    if (!textarea) {
      return;
    }

    // A disabled textarea can't hold focus.
    if (!editable && this.hasFocus()) {
      textarea.blur();
    }

    textarea.disabled = !editable;
  }

  setPlaceholder(placeholder: string) {
    if (this.textarea) {
      this.textarea.placeholder = placeholder;
    }
  }

  setAriaLabel(ariaLabel?: string) {
    if (!this.textarea) {
      return;
    }

    if (ariaLabel) {
      this.textarea.setAttribute('aria-label', ariaLabel);
    } else {
      this.textarea.removeAttribute('aria-label');
    }
  }

  setTestId(testId?: string) {
    if (!this.textarea) {
      return;
    }

    if (testId) {
      this.textarea.setAttribute('data-testid', testId);
    } else {
      this.textarea.removeAttribute('data-testid');
    }
  }

  setExtensions() {
    // Textarea mode has no Tiptap extensions; `PromptLine` upgrades to the
    // rich controller once it wants them installed.
  }

  setComposing() {
    // Textarea mode never rebuilds its DOM; nothing to withhold.
  }

  resetHistory() {
    // The browser's own undo stack.
  }

  undo() {
    return false;
  }

  redo() {
    return false;
  }

  selectSuggestion() {
    return false;
  }

  dismissSuggestion() {
    return false;
  }

  private syncMirror() {
    if (this.mirror && this.textarea) {
      // Trailing newline so the box grows the instant a new line starts.
      this.mirror.textContent = `${this.textarea.value}\n`;
    }
  }
}
