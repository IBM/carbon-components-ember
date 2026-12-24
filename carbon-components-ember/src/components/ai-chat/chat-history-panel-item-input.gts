/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import IconButton from '../icon-button.gts';
import Checkmark from '../icons/checkmark.ts';
import Close from '../icons/close.ts';
import WarningFilled from '../icons/warning-filled.ts';
import { stopKey } from '../../utils/keyboard.ts';
import { textDefaults } from '../../utils/translator.ts';
import './chat-history.scss';

import type Owner from '@ember/owner';
import type { IconButtonSignature } from '../icon-button.gts';

export interface ChatHistoryPanelItemInputSignature {
  Element: HTMLDivElement;
  Args: {
    /** The name the field starts with. */
    value?: string;
    /** The field's placeholder text. */
    placeholder?: string;
    /** Text read by a screen reader when visiting the input. Defaults to `'Chat name'`. */
    labelText?: string;
    /** Defaults to `'Cancel'`. */
    cancelLabel?: string;
    /** Defaults to `'Save'`. */
    saveLabel?: string;
    /** How the cancel and save buttons' tooltips line up with them. Defaults to `top`. */
    tooltipAlignment?: IconButtonSignature['Args']['align'];
    /** `true` to mark the field invalid, showing `@invalidMessage`. */
    invalid?: boolean;
    /** The text shown under the field while `@invalid` is `true`. */
    invalidMessage?: string;
    /** Id of the parent `ChatHistoryPanelItem`, threaded through to every callback. */
    itemId?: string;
    /** Called with the new value on every edit. */
    onChange?: (value: string) => void;
    /**
     * Called when renaming is cancelled, by the cancel button, Escape, or
     * Enter or focus leaving the field with nothing to save.
     */
    onCancel?: () => void;
    /**
     * Called with the new name when it's saved, by the save button, Enter or
     * focus leaving the field, once the name has changed and `@invalid` isn't
     * set.
     */
    onSave?: (newName: string) => void;
  };
}

/**
 * Rename input swapped in for a `ChatHistoryPanelItem` while `@rename` is
 * set: a text field plus cancel/save icon buttons, auto-focused and
 * selected on mount. Saves/cancels on Enter/Escape, and on blur (unless a
 * cancel/save button click already triggered one).
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-history-panel-item-input`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-history).
 */
export default class ChatHistoryPanelItemInput extends Component<ChatHistoryPanelItemInputSignature> {
  defaultText = textDefaults(this, 'ai-chat.chat-history-panel-item-input', {
    'cancel-label': 'Cancel',
    'label-text': 'Chat name',
    'save-label': 'Save',
  });

  @tracked value: string;

  constructor(owner: Owner, args: ChatHistoryPanelItemInputSignature['Args']) {
    super(owner, args);
    this.value = args.value ?? '';
  }
  @tracked valueChanged = false;
  initialValue = this.args.value ?? '';
  actionTriggered = false;

  get canSave() {
    return this.valueChanged && !this.args.invalid;
  }

  handleInput = (event: Event) => {
    this.value = (event.target as HTMLInputElement).value;
    this.valueChanged = this.value !== this.initialValue;
    this.args.onChange?.(this.value);
  };

  handleCancel = () => {
    this.actionTriggered = true;
    this.args.onCancel?.();
  };

  handleSave = () => {
    if (!this.canSave) {
      return;
    }

    this.actionTriggered = true;
    this.args.onSave?.(this.value);
  };

  handleKeydown = (event: KeyboardEvent) => {
    if (event.key === 'Escape') {
      stopKey(event);
      this.handleCancel();
    } else if (event.key === 'Enter') {
      if (this.canSave) {
        this.handleSave();
      } else {
        this.handleCancel();
      }
    }
  };

  handleFocusOut = (event: FocusEvent) => {
    if (this.actionTriggered) {
      this.actionTriggered = false;

      return;
    }

    const related = event.relatedTarget as Node | null;
    const container = event.currentTarget;

    if (related && container instanceof Node && container.contains(related)) {
      return;
    }

    // Deferred to a microtask: a `focusout` here isn't always a genuine
    // user-driven blur - removing this component's DOM (e.g. a host
    // flipping `@rename` back to `false` externally, or a sibling item
    // entering rename mode) also fires a native `focusout` on the
    // still-focused input as a side effect of the removal itself, and it
    // can do so *synchronously from within the very render transaction*
    // that's already updating this component's backing state. Calling
    // `handleSave`/`handleCancel` (which write tracked state) immediately
    // from inside that transaction would write to state already read
    // earlier in the same computation and trip Ember's backtracking-
    // rerender assertion. A microtask guarantees this only ever runs once
    // the current render transaction (whatever triggered it) has fully
    // settled, regardless of exactly when the removal itself completes.
    void Promise.resolve().then(() => {
      if (this.isDestroying || this.isDestroyed) {
        return;
      }

      if (this.canSave) {
        this.handleSave();
      } else {
        this.handleCancel();
      }
    });
  };

  focusAndSelect = modifier((element: HTMLInputElement) => {
    requestAnimationFrame(() => {
      element.focus();
      element.select();
    });
  });

  <template>
    <div
      class="cds-aichat-history-panel-item-input
        {{if @invalid 'cds-aichat-history-panel-item-input--invalid'}}"
      {{on "focusout" this.handleFocusOut}}
      ...attributes
    >
      <div class="cds-aichat-history-panel-item-input__field">
        <div class="cds-aichat-history-panel-item-input__row">
          <input
            type="text"
            placeholder={{@placeholder}}
            value={{this.value}}
            aria-label={{or @labelText (this.defaultText "label-text")}}
            data-invalid={{if @invalid ""}}
            {{on "input" this.handleInput}}
            {{on "keydown" this.handleKeydown}}
            {{this.focusAndSelect}}
          />
          <div class="cds-aichat-history-panel-item-input__actions">
            <IconButton
              @kind="ghost"
              @label={{or @cancelLabel (this.defaultText "cancel-label")}}
              @align={{or @tooltipAlignment "top"}}
              @size="sm"
              class="cds-aichat-history-panel-item-input__cancel"
              {{on "click" this.handleCancel}}
            >
              <Close @size="16" />
            </IconButton>
            <IconButton
              @kind="ghost"
              @label={{or @saveLabel (this.defaultText "save-label")}}
              @align={{or @tooltipAlignment "top"}}
              @size="sm"
              @disabled={{not this.canSave}}
              class="cds-aichat-history-panel-item-input__save"
              {{on "click" this.handleSave}}
            >
              <Checkmark @size="16" />
            </IconButton>
          </div>
        </div>
        {{#if (and @invalid @invalidMessage)}}
          <div class="cds-aichat-history-panel-item-input__invalid-message">
            <div
              class="cds-aichat-history-panel-item-input__invalid-message-text"
            >{{@invalidMessage}}</div>
            <WarningFilled @size="16" />
          </div>
        {{/if}}
      </div>
    </div>
  </template>
}
