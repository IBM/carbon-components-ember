/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { moveNode } from '../../utils/move-node.ts';
import './prompt-line.scss';

export interface PromptLineShellSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Reflects to a class so consumer CSS can target the rounded variant.
     * @default false
     */
    rounded?: boolean;
    /**
     * Expanded layout: the editor fills its own full-width row, with the
     * message actions and send control on a second row beneath it, and after it
     * in the Tab order.
     * @default false
     */
    expanded?: boolean;
    /**
     * `true` to style the shell as having an error.
     * @default false
     */
    hasError?: boolean;
    /**
     * `true` to style the shell as disabled. It doesn't disable what's inside it.
     * @default false
     */
    disabled?: boolean;
    /** Whether the `fileUploads` block has uploads to show. */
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
 * In the expanded layout, only a keyboard focus of the editor shows a ring, as
 * its `cds-aichat-prompt-focus` event tells it.
 */
export default class PromptLineShell extends Component<PromptLineShellSignature> {
  get hasFileUploads() {
    return Boolean(this.args.hasFileUploads);
  }

  @tracked keyboardFocus = false;

  // Tab follows the order they show in. Moving the element, unlike rendering
  // the block in two places, keeps what's in it.
  placeActions = modifier(
    (actions: HTMLElement, [expanded]: [boolean | undefined]) => {
      const row = actions.parentElement;
      const { activeElement } = document;

      if (
        !row ||
        actions === (expanded ? row.lastElementChild : row.firstElementChild)
      ) {
        return;
      }

      moveNode(row, actions, expanded ? null : row.firstChild);

      // Without `moveBefore`, moving it drops the focus in it.
      if (
        document.activeElement !== activeElement &&
        activeElement instanceof HTMLElement
      ) {
        activeElement.focus({ preventScroll: true });
      }
    },
  );

  handlePromptFocus = (event: Event) => {
    this.keyboardFocus = (
      event as CustomEvent<{ keyboard: boolean }>
    ).detail.keyboard;
  };

  handleFocusOut = (event: FocusEvent) => {
    const textArea = event.currentTarget as HTMLElement;

    if (!textArea.contains(event.relatedTarget as Node | null)) {
      this.keyboardFocus = false;
    }
  };

  <template>
    <div
      class="cds-aichat-prompt-line-shell
        {{if @rounded 'cds-aichat-prompt-line-shell--rounded'}}
        {{if @expanded 'cds-aichat-prompt-line-shell--expanded'}}
        {{if @hasError 'cds-aichat-prompt-line-shell--has-error'}}
        {{if @disabled 'cds-aichat-prompt-line-shell--disabled'}}
        {{if
          this.hasFileUploads
          'cds-aichat-prompt-line-shell--has-file-uploads'
        }}"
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
          <div
            class="cds-aichat-prompt-line-shell__message-actions"
            {{this.placeActions @expanded}}
          >
            {{~yield to="messageActions"~}}
          </div>
          <div
            class="cds-aichat-prompt-line-shell__text-area
              {{if
                this.keyboardFocus
                'cds-aichat-prompt-line-shell__text-area--keyboard-focus'
              }}"
            {{on "cds-aichat-prompt-focus" this.handlePromptFocus}}
            {{on "focusout" this.handleFocusOut}}
          >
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
