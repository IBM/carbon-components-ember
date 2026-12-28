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
import SelectableTag from '../selectable-tag.gts';
import TextArea from '../text-area.gts';
import Markdown from './markdown.gts';
import Close from '../icons/close.ts';
import { textDefaults } from '../../utils/translator.ts';
import './feedback.scss';
import './markdown.scss';
import './rounded.scss';

export type FeedbackDetails = {
  text?: string;
  selectedCategories?: string[];
};

export interface FeedbackSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Whether the feedback panel is expanded.
     * @default false
     */
    isOpen?: boolean;
    /**
     * Renders every control disabled/non-interactive without dimming the panel.
     * @default false
     */
    isReadonly?: boolean;
    /** Seeds (and, on identity change, resets) the text area and selected categories. */
    initialValues?: FeedbackDetails | null;
    /** The most characters the text area takes. */
    maxLength?: number;
    /**
     * The panel's title, which also names the text area.
     * @default 'Provide additional feedback'
     */
    title?: string;
    /**
     * Shown only when `@showBody` is `true`.
     * @default 'What do you think of this response?'
     */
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
    /**
     * The text shown while the text area is empty.
     * @default 'Provide additional feedback...'
     */
    placeholder?: string;
    /**
     * The submit button's text.
     * @default 'Submit'
     */
    primaryLabel?: string;
    /**
     * The accessible name of the group of `@categories`.
     * @default 'Feedback categories'
     */
    categoriesLabel?: string;
    /**
     * `true` to show the text area for written feedback.
     * @default false
     */
    showTextArea?: boolean;
    /**
     * `true` to show `@body` under the title.
     * @default false
     */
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
  // The `@initialValues` last applied.
  private appliedValues?: FeedbackDetails | null;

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
    // It also re-runs when the same object is set again, which keeps what was
    // typed.
    if (initialValues === this.appliedValues) {
      return;
    }

    this.appliedValues = initialValues;
    this.applyInitialValues();
  });

  handleTextInput = (event: Event) => {
    this.textInput = (event.currentTarget as HTMLTextAreaElement).value;
  };

  isCategorySelected = (category: string) => {
    return this.selectedCategories.includes(category);
  };

  toggleCategory = (category: string, selected: boolean) => {
    this.selectedCategories = selected
      ? [...this.selectedCategories, category]
      : this.selectedCategories.filter((c) => c !== category);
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
        <div class="cds-aichat-feedback__close" data-rounded="top-right">
          <Button
            @kind="ghost"
            @hasIconOnly={{true}}
            @iconDescription={{this.defaultText "close"}}
            @size="lg"
            @tooltipAlignment="end"
            @disabled={{@isReadonly}}
            {{on "click" this.handleClose}}
          >
            <Close @size="16" />
          </Button>
        </div>
        <div class="cds-aichat-feedback__title-row">
          <div id="{{this.id}}-title" class="cds-aichat-feedback__title">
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
                {{#each @categories key="@identity" as |category|}}
                  <SelectableTag
                    @size="md"
                    @text={{category}}
                    @selected={{this.isCategorySelected category}}
                    @disabled={{@isReadonly}}
                    @onChange={{fn this.toggleCategory category}}
                    class="cds-aichat-feedback__tag"
                  />
                {{/each}}
              </div>
            {{/if}}
          </div>
          <div class="cds-aichat-feedback__text">
            {{#if @showTextArea}}
              <div class="cds-aichat-feedback__input">
                <TextArea
                  @id="{{this.id}}-text-area"
                  @value={{this.textInput}}
                  @disabled={{@isReadonly}}
                  class="cds-aichat-feedback__text-area"
                  placeholder={{or
                    @placeholder
                    (this.defaultText "placeholder")
                  }}
                  rows="3"
                  aria-labelledby="{{this.id}}-title"
                  maxlength={{@maxLength}}
                  {{on "input" this.handleTextInput}}
                />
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
          <div class="cds-aichat-feedback__submit" data-rounded="bottom-right">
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
