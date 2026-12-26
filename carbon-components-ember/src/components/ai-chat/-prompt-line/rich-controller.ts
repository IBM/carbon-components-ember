/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { Editor, Extension, getSchema } from '@tiptap/core';
import { closeHistory } from '@tiptap/pm/history';
import { Plugin, TextSelection } from '@tiptap/pm/state';
import { Fragment, Slice } from '@tiptap/pm/model';
import DocumentNode from '@tiptap/extension-document';
import HardBreakNode from '@tiptap/extension-hard-break';
import ParagraphNode from '@tiptap/extension-paragraph';
import Placeholder from '@tiptap/extension-placeholder';
import TextNode from '@tiptap/extension-text';
import { UndoRedo } from '@tiptap/extensions';
import { getRawText, keepKnownNodes, textToDoc, toText } from './text-utils.ts';
import {
  dismissActiveSuggestion,
  hasSendHoldingSuggestion,
  selectActiveSuggestion,
} from './tiptap/active-suggestion.ts';
import { isHostOrigin, setHostOriginMeta } from './tiptap/origin-meta.ts';
import { setTokenHosts } from './tiptap/token-hosts.ts';

import type { JSONContent } from '@tiptap/core';
import type { Node as ProseMirrorNode, Schema } from '@tiptap/pm/model';
import type { EditorView } from '@tiptap/pm/view';
import type {
  EditingSurfaceController,
  EditingSurfaceInit,
} from './controller.ts';
import type { FocusOrigin } from './focus-origin.ts';
import type { TokenHosts } from './tiptap/token-hosts.ts';
import type { SuggestionItem } from './tiptap/types.ts';
import type { EditorState, EditorStateConfig } from '@tiptap/pm/state';

/**
 * The **only** module in the prompt-line stack that imports `@tiptap/*` —
 * reached exclusively through `PromptLine`'s dynamic `import()`, so a
 * bundler splits Tiptap into its own lazy chunk and chats that never enable
 * `@rich` never ship it. Ported from `@carbon/ai-chat-components`'
 * `prompt-line-rich-runtime.ts`. `@extensions` is compared by reference, not
 * upstream's deep equivalence check — a fresh array every render rebuilds
 * the editor (resetting undo history), so memoize it.
 *
 * Mention/command/autocomplete/starter extensions (`carbon-mention.ts` /
 * `carbon-autocomplete.ts` / `carbon-starter-trigger.ts` under
 * `./tiptap/`) build on top of the base bundle here via the normal
 * `@extensions` contract — a host imports and passes them in, this
 * controller doesn't know about them specially, except for two integration
 * points: `setContent`/`clearContent`/`insertContent` tag their
 * transactions host-origin (`./tiptap/origin-meta.ts`) so the mention/
 * command lifecycle plugin can tell a host-driven change from a user edit,
 * and `createChatEnter`/`createChatKeymap` swallow (not just decline)
 * plain/Mod-Enter while a mention or command trigger is active
 * (`./tiptap/active-suggestion.ts`'s `hasSendHoldingSuggestion`), so a
 * half-typed `@query` never gets sent as a message. Declining (`return
 * false`) is unsafe: with no popup consuming the keystroke, an untrapped
 * key falls through to the browser's default paragraph split (Enter) or
 * `HardBreakNode`'s own unconditional binding (Mod-Enter), corrupting the
 * query text and exiting the trigger — confirmed on CI, not locally
 * reproducible (see the two functions below for the full explanation).
 * Picking the active item with Enter is `PromptLineAutocomplete`'s, whose
 * keydown listener runs before the editor's; with nothing to pick, it
 * dismisses the trigger so the Enter sends.
 */

const HISTORY_DEFAULTS = { depth: 100, newGroupDelay: 500 };

function createChatKeymap(onSendIntent: () => void) {
  return Extension.create({
    name: 'carbonChatKeymap',
    addKeyboardShortcuts() {
      return {
        // Swallow (return true), don't just decline, while a trigger is
        // active — see `createChatEnter`'s `Enter` comment for why
        // declining is unsafe. Confirmed on CI (though not reproducible
        // against a local `pnpm test` run — this class of ProseMirror
        // plugin-ordering issue is timing/environment-sensitive) that an
        // untrapped Mod-Enter falls through to `HardBreakNode`'s own
        // unconditional `Mod-Enter -> setHardBreak()` binding, inserting a
        // hard break into the query text and exiting the trigger.
        'Mod-Enter': ({ editor }) => {
          if (hasSendHoldingSuggestion(editor)) {
            return true;
          }

          onSendIntent();

          return true;
        },
        // Not handled, so a host dialog or Modal sees the Escape.
        Escape: () => false,
      };
    },
  });
}

/** Plain Enter sends (non-empty); empty Enter falls through to a newline. */
function createChatEnter(onSendIntent: () => void) {
  return Extension.create({
    name: 'carbonChatEnter',
    addKeyboardShortcuts() {
      return {
        Enter: ({ editor }) => {
          // Swallow (return true), don't just decline, while a trigger is
          // active. Declining leaves the keydown untrapped — since nothing
          // else in this bundle binds plain Enter, ProseMirror falls back
          // to the browser's default contenteditable paragraph-split
          // behavior, which inserts a real newline right after the trigger
          // character and desyncs the query text from the cursor, exiting
          // the trigger (confirmed via a regression test: without this,
          // `getValue()` came back `"@\n"` and the trigger no longer
          // accepted a selection). A *subsequent* keydown — e.g. Mod-Enter
          // immediately after — would then see `hasSendHoldingSuggestion() ===
          // false` and genuinely send, which is what actually reproduced
          // in CI as "plain Enter and Mod-Enter do not send while a
          // mention trigger is active" failing.
          if (hasSendHoldingSuggestion(editor)) {
            return true;
          }

          if (editor.isEmpty) {
            return false;
          }

          onSendIntent();

          return true;
        },
      };
    },
  });
}

/** Builds a paragraph node per interior line, for a multi-line paste/drop. */
function linesToNodes(schema: Schema, lines: string[]): ProseMirrorNode[] {
  return lines.map((line) =>
    line.length === 0
      ? schema.nodes['paragraph']!.create()
      : schema.nodes['paragraph']!.create(null, schema.text(line)),
  );
}

/**
 * Clamps `pos` into the range `setTextSelection` itself would clamp a
 * selection into (`TextSelection.atStart(doc).from` .. `TextSelection.atEnd
 * (doc).to`) - never the document's outer boundary (`0`/`doc.content.size`)
 * for a non-empty doc. `insertPlainText`'s multi-line branch relies on an
 * "open" slice merging into a paragraph that already surrounds `from`/`to`;
 * at the true outer boundary there is no such paragraph (resolving that
 * position has depth `0`), so the open ends fail to merge and a multi-line
 * insert silently produces extra, unmerged paragraphs instead.
 */
function clampToTextRange(doc: ProseMirrorNode, pos: number): number {
  return Math.min(
    Math.max(pos, TextSelection.atStart(doc).from),
    TextSelection.atEnd(doc).to,
  );
}

/**
 * Inserts plain text at `from`/`to`, splitting on newlines. A single-line
 * paste/drop (the overwhelmingly common case - a URL, a word mid-sentence)
 * is inserted as inline text so it merges into whatever paragraph is already
 * there, instead of being wrapped in its own `paragraph` node (which would
 * split the surrounding line in two). Genuine multi-line text is inserted as
 * an "open" slice (`openStart`/`openEnd: 1`) so only the *interior* lines
 * become new paragraphs - the first and last lines merge into the paragraph
 * content already surrounding `from`/`to`, matching how a real multi-line
 * paste behaves in any other rich text editor.
 */
function insertPlainText(
  view: EditorView,
  text: string,
  from: number,
  to: number,
  hostOrigin = false,
) {
  const lines = text.replace(/\r\n?/g, '\n').split('\n');
  let tr =
    lines.length === 1
      ? view.state.tr.insertText(lines[0]!, from, to)
      : view.state.tr.replace(
          from,
          to,
          new Slice(
            Fragment.from(linesToNodes(view.state.schema, lines)),
            1,
            1,
          ),
        );

  tr = tr.scrollIntoView();

  if (hostOrigin) {
    // `insertContent()` (the imperative API) replacing a selection that
    // happens to contain a mention/command chip is a host action, not a
    // user edit — tag it the same as `setContent`/`clearContent` so the
    // lifecycle plugin (`carbon-mention.ts`) doesn't fire `onSelect` or
    // `onRemove` for it.
    // Never set from the paste/drop handler below, which is a real user edit.
    tr = setHostOriginMeta(tr);
  }

  view.dispatch(tr);
}

/** The node `content` describes, or null when `schema` has no such node. */
function readNode(
  schema: Schema,
  content: JSONContent,
): ProseMirrorNode | null {
  try {
    const node = schema.nodeFromJSON(
      keepKnownNodes(content, (type) => Boolean(type && schema.nodes[type])),
    );

    node.check();

    return node;
  } catch {
    return null;
  }
}

/** `content` as a document `schema` takes, or its text alone when it isn't one. */
function readContent(
  schema: Schema,
  content: string | JSONContent,
): ProseMirrorNode {
  const node = typeof content === 'string' ? null : readNode(schema, content);

  return node?.type === schema.topNodeType
    ? node
    : schema.nodeFromJSON(textToDoc(toText(content)));
}

/** How much of `doc`'s text, as `getRawText` gives it, is before `pos`. */
function textOffsetAt(doc: ProseMirrorNode, pos: number): number {
  return getRawText(doc.cut(0, pos).toJSON() as JSONContent).length;
}

/** The first position in `doc` with `offset` characters of its text before it. */
function positionAt(doc: ProseMirrorNode, offset: number): number {
  let low = TextSelection.atStart(doc).from;
  let high = TextSelection.atEnd(doc).to;

  while (low < high) {
    const middle = Math.floor((low + high) / 2);

    if (textOffsetAt(doc, middle) < offset) {
      low = middle + 1;
    } else {
      high = middle;
    }
  }

  return low;
}

/** Intercepts paste/drop and inserts plain text, splitting on newlines. */
const PlainTextPaste = Extension.create({
  name: 'carbonPlainTextPaste',
  addProseMirrorPlugins() {
    return [
      new Plugin({
        props: {
          handlePaste(view, event) {
            const text = event.clipboardData?.getData('text/plain');

            if (text == null) {
              return false;
            }

            const { from, to } = view.state.selection;

            insertPlainText(view, text, from, to);

            return true;
          },
          handleDrop(view, event, _slice, moved) {
            if (moved) {
              return false;
            }

            const text = event.dataTransfer?.getData('text/plain');

            if (!text) {
              return true;
            }

            const pos = view.posAtCoords({
              left: event.clientX,
              top: event.clientY,
            });

            if (!pos) {
              return true;
            }

            insertPlainText(view, text, pos.pos, pos.pos);
            event.preventDefault();

            return true;
          },
        },
      }),
    ];
  },
});

/** The parts of ProseMirror's history plugin that `resetHistory` reads. */
interface HistoryPluginLike {
  key: string;
  spec: {
    config: EditorStateConfig;
    state: { init(config: EditorStateConfig, state: EditorState): unknown };
  };
}

const PM_CONTENT_CLASS = 'cds-aichat-prompt-line__pm-content';

class RichController implements EditingSurfaceController {
  private editor: Editor | null = null;
  private host: HTMLElement | null = null;
  private extensions: Extension[] = [];
  private placeholder = '';
  private ariaLabel: string | undefined;
  private testId: string | undefined;
  private disabled = false;
  private onChange: EditingSurfaceInit['onChange'] = () => {};
  private onSendIntent: () => void = () => {};
  private focusOrigin: FocusOrigin | null = null;
  private tokenHosts: TokenHosts | null = null;
  /** Guards `setContent` (a controlled `@content` sync) from re-emitting `onChange`. */
  private suppressChange = false;
  /** Set while an IME composition is in flight (see `setComposing`). */
  private composing = false;
  /** Set when a `setExtensions` rebuild was withheld during a composition. */
  private pendingRecreate = false;

  mount(host: HTMLElement, init: EditingSurfaceInit) {
    this.host = host;
    this.extensions = init.extensions;
    this.onChange = init.onChange;
    this.onSendIntent = init.onSendIntent;
    this.focusOrigin = init.focusOrigin;
    this.tokenHosts = init.tokenHosts;
    this.placeholder = init.placeholder;
    this.ariaLabel = init.ariaLabel;
    this.testId = init.testId;
    this.disabled = init.disabled;
    this.editor = this.createEditor(host, init.content);
    this.applyEditorChrome();
    // `emitUpdate: false` - Tiptap's `setEditable` fires an `update` event
    // (and so `onChange`) by default, even though editability alone never
    // changes the text content. Left at its default here would spuriously
    // re-report the current value on every mount/rebuild - including the
    // very first one, for a controlled `@content` seed nothing typed.
    this.editor.setEditable(!this.disabled, false);
  }

  destroy() {
    this.editor?.destroy();
    this.editor = null;
    this.host = null;
  }

  getValue(): string {
    return this.editor ? getRawText(this.editor.getJSON()) : '';
  }

  setContent(content: string | JSONContent) {
    const editor = this.editor;

    if (!editor) {
      return;
    }

    const next = readContent(editor.schema, content);
    const isCurrent =
      typeof content === 'string'
        ? this.getValue() === content
        : next.eq(editor.state.doc);

    if (isCurrent) {
      return;
    }

    this.suppressChange = true;
    // Chaining a custom `command` before `setContent` tags the *same*
    // transaction both commands share (Tiptap chains apply sequentially
    // against one shared `tr`, dispatched once at the end) as host-origin,
    // so the mention/command lifecycle plugin skips any chip this adds or
    // drops.
    editor
      .chain()
      .command(({ tr }) => {
        setHostOriginMeta(tr);

        return true;
      })
      .setContent(next)
      .run();
    this.suppressChange = false;
  }

  /**
   * Inserts `text` as literal characters, never as parsed HTML - Tiptap's own
   * `insertContent`/`insertContentAt` commands parse a string argument via
   * `DOMParser`, so any substring that happens to look like a recognized tag
   * (this schema has `<p>`/`<br>`) would otherwise get spliced in as a real
   * node instead of visible text. Routed through the same `insertPlainText`
   * helper the paste/drop handler uses, so this stays consistent with
   * `setContent()` (which seeds via `textToDoc`, not a raw string) and with
   * `TextareaController.insertContent()`, which is always literal. `opts.at`
   * is clamped via `clampToTextRange` (mirroring `setTextSelection`) so a
   * caller passing `0`/`doc.content.size` for a multi-line insert still
   * merges into the surrounding paragraph instead of leaving it detached.
   * Anything but a string goes in as the node it describes, or as its text
   * when the extensions don't define that node.
   */
  insertContent(content: string | JSONContent, opts: { at?: number } = {}) {
    const editor = this.editor;

    if (!editor) {
      return;
    }

    const { view } = editor;
    const at =
      typeof opts.at === 'number'
        ? clampToTextRange(view.state.doc, opts.at)
        : undefined;
    const from = at ?? view.state.selection.from;
    const to = at ?? view.state.selection.to;

    const node =
      typeof content === 'string' ? null : readNode(editor.schema, content);

    if (!node) {
      insertPlainText(view, toText(content), from, to, /* hostOrigin */ true);

      return;
    }

    editor
      .chain()
      .command(({ tr }) => {
        setHostOriginMeta(tr);

        return true;
      })
      .insertContentAt({ from, to }, node)
      .run();
  }

  clearContent() {
    const editor = this.editor;

    if (!editor) {
      return;
    }

    editor
      .chain()
      .command(({ tr }) => {
        setHostOriginMeta(tr);
        // The clear gets its own undo step, keeping earlier edits reachable.
        closeHistory(tr);

        return true;
      })
      .clearContent(true)
      .run();
  }

  getEditor(): Editor | null {
    return this.editor;
  }

  focus(synchronous = false) {
    if (synchronous) {
      // Focus restored after a disable must not queue focus that lands later.
      this.editor?.view.focus();
    } else {
      this.editor?.commands.focus();
    }
  }

  blur() {
    this.editor?.commands.blur();
  }

  hasFocus(): boolean {
    return this.editor?.isFocused ?? false;
  }

  getSelection() {
    const selection = this.editor?.state.selection;

    return selection
      ? { from: selection.from, to: selection.to }
      : { from: 0, to: 0 };
  }

  setTextSelection(pos: number | { from: number; to: number }) {
    this.editor?.commands.setTextSelection(pos);
  }

  /** Selects by offsets into the text, as a textarea counts. */
  setTextRange({ from, to }: { from: number; to: number }) {
    const doc = this.editor?.state.doc;

    if (doc) {
      this.setTextSelection({
        from: positionAt(doc, from),
        to: positionAt(doc, to),
      });
    }
  }

  selectAll() {
    this.editor?.commands.selectAll();
  }

  setEditable(editable: boolean) {
    this.disabled = !editable;

    if (this.disabled && this.hasFocus()) {
      // Blur now: Tiptap's `blur` command waits a frame, which would land after
      // a re-enable in the same frame and take back the restored focus.
      this.editor?.view.dom.blur();
    }

    // See the `emitUpdate: false` comment in `createEditor`'s caller above -
    // toggling editability isn't a content change.
    this.editor?.setEditable(editable, false);
  }

  setPlaceholder(placeholder: string) {
    this.placeholder = placeholder;
    // `Placeholder.configure`'s resolver (below) reads `this.placeholder`
    // live, so an empty transaction just repaints the decoration with the
    // new text instead of waiting for the next edit.
    const editor = this.editor;

    if (editor) {
      editor.view.dispatch(editor.state.tr);
    }
  }

  setAriaLabel(ariaLabel?: string) {
    this.ariaLabel = ariaLabel;
    this.applyEditorChrome();
  }

  setTestId(testId?: string) {
    this.testId = testId;
    this.applyEditorChrome();
  }

  setExtensions(extensions: Extension[]) {
    if (extensions === this.extensions) {
      return;
    }

    this.extensions = extensions;

    // `recreateEditor` destroys and rebuilds the live editor - doing that
    // mid-composition would strand the IME's candidate text the same way an
    // unguarded textarea->rich swap would. Withhold it until `setComposing
    // (false)` releases it.
    if (this.composing) {
      this.pendingRecreate = true;

      return;
    }

    this.recreateEditor();
  }

  /**
   * Reports whether an IME composition is in flight. `PromptLine` owns the
   * one composition observer for both surfaces and pushes the state down
   * here so a `setExtensions` rebuild during composition is deferred instead
   * of stranding the IME's candidate text, then flushed once composition
   * ends.
   */
  setComposing(composing: boolean) {
    this.composing = composing;

    if (!composing && this.pendingRecreate) {
      this.pendingRecreate = false;
      this.recreateEditor();
    }
  }

  /** Drops the undo and redo history, keeping the editor, its focus and its content. */
  resetHistory() {
    const editor = this.editor;

    if (!editor || editor.isDestroyed) {
      return;
    }

    // The history plugin's key isn't exported; its `key` string is "history$".
    const plugin = (
      editor.state.plugins as unknown as HistoryPluginLike[]
    ).find((p) => p.key.startsWith('history$'));
    const historyState = plugin?.spec.state.init(
      plugin.spec.config,
      editor.state,
    );

    if (!plugin || !historyState) {
      return;
    }

    editor.view.dispatch(
      setHostOriginMeta(
        editor.state.tr.setMeta(plugin as unknown as Plugin, { historyState }),
      ),
    );
  }

  undo(): boolean {
    return Boolean(this.editor?.commands.undo());
  }

  redo(): boolean {
    return Boolean(this.editor?.commands.redo());
  }

  selectSuggestion(item: SuggestionItem): boolean {
    return this.editor ? selectActiveSuggestion(this.editor, item) : false;
  }

  dismissSuggestion(): boolean {
    return this.editor ? dismissActiveSuggestion(this.editor) : false;
  }

  private createEditor(
    element: HTMLElement,
    content: string | JSONContent,
  ): Editor {
    const extensions = [
      DocumentNode,
      ParagraphNode,
      TextNode,
      HardBreakNode,
      UndoRedo.configure({ ...HISTORY_DEFAULTS }),
      // Visible while disabled too, so it matches the textarea.
      Placeholder.configure({
        placeholder: () => this.placeholder,
        showOnlyWhenEditable: false,
      }),
      PlainTextPaste,
      createChatKeymap(() => this.onSendIntent()),
      createChatEnter(() => this.onSendIntent()),
      ...this.extensions,
    ];

    return new Editor({
      element,
      extensions,
      content: readContent(
        getSchema(extensions),
        content,
      ).toJSON() as JSONContent,
      autofocus: false,
      injectCSS: false,
      // Before the editor makes its first chips.
      onBeforeCreate: ({ editor }) => {
        if (this.tokenHosts) {
          setTokenHosts(editor, this.tokenHosts);
        }
      },
      onUpdate: ({ editor, transaction }) => {
        if (this.suppressChange) {
          return;
        }

        const document = editor.getJSON();

        this.onChange(
          getRawText(document),
          document,
          !isHostOrigin(transaction),
        );
      },
    });
  }

  private recreateEditor() {
    const host = this.host;
    const editor = this.editor;

    if (!host || !editor) {
      return;
    }

    const { doc } = editor.state;
    const selection = this.getSelection();
    const wasFocused = editor.isFocused;

    editor.destroy();
    this.editor = this.createEditor(host, doc.toJSON() as JSONContent);
    this.applyEditorChrome();
    // `emitUpdate: false` - Tiptap's `setEditable` fires an `update` event
    // (and so `onChange`) by default, even though editability alone never
    // changes the text content. Left at its default here would spuriously
    // re-report the current value on every mount/rebuild - including the
    // very first one, for a controlled `@content` seed nothing typed.
    this.editor.setEditable(!this.disabled, false);
    // By its text, as a chip the new extensions don't define is now that long.
    this.setTextRange({
      from: textOffsetAt(doc, selection.from),
      to: textOffsetAt(doc, selection.to),
    });

    if (wasFocused) {
      this.focusOrigin?.expectRestored();
      this.editor.commands.focus();
    }
  }

  /** Applies the CSS hook and ARIA attributes to the live contenteditable. */
  private applyEditorChrome() {
    const dom = this.editor?.view.dom;

    if (!dom) {
      return;
    }

    dom.classList.add(PM_CONTENT_CLASS);
    dom.setAttribute('role', 'textbox');
    dom.setAttribute('aria-multiline', 'true');

    if (this.placeholder) {
      dom.setAttribute('aria-placeholder', this.placeholder);
    } else {
      dom.removeAttribute('aria-placeholder');
    }

    if (this.ariaLabel) {
      dom.setAttribute('aria-label', this.ariaLabel);
    } else {
      dom.removeAttribute('aria-label');
    }

    if (this.testId) {
      dom.setAttribute('data-testid', this.testId);
    } else {
      dom.removeAttribute('data-testid');
    }
  }
}

export function createRichController(): RichController {
  return new RichController();
}
