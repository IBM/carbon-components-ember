/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import './prompt-line.scss';

export interface PromptLineShellSignature {
  Element: HTMLDivElement;
  Args: {
    /** Reflects to a class so consumer CSS can target the rounded variant. */
    rounded?: boolean;
    /**
     * Expanded layout: the editor fills its own full-width row, with the
     * message actions and send control on a second row beneath it. The
     * reflow is driven purely by a container class — the rendered DOM is
     * identical in both modes.
     */
    expanded?: boolean;
    /** `true` to style the shell as having an error. */
    hasError?: boolean;
    /** `true` to style the shell as disabled. It doesn't disable what's inside it. */
    disabled?: boolean;
    /**
     * Whether the `<:fileUploads>` block currently has real uploads to show.
     * Upstream derives this by watching the slotted file-uploads element's
     * own `has-uploads` attribute via a `MutationObserver`; Ember has no
     * equivalent DOM-introspection hook for a block's rendered content, so
     * this port takes it as a plain controlled arg instead — pass it
     * straight through from whatever tracks the upload list.
     */
    hasFileUploads?: boolean;
  };
  Blocks: {
    /** A `PromptLine` (or equivalent) the caller owns directly; no fallback is rendered. */
    editor: [];
    /** Action icons beside the text area. */
    messageActions: [];
    /** Visual list of files being uploaded. */
    fileUploads: [];
    /** Suggestion overlay above the input. */
    autocompleteContent: [];
    /** Inline error / status content beneath the autocomplete row. */
    fieldMessaging: [];
    /** Send / stop-streaming button. */
    sendControl: [];
  };
}

/**
 * Layout-only composer chrome for the chat input. Defines six named blocks
 * and the spacing/border treatment around them — it carries no chat-domain
 * logic and forwards no editor methods.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-prompt-line-shell`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/prompt-line).
 * Upstream's five kebab-case slots become six camelCase named
 * blocks here (`message-actions` → `<:messageActions>`, etc.) — the extra
 * one, `editor`, is unnamed upstream's own JSDoc but is a real slot in its
 * implementation.
 *
 * Also not reproduced: upstream's keyboard-vs-pointer focus ring on the
 * expanded layout's text-area wrapper. Upstream gives that wrapper its own
 * `outline: ... solid transparent` (independent of the `__input-container`
 * box-shadow elevation both ports already share) and only colors it in when
 * a `MouseFocusController`-sourced `cds-aichat-prompt-focus` event reports
 * `{ keyboard: true }` — i.e. a mouse click on the editor gets the
 * box-shadow but not this second ring, matching the non-expanded layout's
 * plain `:focus-within` outline having no keyboard/pointer distinction at
 * all (upstream doesn't gate that one either). This port never added the
 * wrapper's outline rule in the first place, so there's currently no ring
 * to over- or under-show there in either input mode.
 *
 * A native `:has(:focus-visible)` selector on the wrapper, checked directly
 * in a real browser rather than assumed, **cannot** reproduce the
 * distinction: Chromium (and per the CSS spec's own `:focus-visible`
 * heuristic, every engine) matches `:focus-visible` on a plain mouse click
 * for both `<textarea>` and a `contenteditable` element — text-entry
 * controls are always considered focus-visible regardless of input
 * modality, unlike a `<button>`. A `:has(:focus-visible)` rule would
 * therefore show the ring on every editor focus, mouse or keyboard alike —
 * functionally identical to `:focus-within` and not upstream's behavior.
 * Reproducing this for real needs upstream's actual pointer-vs-keyboard
 * event tracking (`MouseFocusController`), which is real, non-trivial
 * event-plumbing (`pointerdown`/`mousedown`/`touchstart` tracking latched
 * across the next `focus` event, per-surface, with a priority override for
 * a programmatic `focus(keyboardFocus)` call) — out of scope here as a
 * "small CSS fix"; tracked instead as a real gap for whenever this is worth
 * the added complexity.
 */
export default class PromptLineShell extends Component<PromptLineShellSignature> {
  get hasFileUploads() {
    return Boolean(this.args.hasFileUploads);
  }

  <template>
    <div
      class="cds-aichat-prompt-line-shell
        {{if @rounded 'cds-aichat-prompt-line-shell--rounded'}}
        {{if @expanded 'cds-aichat-prompt-line-shell--expanded'}}
        {{if @hasError 'cds-aichat-prompt-line-shell--has-error'}}
        {{if @disabled 'cds-aichat-prompt-line-shell--disabled'}}"
      ...attributes
    >
      <div
        class="cds-aichat-prompt-line-shell__input-container
          {{if
            (has-block 'messageActions')
            'cds-aichat-prompt-line-shell__input-container--has-message-actions'
          }}
          {{if
            @expanded
            'cds-aichat-prompt-line-shell__input-container--expanded'
          }}"
      >
        <div
          class="cds-aichat-prompt-line-shell__uploads-and-autocomplete
            {{if
              this.hasFileUploads
              'cds-aichat-prompt-line-shell__uploads-and-autocomplete--has-uploads'
            }}"
        >
          {{#if (has-block "fileUploads")}}
            <div class="cds-aichat-prompt-line-shell__file-uploads">
              {{~yield to="fileUploads"~}}
            </div>
          {{/if}}
          {{#if (has-block "autocompleteContent")}}
            <div class="cds-aichat-prompt-line-shell__autocomplete-content">
              {{~yield to="autocompleteContent"~}}
            </div>
          {{/if}}
        </div>
        <div class="cds-aichat-prompt-line-shell__field-messaging">
          {{~yield to="fieldMessaging"~}}
        </div>
        <div class="cds-aichat-prompt-line-shell__text-and-actions">
          <div class="cds-aichat-prompt-line-shell__message-actions">
            {{~yield to="messageActions"~}}
          </div>
          <div class="cds-aichat-prompt-line-shell__text-area">
            {{~yield to="editor"~}}
          </div>
        </div>
        <div class="cds-aichat-prompt-line-shell__send-control">
          {{~yield to="sendControl"~}}
        </div>
      </div>
    </div>
  </template>
}
