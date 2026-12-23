/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import Button from '../button.gts';
import Checkbox from '../checkbox.gts';
import Markdown from './markdown.gts';
import Close from '../icons/close.ts';
import { textDefaults } from '../../utils/translator.ts';
import './feedback.scss';
import './markdown.scss';

export type FeedbackDetails = {
  text?: string;
  selectedCategories?: string[];
};

export interface FeedbackSignature {
  Element: HTMLDivElement;
  Args: {
    /** Whether the feedback panel is expanded. */
    isOpen?: boolean;
    /** Renders every control disabled/non-interactive without dimming the panel. */
    isReadonly?: boolean;
    /** Seeds (and, on identity change, resets) the text area and selected categories. */
    initialValues?: FeedbackDetails | null;
    /** The most characters the text area takes. */
    maxLength?: number;
    /** Defaults to `'Provide additional feedback'`. */
    title?: string;
    /** Shown only when `@showBody` is `true`. Defaults to `'What do you think of this response?'`. */
    body?: string;
    /** Toggle-able category chips. */
    categories?: string[];
    /** Rendered through `Markdown` below the categories/text area. */
    disclaimer?: string;
    /**
     * Label for a checkbox gating the submit button. When set, submit starts
     * disabled until the checkbox is checked; when omitted, no checkbox
     * renders and submit is enabled from the start (matching upstream).
     */
    disclaimerCheckbox?: string;
    /** Defaults to `'Provide additional feedback...'`. */
    placeholder?: string;
    /** Defaults to `'Submit'`. */
    primaryLabel?: string;
    /** Defaults to `'Feedback categories'`. */
    categoriesLabel?: string;
    /** `true` to show the text area for written feedback. */
    showTextArea?: boolean;
    /** `true` to show `@body` under the title. */
    showBody?: boolean;
    /** The id of the panel. Defaults to a generated one. */
    id?: string;
    /** Called with the feedback details, the selected categories and the text, when the submit button is clicked. */
    onSubmit?: (details: FeedbackDetails) => void;
    /** Called when the panel's close button is clicked. */
    onClose?: () => void;
  };
}

/**
 * Panel requesting free-text and/or categorized feedback on a chat
 * response, typically opened from a `FeedbackButtons` thumbs-down click.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-feedback`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/feedback).
 *
 * Category chips are plain `<button>`s styled to match upstream's
 * `cds-selectable-tag` (no `SelectableTag` component exists in this addon —
 * Carbon React's own `Tag` has no selectable variant either), not a shared
 * component. The disclaimer renders through this port's own `Markdown`
 * component, matching upstream's use of its sibling `cds-aichat-markdown`.
 */
export default class Feedback extends Component<FeedbackSignature> {
  defaultText = textDefaults(this, 'ai-chat.feedback', {
    body: 'What do you think of this response?',
    'categories-label': 'Feedback categories',
    close: 'Close',
    placeholder: 'Provide additional feedback...',
    'primary-label': 'Submit',
    title: 'Provide additional feedback',
  });

  @tracked textInput = '';
  @tracked selectedCategories: string[] = [];
  @tracked disclaimerChecked = false;

  guid = guidFor(this);

  get id() {
    return this.args.id ?? `cds-aichat-feedback-${this.guid}`;
  }

  get isSubmitDisabled() {
    if (this.args.isReadonly) {
      return true;
    }

    return Boolean(this.args.disclaimerCheckbox) && !this.disclaimerChecked;
  }

  // Seeds the text area and selected categories from `@initialValues`, and
  // resets them on any later identity change — wired below via
  // `watchInitialValues`, a real modifier, so this fires on initial render
  // too (unlike `@ember/render-modifiers`' `did-update`, which never does).
  applyInitialValues() {
    const values = this.args.initialValues;

    this.textInput = values?.text ?? '';
    this.selectedCategories = [...(values?.selectedCategories ?? [])];
    this.disclaimerChecked = false;
  }

  watchInitialValues = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [FeedbackDetails | null | undefined] };
  }>((_element, [initialValues]) => {
    // Destructuring it re-runs the modifier when it changes;
    // applyInitialValues() reads it from this.args.
    void initialValues;
    this.applyInitialValues();
  });

  handleTextInput = (event: Event) => {
    this.textInput = (event.currentTarget as HTMLTextAreaElement).value;
  };

  // A plain `{{this.textInput}}` child-text mustache only sets the
  // textarea's *initial* value — once a user types, the browser detaches
  // the live `.value` from further child-content re-renders, so a later
  // `@initialValues` reset would silently leave the stale typed text on
  // screen even though `this.textInput` was updated internally. Write
  // `.value` imperatively instead, same technique as PromptLine's
  // `syncContent` modifier.
  syncTextInput = modifier<{
    Element: HTMLTextAreaElement;
    Args: { Positional: [string] };
  }>((element, [value]) => {
    if (element.value !== value) {
      element.value = value;
    }
  });

  isCategorySelected = (category: string) => {
    return this.selectedCategories.includes(category);
  };

  toggleCategory = (category: string) => {
    if (this.args.isReadonly) {
      return;
    }

    this.selectedCategories = this.selectedCategories.includes(category)
      ? this.selectedCategories.filter((c) => c !== category)
      : [...this.selectedCategories, category];
  };

  handleDisclaimerCheckboxChange = (
    _event: Event,
    { checked }: { checked: boolean },
  ) => {
    this.disclaimerChecked = checked;
  };

  handleSubmit = () => {
    this.args.onSubmit?.({
      text: this.textInput,
      selectedCategories: this.selectedCategories,
    });
  };

  handleClose = () => {
    this.args.onClose?.();
  };

  <template>
    <div
      id={{this.id}}
      class="cds-aichat-feedback"
      {{this.watchInitialValues @initialValues}}
      ...attributes
    >
      <div
        class="cds-aichat-feedback__container
          {{unless @isOpen 'cds-aichat-feedback__container--closed'}}"
      >
        <div class="cds-aichat-feedback__close">
          <Button
            @kind="ghost"
            @hasIconOnly={{true}}
            @iconDescription={{this.defaultText "close"}}
            @size="lg"
            @disabled={{@isReadonly}}
            {{on "click" this.handleClose}}
          >
            <Close @size="16" />
          </Button>
        </div>
        <div class="cds-aichat-feedback__title-row">
          <div class="cds-aichat-feedback__title">
            {{~or @title (this.defaultText "title")~}}
          </div>
        </div>
        <div class="cds-aichat-feedback__body-content">
          <div class="cds-aichat-feedback__prompt-categories">
            {{#if @showBody}}
              <div class="cds-aichat-feedback__prompt">
                {{~or @body (this.defaultText "body")~}}
              </div>
            {{/if}}
            {{#if @categories.length}}
              <div
                class="cds-aichat-feedback__tag-list"
                role="group"
                aria-label={{or
                  @categoriesLabel
                  (this.defaultText "categories-label")
                }}
              >
                {{#each @categories as |category|}}
                  <button
                    type="button"
                    class="cds-aichat-feedback__tag
                      {{if
                        (this.isCategorySelected category)
                        'cds-aichat-feedback__tag--selected'
                      }}"
                    disabled={{@isReadonly}}
                    {{on "click" (fn this.toggleCategory category)}}
                  >
                    {{~category~}}
                  </button>
                {{/each}}
              </div>
            {{/if}}
          </div>
          <div class="cds-aichat-feedback__text">
            {{#if @showTextArea}}
              <div class="cds-aichat-feedback__input">
                <textarea
                  id="{{this.id}}-text-area"
                  class="cds-aichat-feedback__text-area"
                  disabled={{@isReadonly}}
                  placeholder={{or
                    @placeholder
                    (this.defaultText "placeholder")
                  }}
                  rows="3"
                  maxlength={{@maxLength}}
                  {{on "input" this.handleTextInput}}
                  {{this.syncTextInput this.textInput}}
                ></textarea>
              </div>
            {{/if}}
            {{#if @disclaimer}}
              <div class="cds-aichat-feedback__disclaimer">
                <Markdown @markdown={{@disclaimer}} />
              </div>
            {{/if}}
          </div>
          {{#if @disclaimerCheckbox}}
            <Checkbox
              @className="cds-aichat-feedback__disclaimer-checkbox"
              @disabled={{@isReadonly}}
              @checked={{this.disclaimerChecked}}
              @onChange={{this.handleDisclaimerCheckboxChange}}
              @labelText={{@disclaimerCheckbox}}
            />
          {{/if}}
        </div>
        <div class="cds-aichat-feedback__buttons">
          <div class="cds-aichat-feedback__submit">
            <Button
              @kind="primary"
              @size="lg"
              @disabled={{this.isSubmitDisabled}}
              {{on "click" this.handleSubmit}}
            >
              {{~or @primaryLabel (this.defaultText "primary-label")~}}
            </Button>
          </div>
        </div>
      </div>
    </div>
  </template>
}
