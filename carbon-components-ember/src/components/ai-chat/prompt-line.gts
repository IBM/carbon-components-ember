/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { rawTimeout, task } from 'ember-concurrency';
import { modifier } from 'ember-modifier';
import { FocusOrigin } from './-prompt-line/focus-origin.ts';
import {
  getRichRuntimeIfLoaded,
  loadRichRuntime,
} from './-prompt-line/rich-loader.ts';
import { TextareaController } from './-prompt-line/textarea-controller.ts';
import { toText } from './-prompt-line/text-utils.ts';
import { tokenChipText } from './-prompt-line/tiptap/token-chip.ts';
import { TokenHosts } from './-prompt-line/tiptap/token-hosts.ts';
import { afterRender } from '../../utils/after-render.ts';
import './prompt-line-autocomplete.scss';
import { textDefaults } from '../../utils/translator.ts';
import './prompt-line.scss';

import type { TOC } from '@ember/component/template-only';
import type Owner from '@ember/owner';
import type { WithBoundArgs } from '@glint/template';
import type { Editor, Extension, JSONContent } from '@tiptap/core';
import type { EditingSurfaceController } from './-prompt-line/controller.ts';
import type { TokenChipAttrs } from './-prompt-line/tiptap/token-chip.ts';
import type { SuggestionItem } from './-prompt-line/tiptap/types.ts';

export { getRawText, textToDoc } from './-prompt-line/text-utils.ts';

/**
 * Imperative handle to the live editing surface, handed to `@onReady` once
 * after mount. Works the same in both modes — `getEditor()` returns `null`
 * in textarea mode without triggering the Tiptap upgrade; call
 * `ensureEditor()` to force it and get the live editor back.
 */
export interface PromptLineApi {
  getEditor(): Editor | null;
  /**
   * Lazily loads Tiptap (if needed) and upgrades the textarea to the rich
   * editor in place, resolving with the live editor. Resolves immediately
   * if already rich. Concurrent callers share one in-flight upgrade.
   */
  ensureEditor(): Promise<Editor>;
  getValue(): string;
  focus(): void;
  blur(): void;
  hasFocus(): boolean;
  clearContent(): void;
  /** Inserts text as it is, or the node a Tiptap `JSONContent` describes. */
  insertContent(content: string | JSONContent, opts?: { at?: number }): void;
  setTextSelection(pos: number | { from: number; to: number }): void;
  selectAll(): void;
  /** Drops the undo and redo history, keeping the content and focus. A no-op in textarea mode. */
  resetHistory(): void;
  undo(): boolean;
  redo(): boolean;
  /**
   * Completes the active mention/command/autocomplete trigger with `item` —
   * the counterpart to a host-rendered popup's click/Enter handling. `false`
   * when textarea mode or no trigger is currently active. The extensions
   * that open a trigger come from
   * `carbon-components-ember/ai-chat/prompt-line`.
   */
  selectSuggestion(item: SuggestionItem): boolean;
  /** Closes the active trigger without selecting. `false` when none is active. */
  dismissSuggestion(): boolean;
}

// eslint-disable-next-line ember/template-require-splattributes -- renders a chip's text, with no element of its own
const TokenText: TOC<{ Args: { chip: TokenChipAttrs } }> = <template>
  {{~tokenChipText @chip~}}
</template>;

export interface PromptLineSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The current value: text, or the document `@onChange` reports, which
     * keeps its mentions and commands as chips. Keep it in step from
     * `@onChange`, as typing doesn't change it. As in Carbon AI Chat, setting
     * the value it already has leaves what was typed; `clearContent()` on the
     * `@onReady` handle empties the field.
     */
    content?: string | JSONContent;
    /**
     * `true` to disable the field.
     * @default false
     */
    disabled?: boolean;
    /** The text shown while the field is empty. */
    placeholder?: string;
    /**
     * The field's accessible name.
     * @default 'Message'
     */
    ariaLabel?: string;
    /** Set as the editor's `data-testid`. */
    testId?: string;
    /**
     * `true` to focus the field when it mounts.
     * @default false
     */
    autofocus?: boolean;
    /**
     * Fires on every input, in either mode, with the new text and the document
     * it's in, which `UserMessageContent` renders with its chips.
     * `getRawText` and `textToDoc` turn a document to text and back.
     */
    onChange?: (value: string, document: JSONContent) => void;
    /**
     * Fires on plain Enter (non-empty field) or Mod-Enter (any field),
     * mirroring upstream's Enter-to-send keymap. Identical in both modes.
     */
    onSendIntent?: () => void;
    /**
     * Fires with `true` as the user starts typing, and with `false` once they
     * have paused for five seconds. What the app writes doesn't count.
     */
    onTyping?: (isTyping: boolean) => void;
    /**
     * Selects the rich Tiptap editor. Defaults to the textarea. The element
     * lazy-loads Tiptap (a dynamic `import()`, so a chat that never sets this
     * never ships it) and upgrades the textarea to it in place — text, caret,
     * and focus all carry over, so the swap is a same-frame handoff, not a
     * visible reset. The upgrade is **sticky**: once rich, later setting this
     * back to `false` does not downgrade.
     * @default false
     */
    rich?: boolean;
    /**
     * Host-supplied Tiptap `Extension`s, appended to the base Carbon bundle
     * (schema, undo/redo, placeholder, plain-text paste, the Enter/Mod-Enter
     * keymap) when the rich editor (re)builds. Ignored in textarea
     * mode — setting these alone does not trigger the upgrade. Compared by
     * reference: a fresh array every render rebuilds the live editor
     * (preserving content/selection/focus but resetting undo history), so
     * memoize it rather than passing an inline literal.
     */
    extensions?: Extension[];
    /** Called once, right after mount, with an imperative handle to the surface. */
    onReady?: (api: PromptLineApi) => void;
  };
  Blocks: {
    /**
     * Content for each mention and command chip in the rich editor, as
     * upstream's `renderCustomToken`. It yields the chip's item, without the
     * fields only a list shows (`avatar`, `description`, `disabled` and
     * `showTriggerInChip`), and what kind it is. `<Default />` renders the
     * chip's text, for the ones to leave as they are. A chip sits in a line of
     * text, so it takes phrasing content (a `span`, not a `div`).
     */
    renderCustomToken: [
      item: SuggestionItem,
      Default: WithBoundArgs<typeof TokenText, 'chip'>,
      type: 'mention' | 'command',
    ];
  };
}

/**
 * The editing surface of the chat input stack — typically composed inside a
 * `PromptLineShell`'s `<:editor>` block.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-prompt-line`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/prompt-line).
 * Renders a plain `<textarea>` by default, matching upstream's own default,
 * and never statically imports `@tiptap/*` — setting `@rich` (or calling
 * `ensureEditor()` via `@onReady`'s handle) dynamically imports a small
 * Tiptap runtime module and upgrades the surface in place. Both modes
 * accept the same `@content`/`@onChange`/`@onSendIntent` contract and the
 * `PromptLineApi` handle works identically in either, so a consumer never
 * needs to branch on which is currently mounted.
 *
 * Mention (`@`), command (`/`), autocomplete, and starter-prompt Tiptap
 * extensions come from `carbon-components-ember/ai-chat/prompt-line`
 * (`carbonMention`/`carbonCommand`/`carbonAutocomplete`/
 * `carbonStarterTrigger`, or `buildCarbonExtensions` to assemble several at
 * once) — build one and pass it through `@extensions` like any other Tiptap
 * extension; `PromptLine` itself has no dedicated
 * mention/command/autocomplete/starter args, matching upstream's own
 * `<cds-aichat-prompt-line>` (which doesn't have them either — only its
 * *host application* builds and passes extensions).
 * `PromptLineAutocomplete` shows the suggestions they open. A list of your
 * own can do without it: listen for the bubbling `cds-aichat-trigger-change`
 * event, whose detail is `{ type, query, triggerOffset }`, and complete or
 * cancel the trigger with `PromptLineApi.selectSuggestion()` or
 * `dismissSuggestion()`.
 *
 * Upstream's `cds-aichat-prompt-keydown` event is `{{on 'keydown' ...}}` on
 * the component, since keydown bubbles to it from either surface.
 *
 * An IME composition in flight (typing e.g. Japanese/Chinese/Korean) is
 * tracked once, at this component's own editor-host element, and pushed to
 * whichever surface is live: it defers a `@rich`-triggered upgrade until
 * the composition ends (never tearing the field out from under an in-flight
 * candidate), and defers a rich-mode `@extensions` rebuild the same way.
 *
 * `static preloadRich()` warms the Tiptap chunk ahead of render — call it as
 * soon as the host app knows it'll need rich mode (e.g. at boot), and an
 * initial `@rich={{true}}` mounts the rich editor directly with no
 * textarea-then-swap flash. Without a preceding `preloadRich()` call (or an
 * earlier `@rich`/`ensureEditor()` elsewhere in the same page that already
 * warmed the chunk), a cold initial `@rich={{true}}` still renders the
 * textarea for one tick while the dynamic `import()` resolves — nothing
 * short of a static import can avoid that on a page's very first mount.
 */
export default class PromptLine extends Component<PromptLineSignature> {
  defaultText = textDefaults(this, 'ai-chat.prompt-line', {
    'aria-label': 'Message',
  });

  // Captured once at construction so `mountSurface` (below) never reads a
  // tracked arg directly — doing so would make ember-modifier treat it as a
  // dependency and tear down/rebuild the whole surface (discarding the live
  // controller) on every later change, instead of the one-shot initial
  // mount this is meant to be. Later changes flow through the separate
  // small modifiers underneath, each keyed on exactly the arg it reacts to
  // (same split `DatePicker`'s `attachFlatpickr`/`syncValue` already use).
  private readonly initialContent: string | JSONContent;
  /** The `@content` last put in the editor. */
  private appliedContent: string | JSONContent;
  private readonly initialPlaceholder: string;
  private readonly initialDisabled: boolean;
  private readonly initialAriaLabel: string;
  private readonly initialTestId: string | undefined;
  private readonly initialAutofocus: boolean;
  private readonly initialRich: boolean;
  private readonly initialExtensions: Extension[];

  // Plain instance state, not `@tracked` - read only inside the modifiers
  // below and never from the template (both editing surfaces manage their
  // own DOM imperatively inside a single, otherwise-static host `<div>`).
  private controller: EditingSurfaceController | null = null;
  private editorHost: HTMLElement | null = null;
  tokenHosts = new TokenHosts();
  private mode: 'textarea' | 'rich' = 'textarea';
  private upgrading = false;
  private richReadyPromise: Promise<Editor> | null = null;
  private focusOrigin = new FocusOrigin();
  private isTyping = false;
  private resolveRichReady: ((editor: Editor) => void) | null = null;
  private rejectRichReady: ((reason: unknown) => void) | null = null;
  /** Whether an IME composition is currently in flight on the editor host. */
  private isComposing = false;
  /** Set when `@rich`/`ensureEditor()` requested an upgrade mid-composition. */
  private pendingUpgrade = false;

  constructor(owner: Owner, args: PromptLineSignature['Args']) {
    super(owner, args);
    this.initialContent = args.content ?? '';
    this.appliedContent = this.initialContent;
    this.initialPlaceholder = args.placeholder ?? '';
    this.initialDisabled = !!args.disabled;
    this.initialAriaLabel = this.ariaLabel;
    this.initialTestId = args.testId;
    this.initialAutofocus = !!args.autofocus;
    this.initialRich = !!args.rich;
    this.initialExtensions = args.extensions ?? [];
  }

  /**
   * Warm the Tiptap runtime chunk ahead of render, so an initial
   * `@rich={{true}}` mount can skip the textarea and go straight to the rich
   * editor. See the class doc for what this does and doesn't eliminate.
   */
  static preloadRich(): Promise<unknown> {
    return loadRichRuntime();
  }

  get placeholder() {
    return this.args.placeholder ?? '';
  }

  get isDisabled() {
    return !!this.args.disabled;
  }

  get ariaLabel() {
    return this.args.ariaLabel ?? this.defaultText('aria-label');
  }

  /**
   * Set when `@disabled` took focus away, so enabling the surface again can
   * give it back, unless the user has moved on since.
   */
  private hadFocusBeforeDisable = false;

  private readonly onPointerDownWhileDisabled = (event: PointerEvent) => {
    // A click on text or other unfocusable content leaves focus on the body,
    // which reads the same as no move at all.
    if (!this.editorHost || !event.composedPath().includes(this.editorHost)) {
      this.forgetFocusBeforeDisable();
    }
  };

  private forgetFocusBeforeDisable() {
    if (this.hadFocusBeforeDisable) {
      document.removeEventListener(
        'pointerdown',
        this.onPointerDownWhileDisabled,
        true,
      );
    }

    this.hadFocusBeforeDisable = false;
  }

  private syncEditable(
    controller: EditingSurfaceController,
    disabled: boolean,
  ) {
    if (disabled) {
      if (controller.hasFocus()) {
        this.hadFocusBeforeDisable = true;
        document.addEventListener(
          'pointerdown',
          this.onPointerDownWhileDisabled,
          true,
        );
      }

      controller.setEditable(false);

      return;
    }

    controller.setEditable(true);
    const restore = this.hadFocusBeforeDisable;

    this.forgetFocusBeforeDisable();
    const active = document.activeElement;

    if (restore && (!active || active === document.body)) {
      this.focusOrigin.expectRestored();
      controller.focus(true);
    }
  }

  private handleChange = (
    value: string,
    document: JSONContent,
    byUser: boolean,
  ) => {
    if (byUser) {
      if (!this.isTyping) {
        this.isTyping = true;
        this.args.onTyping?.(true);
      }

      void this.stopTyping.perform();
    }

    this.args.onChange?.(value, document);
  };

  // rawTimeout, so tests don't wait for it.
  private stopTyping = task({ restartable: true }, async () => {
    await rawTimeout(5000);
    this.isTyping = false;
    this.args.onTyping?.(false);
  });

  private focusSurface() {
    // A focus that doesn't happen would leave the next one marked.
    if (!this.controller || this.isDisabled || this.controller.hasFocus()) {
      return;
    }

    this.focusOrigin.expectProgrammatic();
    this.controller.focus();
  }

  private handleSendIntent = () => {
    this.args.onSendIntent?.();
  };

  private readonly api: PromptLineApi = {
    getEditor: () => this.controller?.getEditor() ?? null,
    ensureEditor: () => this.ensureEditor(),
    getValue: () => this.controller?.getValue() ?? '',
    focus: () => this.focusSurface(),
    blur: () => {
      this.forgetFocusBeforeDisable();
      this.controller?.blur();
    },
    hasFocus: () => this.controller?.hasFocus() ?? false,
    clearContent: () => this.controller?.clearContent(),
    insertContent: (content, opts) =>
      this.controller?.insertContent(content, opts),
    setTextSelection: (pos) => this.controller?.setTextSelection(pos),
    selectAll: () => this.controller?.selectAll(),
    resetHistory: () => this.controller?.resetHistory(),
    undo: () => this.controller?.undo() ?? false,
    redo: () => this.controller?.redo() ?? false,
    selectSuggestion: (item) =>
      this.controller?.selectSuggestion(item) ?? false,
    dismissSuggestion: () => this.controller?.dismissSuggestion() ?? false,
  };

  private ensureEditor(): Promise<Editor> {
    if (this.mode === 'rich') {
      const editor = this.controller?.getEditor();

      if (editor) {
        return Promise.resolve(editor);
      }
    }

    if (!this.editorHost || !this.controller) {
      return Promise.reject(new Error('PromptLine is not currently rendered'));
    }

    if (!this.richReadyPromise) {
      this.richReadyPromise = new Promise((resolve, reject) => {
        this.resolveRichReady = resolve;
        this.rejectRichReady = reject;
      });
    }

    void this.upgradeToRich();

    return this.richReadyPromise;
  }

  private settleRichReady() {
    const editor = this.controller?.getEditor();

    if (editor && this.resolveRichReady) {
      this.resolveRichReady(editor);
      this.resolveRichReady = null;
      this.rejectRichReady = null;
    }
  }

  private failRichReady(reason: unknown) {
    this.rejectRichReady?.(reason);
    this.resolveRichReady = null;
    this.rejectRichReady = null;
    this.richReadyPromise = null;
  }

  /** Lazily load Tiptap and swap the textarea for the rich editor in place. */
  private async upgradeToRich() {
    if (this.mode === 'rich' || this.upgrading) {
      return;
    }

    this.upgrading = true;

    try {
      const { createRichController } =
        getRichRuntimeIfLoaded() ?? (await loadRichRuntime());
      const host = this.editorHost;
      const previous = this.controller;

      if (!host || !previous) {
        this.failRichReady(new Error('PromptLine is not currently rendered'));

        return;
      }

      if (this.isComposing) {
        // Defer until composition ends - `richReadyPromise` stays pending
        // and settles when `onCompositionEnd` re-runs the upgrade, instead
        // of tearing the textarea out from under an in-flight IME candidate.
        this.pendingUpgrade = true;

        return;
      }

      const value = previous.getValue();
      const { content } = this.args;
      const selection = previous.getSelection();
      const hadFocus = previous.hasFocus();

      previous.destroy();
      const rich = createRichController();

      this.controller = rich;
      this.mode = 'rich';
      rich.mount(host, {
        // The textarea holds text alone, so its chips come from the argument.
        content: content && toText(content) === value ? content : value,
        placeholder: this.placeholder,
        disabled: this.isDisabled,
        ariaLabel: this.ariaLabel,
        testId: this.args.testId,
        extensions: this.args.extensions ?? [],
        focusOrigin: this.focusOrigin,
        tokenHosts: this.tokenHosts,
        onChange: this.handleChange,
        onSendIntent: this.handleSendIntent,
      });

      rich.setTextRange(selection);

      if (hadFocus) {
        this.focusOrigin.expectRestored();
        rich.focus();
      }

      this.settleRichReady();
    } catch (error) {
      this.failRichReady(
        error instanceof Error ? error : new Error(String(error)),
      );
    } finally {
      this.upgrading = false;
    }
  }

  private readonly onCompositionStart = () => {
    this.isComposing = true;
    this.controller?.setComposing(true);
  };

  private readonly onCompositionEnd = () => {
    this.isComposing = false;
    this.controller?.setComposing(false);

    if (this.pendingUpgrade) {
      this.pendingUpgrade = false;
      void this.upgradeToRich();
    }
  };

  // Mounts the editing surface once, on install, and tears it down on
  // element removal. Starts rich directly, with no textarea flash at all,
  // when both `@rich` was already `true` on this initial render AND the
  // Tiptap chunk is already warm (`preloadRich()` was called, or an earlier
  // `PromptLine` on the page already triggered the dynamic `import()`) -
  // `getRichRuntimeIfLoaded()` is synchronous, so this check can't race the
  // import itself. Otherwise starts textarea, same as always; `watchRich`
  // below (installed right after, so it runs immediately afterward on the
  // same render) is what kicks off the async upgrade in that case.
  mountSurface = modifier<{ Element: HTMLDivElement }>((element) => {
    this.editorHost = element;
    element.addEventListener('compositionstart', this.onCompositionStart);
    element.addEventListener('compositionend', this.onCompositionEnd);
    const detachFocusOrigin = this.focusOrigin.attach(element);

    const warmModule = this.initialRich ? getRichRuntimeIfLoaded() : null;
    const controller = warmModule
      ? warmModule.createRichController()
      : new TextareaController();

    this.controller = controller;
    this.mode = warmModule ? 'rich' : 'textarea';
    controller.mount(element, {
      content: this.initialContent,
      placeholder: this.initialPlaceholder,
      disabled: this.initialDisabled,
      ariaLabel: this.initialAriaLabel,
      testId: this.initialTestId,
      // Textarea mode ignores extensions outright; a cold mount doesn't
      // install them either - `upgradeToRich` reads `@extensions` fresh
      // when it actually swaps. Only the warm/direct-rich path needs a real
      // list up front.
      extensions: warmModule ? this.initialExtensions : [],
      focusOrigin: this.focusOrigin,
      tokenHosts: this.tokenHosts,
      onChange: this.handleChange,
      onSendIntent: this.handleSendIntent,
    });

    // After the render, so this doesn't track what the app's callback reads,
    // and before the autofocus below, as it ran before.
    const cancelReady = afterRender(this, () => this.args.onReady?.(this.api));

    if (this.initialAutofocus) {
      // Deferred so consumer listeners (and, if `@rich` is also set, the
      // upgrade already in flight) are attached first.
      void Promise.resolve().then(() => this.focusSurface());
    }

    return () => {
      cancelReady();
      element.removeEventListener('compositionstart', this.onCompositionStart);
      element.removeEventListener('compositionend', this.onCompositionEnd);
      this.isComposing = false;
      this.pendingUpgrade = false;

      if (this.richReadyPromise) {
        // A composition-deferred upgrade never settles `richReadyPromise`
        // itself - `onCompositionEnd` is what would normally flush it - so
        // if the component is torn down before composition ends, fail it
        // here instead of leaving an `ensureEditor()` caller awaiting
        // forever.
        this.failRichReady(
          new Error(
            'PromptLine was destroyed before the rich editor upgrade completed',
          ),
        );
      }

      this.forgetFocusBeforeDisable();
      this.controller?.destroy();
      detachFocusOrigin();
      this.controller = null;
      this.editorHost = null;
    };
  });

  // Sticky: only ever asks to move textarea -> rich, never the reverse.
  // Fires once on install too (a positional-arg modifier runs its body for
  // the initial render as well as later changes), which is what lets a
  // `@rich={{true}}` supplied from the start trigger the upgrade right after
  // `mountSurface` above has mounted the textarea.
  watchRich = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [boolean | undefined] };
  }>((_element, [rich]) => {
    if (rich && this.mode === 'textarea' && !this.upgrading) {
      void this.upgradeToRich();
    }
  });

  // No-ops until the surface is actually rich - extensions are only staged
  // until then (read fresh off `@extensions` inside `upgradeToRich`).
  watchExtensions = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [Extension[] | undefined] };
  }>((_element, [extensions]) => {
    if (this.mode === 'rich') {
      this.controller?.setExtensions(extensions ?? []);
    }
  });

  // Bundles every in-place (non-structural) sync into one modifier, same as
  // `DatePicker`'s `syncValue`. All but `setContent` are safe to call again
  // when another arg changes: it would replace what was typed.
  syncArgs = modifier<{
    Element: HTMLDivElement;
    Args: {
      Named: {
        content: string | JSONContent | undefined;
        disabled: boolean;
        placeholder: string;
        ariaLabel: string;
        testId: string | undefined;
      };
    };
  }>(
    (
      _element,
      _positional,
      { content, disabled, placeholder, ariaLabel, testId },
    ) => {
      const controller = this.controller;

      if (!controller) {
        return;
      }

      const nextContent = content ?? '';

      if (nextContent !== this.appliedContent) {
        this.appliedContent = nextContent;
        controller.setContent(nextContent);
      }

      this.syncEditable(controller, disabled);
      controller.setPlaceholder(placeholder);
      controller.setAriaLabel(ariaLabel);
      controller.setTestId(testId);
    },
  );

  <template>
    <div
      class="cds-aichat-prompt-line
        {{if this.isDisabled 'cds-aichat-prompt-line--disabled'}}"
      ...attributes
    >
      <div
        class="frame"
        {{this.mountSurface}}
        {{this.watchRich @rich}}
        {{this.watchExtensions @extensions}}
        {{this.syncArgs
          content=@content
          disabled=this.isDisabled
          placeholder=this.placeholder
          ariaLabel=this.ariaLabel
          testId=@testId
        }}
      ></div>
      {{~#if (has-block "renderCustomToken")~}}
        {{~#each this.tokenHosts.current key="@identity" as |token|~}}
          {{~#in-element token.element~}}
            {{~yield
              token.item
              (component TokenText chip=token.attrs)
              token.type
              to="renderCustomToken"
            ~}}
          {{~/in-element~}}
        {{~/each~}}
      {{~/if~}}
    </div>
  </template>
}
