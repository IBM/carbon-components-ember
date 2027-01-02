# Form

`Form` renders a `<form class="cds--form">` around its contents. Any attributes go to the `<form>`, so handle submission with `{{on "submit"}}` and name it with `aria-label`. Build the form from the field components, such as `TextInput` and `Select`, and group related ones in a `FormGroup`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/form.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/form/usage) | [Accessibility](https://www.carbondesignsystem.com/components/form/accessibility)

```js
import { Form } from 'carbon-components-ember/components';
```

## Validation

The browser holds back a form with an invalid field, such as an empty `required` one, and shows its own message. To show Carbon's instead, put `novalidate` on the `Form` and check the values in your `submit` handler. Give each field that fails, a `TextInput` for example, `@invalid` and `@invalidText`, then focus the first one, as the browser would.

## Resetting

A `type="reset"` button puts text fields, checkboxes, radio buttons, each `Select`, sliders, and date and time pickers back to their default, or to the `@value` you pass. `Dropdown`, `ComboBox`, `MultiSelect`, `FilterableMultiSelect` and `Toggle` keep what's chosen, and so do the values you keep yourself. Set those back in a `reset` handler on the `Form`.

## Blocks

- default block: Provide children to be rendered inside of the `<form>` element

## Element

`...attributes` are applied to `HTMLFormElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Form` renders a `<form>` and the controls in it: a search, text inputs, selects, checkboxes, radio buttons and more, some grouped in `FormGroup`s.

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Checkbox,
  ComboBox,
  DatePicker,
  Dropdown,
  FileUploader,
  FilterableMultiSelect,
  Form,
  FormGroup,
  MultiSelect,
  NumberInput,
  PasswordInput,
  RadioButtonGroup,
  Search,
  Select,
  Stack,
  TextArea,
  TextInput,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';

type Size = 'xs' | 'sm' | 'md' | 'lg';

type StoryArgs = {
  className?: string;
  skeleton?: boolean;
  showInModal?: boolean;
  size?: Size;
  aiLabel?: boolean;
  revertActive?: boolean;
  disabled?: boolean;
  readOnly?: boolean;
  invalid?: boolean;
  invalidText?: string;
  warn?: boolean;
  warnText?: string;
  onSubmit?: (event: SubmitEvent) => void;
};

const ITEMS = [
  {
    id: 'option-0',
    text: 'Lorem, ipsum dolor sit amet consectetur adipisicing elit.',
  },
  { id: 'option-1', text: 'Option 1' },
  { id: 'option-2', text: 'Option 2' },
  { id: 'option-3', text: 'Option 3 - a disabled item', disabled: true },
  { id: 'option-4', text: 'Option 4' },
  { id: 'option-5', text: 'Option 5' },
];

const ACCEPT = ['.pdf', '.png', '.jpg', '.fig', '.sketch'];

const noop = () => {};

const WORKSPACE = ITEMS[1];

const PROJECT_TYPE = ITEMS[2];

const itemText = (item: { text: string } | null | undefined) =>
  item ? item.text : '';

const PASSWORD_PATTERN = '(?=.*\\d)(?=.*[a-z])(?=.*[A-Z]).{6,}';

const PASSWORD_INVALID_TEXT =
  'Your password must be at least 6 characters as well as contain at least one uppercase, one lowercase, and one number.';

// React clamps `xs`, which only TextInput, Select and Search have, to `sm`.
const listBoxSize = (size?: Size) => (size === 'xs' ? 'sm' : size);

// The AI label React's demo attaches to every control.
const DecoratorLabel: TOC<{
  Args: {
    AILabel: WithBoundArgs<typeof AILabel, 'size'>;
    revertActive?: boolean;
  };
}> = <template>
  <@AILabel @align="bottom-start" @revertActive={{@revertActive}} as |label|>
    <ExplainedLabel @label={{label}} />
  </@AILabel>
</template>;

// The form's controls, as React's `FormDemo` renders them. A control gets
// `<:decorator>` only while `@aiLabel` is on, so none leaves room for a label
// that isn't there.
const Fields: TOC<{
  Args: { args: StoryArgs; closeModal?: () => void };
}> = <template>
  {{#let (listBoxSize @args.size) as |lbSize|}}
    <Stack @gap={{5}}>
      <Search
        @id="search-members"
        @labelText="Search members"
        placeholder="e.g. Jane Smith"
        @size={{@args.size}}
        @disabled={{@args.disabled}}
      />

      <div class="form-story__row">
        <div class="form-story__col">
          {{#if @args.aiLabel}}
            <TextInput
              @id="project-name"
              @labelText="Project name"
              @helperText="Short, descriptive project name."
              placeholder="e.g. Carbon Design System"
              @size={{@args.size}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            >
              <:decorator as |AILabel|>
                <DecoratorLabel
                  @AILabel={{AILabel}}
                  @revertActive={{@args.revertActive}}
                />
              </:decorator>
            </TextInput>
          {{else}}
            <TextInput
              @id="project-name"
              @labelText="Project name"
              @helperText="Short, descriptive project name."
              placeholder="e.g. Carbon Design System"
              @size={{@args.size}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            />
          {{/if}}
        </div>
        <div class="form-story__col">
          {{#if @args.aiLabel}}
            <TextInput
              @id="project-id"
              @labelText="Project ID"
              @helperText="Lowercase letters, numbers, hyphens only."
              placeholder="e.g. carbon-design-system"
              @size={{@args.size}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            >
              <:decorator as |AILabel|>
                <DecoratorLabel
                  @AILabel={{AILabel}}
                  @revertActive={{@args.revertActive}}
                />
              </:decorator>
            </TextInput>
          {{else}}
            <TextInput
              @id="project-id"
              @labelText="Project ID"
              @helperText="Lowercase letters, numbers, hyphens only."
              placeholder="e.g. carbon-design-system"
              @size={{@args.size}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            />
          {{/if}}
        </div>
      </div>

      <div class="form-story__row">
        <div class="form-story__col">
          {{#if @args.aiLabel}}
            <Dropdown
              @id="workspace"
              @titleText="Workspace"
              @helperText="Workspace this project belongs to."
              @initialSelectedItem={{WORKSPACE}}
              @label="Select workspace"
              @items={{ITEMS}}
              @itemToString={{itemText}}
              @size={{lbSize}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            >
              <:decorator as |AILabel|>
                <DecoratorLabel
                  @AILabel={{AILabel}}
                  @revertActive={{@args.revertActive}}
                />
              </:decorator>
            </Dropdown>
          {{else}}
            <Dropdown
              @id="workspace"
              @titleText="Workspace"
              @helperText="Workspace this project belongs to."
              @initialSelectedItem={{WORKSPACE}}
              @label="Select workspace"
              @items={{ITEMS}}
              @itemToString={{itemText}}
              @size={{lbSize}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            />
          {{/if}}
        </div>
        <div class="form-story__col">
          {{#if @args.aiLabel}}
            <ComboBox
              @id="project-lead"
              @items={{ITEMS}}
              @itemToString={{itemText}}
              @titleText="Project lead"
              @helperText="Start typing to find a team member."
              placeholder="Search members..."
              @size={{lbSize}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            >
              <:decorator as |AILabel|>
                <DecoratorLabel
                  @AILabel={{AILabel}}
                  @revertActive={{@args.revertActive}}
                />
              </:decorator>
            </ComboBox>
          {{else}}
            <ComboBox
              @id="project-lead"
              @items={{ITEMS}}
              @itemToString={{itemText}}
              @titleText="Project lead"
              @helperText="Start typing to find a team member."
              placeholder="Search members..."
              @size={{lbSize}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            />
          {{/if}}
        </div>
      </div>

      {{#if @args.aiLabel}}
        <MultiSelect
          @id="team-members"
          @titleText="Team members"
          @label="Select members"
          @helperText="Everyone who will have access."
          @items={{ITEMS}}
          @itemToString={{itemText}}
          @selectionFeedback="top-after-reopen"
          @size={{lbSize}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        >
          <:decorator as |AILabel|>
            <DecoratorLabel
              @AILabel={{AILabel}}
              @revertActive={{@args.revertActive}}
            />
          </:decorator>
        </MultiSelect>
      {{else}}
        <MultiSelect
          @id="team-members"
          @titleText="Team members"
          @label="Select members"
          @helperText="Everyone who will have access."
          @items={{ITEMS}}
          @itemToString={{itemText}}
          @selectionFeedback="top-after-reopen"
          @size={{lbSize}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        />
      {{/if}}

      <div class="form-story__row form-story__row--dates">
        <div class="form-story__date-range">
          <DatePicker
            @datePickerType="range"
            @readOnly={{@args.readOnly}}
            as |Input|
          >
            {{#if @args.aiLabel}}
              <Input
                @id="start-date"
                placeholder="mm/dd/yyyy"
                @labelText="Start date"
                @helperText="Active work begins."
                @size={{lbSize}}
                @disabled={{@args.disabled}}
                @invalid={{@args.invalid}}
                @invalidText={{@args.invalidText}}
                @warn={{@args.warn}}
                @warnText={{@args.warnText}}
              >
                <:decorator as |AILabel|>
                  <DecoratorLabel
                    @AILabel={{AILabel}}
                    @revertActive={{@args.revertActive}}
                  />
                </:decorator>
              </Input>
              <Input
                @id="end-date"
                placeholder="mm/dd/yyyy"
                @labelText="End date"
                @helperText="Active work ends."
                @size={{lbSize}}
                @disabled={{@args.disabled}}
                @invalid={{@args.invalid}}
                @invalidText={{@args.invalidText}}
                @warn={{@args.warn}}
                @warnText={{@args.warnText}}
              >
                <:decorator as |AILabel|>
                  <DecoratorLabel
                    @AILabel={{AILabel}}
                    @revertActive={{@args.revertActive}}
                  />
                </:decorator>
              </Input>
            {{else}}
              <Input
                @id="start-date"
                placeholder="mm/dd/yyyy"
                @labelText="Start date"
                @helperText="Active work begins."
                @size={{lbSize}}
                @disabled={{@args.disabled}}
                @invalid={{@args.invalid}}
                @invalidText={{@args.invalidText}}
                @warn={{@args.warn}}
                @warnText={{@args.warnText}}
              />
              <Input
                @id="end-date"
                placeholder="mm/dd/yyyy"
                @labelText="End date"
                @helperText="Active work ends."
                @size={{lbSize}}
                @disabled={{@args.disabled}}
                @invalid={{@args.invalid}}
                @invalidText={{@args.invalidText}}
                @warn={{@args.warn}}
                @warnText={{@args.warnText}}
              />
            {{/if}}
          </DatePicker>
        </div>
        <div class="form-story__date-simple">
          <DatePicker
            @datePickerType="simple"
            @readOnly={{@args.readOnly}}
            as |Input|
          >
            {{#if @args.aiLabel}}
              <Input
                @id="deadline"
                placeholder="mm/dd/yyyy"
                @labelText="Deadline"
                @helperText="Final delivery date."
                @size={{lbSize}}
                @disabled={{@args.disabled}}
                @invalid={{@args.invalid}}
                @invalidText={{@args.invalidText}}
                @warn={{@args.warn}}
                @warnText={{@args.warnText}}
              >
                <:decorator as |AILabel|>
                  <DecoratorLabel
                    @AILabel={{AILabel}}
                    @revertActive={{@args.revertActive}}
                  />
                </:decorator>
              </Input>
            {{else}}
              <Input
                @id="deadline"
                placeholder="mm/dd/yyyy"
                @labelText="Deadline"
                @helperText="Final delivery date."
                @size={{lbSize}}
                @disabled={{@args.disabled}}
                @invalid={{@args.invalid}}
                @invalidText={{@args.invalidText}}
                @warn={{@args.warn}}
                @warnText={{@args.warnText}}
              />
            {{/if}}
          </DatePicker>
        </div>
      </div>

      <div class="form-story__row">
        <div class="form-story__col">
          {{#if @args.aiLabel}}
            <NumberInput
              @id="budget"
              @label="Budget"
              @helperText="Total allocated budget."
              @min={{0}}
              @max={{10000000}}
              @defaultValue={{5000}}
              @step={{500}}
              @iconDescription="Adjust budget"
              @size={{lbSize}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            >
              <:decorator as |AILabel|>
                <DecoratorLabel
                  @AILabel={{AILabel}}
                  @revertActive={{@args.revertActive}}
                />
              </:decorator>
            </NumberInput>
          {{else}}
            <NumberInput
              @id="budget"
              @label="Budget"
              @helperText="Total allocated budget."
              @min={{0}}
              @max={{10000000}}
              @defaultValue={{5000}}
              @step={{500}}
              @iconDescription="Adjust budget"
              @size={{lbSize}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            />
          {{/if}}
        </div>
        <div class="form-story__col">
          {{#if @args.aiLabel}}
            <Select
              @id="currency"
              @labelText="Currency"
              @helperText="Currency for the budget above."
              @defaultValue="usd"
              @size={{@args.size}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            >
              <:default as |SelectItem|>
                <SelectItem @value="usd" @text="USD – US Dollar" />
                <SelectItem @value="eur" @text="EUR – Euro" />
                <SelectItem @value="gbp" @text="GBP – British Pound" />
                <SelectItem @value="jpy" @text="JPY – Japanese Yen" />
              </:default>
              <:decorator as |AILabel|>
                <DecoratorLabel
                  @AILabel={{AILabel}}
                  @revertActive={{@args.revertActive}}
                />
              </:decorator>
            </Select>
          {{else}}
            <Select
              @id="currency"
              @labelText="Currency"
              @helperText="Currency for the budget above."
              @defaultValue="usd"
              @size={{@args.size}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
              as |SelectItem|
            >
              <SelectItem @value="usd" @text="USD – US Dollar" />
              <SelectItem @value="eur" @text="EUR – Euro" />
              <SelectItem @value="gbp" @text="GBP – British Pound" />
              <SelectItem @value="jpy" @text="JPY – Japanese Yen" />
            </Select>
          {{/if}}
        </div>
      </div>

      <RadioButtonGroup
        @name="project-visibility"
        @defaultSelected="private"
        @legendText="Visibility"
        @helperText="Who can see and access this project."
        @disabled={{@args.disabled}}
        @readOnly={{@args.readOnly}}
        as |Radio|
      >
        <Radio
          @value="private"
          @id="vis-private"
          @labelText="Private – only invited members"
        />
        <Radio
          @value="internal"
          @id="vis-internal"
          @labelText="Internal – everyone in the org"
        />
        <Radio
          @value="public"
          @id="vis-public"
          @labelText="Public – anyone with the link"
        />
      </RadioButtonGroup>

      {{#if @args.aiLabel}}
        <Dropdown
          @id="project-type"
          @titleText="Project type"
          @helperText="Methodology used for this project."
          @initialSelectedItem={{PROJECT_TYPE}}
          @label="Select type"
          @items={{ITEMS}}
          @itemToString={{itemText}}
          @size={{lbSize}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        >
          <:decorator as |AILabel|>
            <DecoratorLabel
              @AILabel={{AILabel}}
              @revertActive={{@args.revertActive}}
            />
          </:decorator>
        </Dropdown>
        <FilterableMultiSelect
          @id="tags"
          @titleText="Tags"
          @helperText="Labels to categorise and filter this project."
          @placeholder="Filter"
          @items={{ITEMS}}
          @itemToString={{itemText}}
          @selectionFeedback="top-after-reopen"
          @size={{lbSize}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        >
          <:decorator as |AILabel|>
            <DecoratorLabel
              @AILabel={{AILabel}}
              @revertActive={{@args.revertActive}}
            />
          </:decorator>
        </FilterableMultiSelect>
      {{else}}
        <Dropdown
          @id="project-type"
          @titleText="Project type"
          @helperText="Methodology used for this project."
          @initialSelectedItem={{PROJECT_TYPE}}
          @label="Select type"
          @items={{ITEMS}}
          @itemToString={{itemText}}
          @size={{lbSize}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        />
        <FilterableMultiSelect
          @id="tags"
          @titleText="Tags"
          @helperText="Labels to categorise and filter this project."
          @placeholder="Filter"
          @items={{ITEMS}}
          @itemToString={{itemText}}
          @selectionFeedback="top-after-reopen"
          @size={{lbSize}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        />
      {{/if}}

      <FormGroup @legendText="Features">
        <Checkbox
          @id="feat-issues"
          @labelText="Issue tracking"
          @defaultChecked={{true}}
          @disabled={{@args.disabled}}
        />
        <Checkbox
          @id="feat-wiki"
          @labelText="Wiki"
          @defaultChecked={{true}}
          @disabled={{@args.disabled}}
        />
        <Checkbox
          @id="feat-ci"
          @labelText="CI / CD pipeline"
          @disabled={{@args.disabled}}
        />
        <Checkbox
          @id="feat-releases"
          @labelText="Releases"
          @disabled={{@args.disabled}}
        />
      </FormGroup>

      {{#if @args.aiLabel}}
        <TextArea
          @id="project-description"
          @labelText="Description"
          @helperText="Goals and scope of this project."
          placeholder="What is this project about?"
          rows={{4}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        >
          <:decorator as |AILabel|>
            <DecoratorLabel
              @AILabel={{AILabel}}
              @revertActive={{@args.revertActive}}
            />
          </:decorator>
        </TextArea>
        <TextInput
          @id="repo-url"
          @labelText="Repository URL"
          @helperText="Link to an existing Git repository."
          placeholder="https://github.com/org/repo"
          @size={{@args.size}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        >
          <:decorator as |AILabel|>
            <DecoratorLabel
              @AILabel={{AILabel}}
              @revertActive={{@args.revertActive}}
            />
          </:decorator>
        </TextInput>
      {{else}}
        <TextArea
          @id="project-description"
          @labelText="Description"
          @helperText="Goals and scope of this project."
          placeholder="What is this project about?"
          rows={{4}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        />
        <TextInput
          @id="repo-url"
          @labelText="Repository URL"
          @helperText="Link to an existing Git repository."
          placeholder="https://github.com/org/repo"
          @size={{@args.size}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        />
      {{/if}}

      <PasswordInput
        @id="repo-password"
        @labelText="Password"
        @helperText="Must be at least 6 characters and include an uppercase letter, a lowercase letter, and a number."
        placeholder="Enter password"
        @size={{@args.size}}
        @disabled={{@args.disabled}}
        @readOnly={{@args.readOnly}}
        @invalid={{@args.invalid}}
        @invalidText={{PASSWORD_INVALID_TEXT}}
        @warn={{@args.warn}}
        @warnText={{@args.warnText}}
        required
        pattern={{PASSWORD_PATTERN}}
      />

      <FormGroup @legendText="Project assets">
        <FileUploader
          @labelDescription="Max 25 MB per file."
          @buttonLabel="Add files"
          @buttonKind="primary"
          @size="md"
          @filenameStatus="edit"
          @accept={{ACCEPT}}
          @multiple={{true}}
          @disabled={{@args.disabled}}
          @iconDescription="Remove file"
          @name=""
          id="file-assets"
        />
      </FormGroup>

      <Button type="submit" {{on "click" (if @closeModal @closeModal noop)}}>
        Create project
      </Button>
    </Stack>
  {{/let}}
</template>;

const args: StoryArgs = {
  className: 'some-class',
  skeleton: false,
  aiLabel: false,
  revertActive: false,
  showInModal: false,
  size: 'md',
  disabled: false,
  readOnly: false,
  invalid: false,
  invalidText: 'Error message.',
  warn: false,
  warnText: 'Warning message.',
  onSubmit: (...values: unknown[]) => console.log('onSubmit', ...values),
};
const onSubmit = (...values: unknown[]) => console.log('onSubmit', ...values);

const state = trackedObject({ open: false });

const open = () => {
  state.open = true;
};

const close = () => {
  state.open = false;
};

const submit = (event: SubmitEvent) => {
  event.preventDefault();
  onSubmit?.(event);
};

<template>
  <div class="form-story__shell">
    <Form
      aria-label="new project setup"
      class="some-class"
      {{on "submit" submit}}
    >
      <Fields @args={{args}} />
    </Form>
  </div>
</template>

// app/fixtures/ai-label.gts
import { Button } from 'carbon-components-ember/components';
import FolderOpen from 'carbon-components-ember/components/icons/folder-open';
import Folders from 'carbon-components-ember/components/icons/folders';
import View from 'carbon-components-ember/components/icons/view';

import type { TOC } from '@ember/component/template-only';
import type { AILabelSignature } from 'carbon-components-ember/components/ai-label';

export const AIExplanation: TOC<object> = <template>
  <div class="ai-label-explanation">
    <p class="secondary">AI Explained</p>
    <p class="heading">84%</p>
    <p class="secondary bold">Confidence score</p>
    <p class="secondary">
      Lorem ipsum dolor sit amet, di os consectetur adipiscing elit, sed do
      eiusmod tempor incididunt ut fsil labore et dolore magna aliqua.
    </p>
    <hr />
    <p class="secondary">Model type</p>
    <p class="bold">Foundation model</p>
  </div>
</template>;

export const ExplainedLabel: TOC<{
  Args: { label: AILabelSignature['Blocks']['default'][0] };
  Blocks: { default: [] };
}> = <template>
  <@label.Content>
    <AIExplanation />
    {{yield}}
    <@label.Actions>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="View">
        <View />
      </Button>
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription="Open Folder"
      >
        <FolderOpen />
      </Button>
      <Button @kind="ghost" @hasIconOnly={{true}} @iconDescription="Folders">
        <Folders />
      </Button>
      <Button>View details</Button>
    </@label.Actions>
  </@label.Content>
</template>;
```

### With AI Label

The same form with an AI label on 14 of its controls, each in its `decorator` block.

```gts
// As in an example above: StoryArgs, ITEMS, Fields, app/fixtures/ai-label.gts.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Checkbox,
  ComboBox,
  ComposedModal,
  DatePicker,
  DatePickerSkeleton,
  Dropdown,
  DropdownSkeleton,
  FileUploader,
  FilterableMultiSelect,
  Form,
  FormGroup,
  MultiSelect,
  NumberInput,
  NumberInputSkeleton,
  PasswordInput,
  RadioButtonGroup,
  Search,
  SearchSkeleton,
  Select,
  SelectSkeleton,
  Stack,
  TextArea,
  TextAreaSkeleton,
  TextInput,
  TextInputSkeleton,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';

type Size = 'xs' | 'sm' | 'md' | 'lg';

const ACCEPT = ['.pdf', '.png', '.jpg', '.fig', '.sketch'];

const noop = () => {};

const WORKSPACE = ITEMS[1];

const PROJECT_TYPE = ITEMS[2];

const itemText = (item: { text: string } | null | undefined) =>
  item ? item.text : '';

const PASSWORD_PATTERN = '(?=.*\\d)(?=.*[a-z])(?=.*[A-Z]).{6,}';

const PASSWORD_INVALID_TEXT =
  'Your password must be at least 6 characters as well as contain at least one uppercase, one lowercase, and one number.';

// React clamps `xs`, which only TextInput, Select and Search have, to `sm`.
const listBoxSize = (size?: Size) => (size === 'xs' ? 'sm' : size);

// The AI label React's demo attaches to every control.
const DecoratorLabel: TOC<{
  Args: {
    AILabel: WithBoundArgs<typeof AILabel, 'size'>;
    revertActive?: boolean;
  };
}> = <template>
  <@AILabel @align="bottom-start" @revertActive={{@revertActive}} as |label|>
    <ExplainedLabel @label={{label}} />
  </@AILabel>
</template>;

// What React's demo shows in place of the controls while `skeleton` is on.
const SkeletonFields: TOC<object> = <template>
  <Stack @gap={{5}}>
    <SearchSkeleton />
    <div class="form-story__row">
      <div class="form-story__col"><TextInputSkeleton
          id="skeleton-project-name"
        /></div>
      <div class="form-story__col"><TextInputSkeleton
          id="skeleton-project-id"
        /></div>
    </div>
    <div class="form-story__row">
      <div class="form-story__col"><DropdownSkeleton /></div>
      <div class="form-story__col"><DropdownSkeleton /></div>
    </div>
    <DropdownSkeleton />
    <div class="form-story__row form-story__row--dates">
      <div class="form-story__date-range"><DatePickerSkeleton
          @range={{true}}
        /></div>
      <div class="form-story__date-simple"><DatePickerSkeleton /></div>
    </div>
    <div class="form-story__row">
      <div class="form-story__col"><NumberInputSkeleton /></div>
      <div class="form-story__col"><SelectSkeleton
          id="skeleton-currency"
        /></div>
    </div>
    <DropdownSkeleton />
    <DropdownSkeleton />
    <TextAreaSkeleton />
    <div class="form-story__row">
      <div class="form-story__col"><TextInputSkeleton
          id="skeleton-repo"
        /></div>
      <div class="form-story__col"><TextInputSkeleton
          id="skeleton-password"
        /></div>
    </div>
  </Stack>
</template>;

const renderForm = (args: StoryArgs) => {
  const state = trackedObject({ open: false });

  const open = () => {
    state.open = true;
  };

  const close = () => {
    state.open = false;
  };

  const submit = (event: SubmitEvent) => {
    event.preventDefault();
    args.onSubmit?.(event);
  };

  return <template>
    {{#if args.showInModal}}
      <Button {{on "click" open}}>Open form</Button>
      <ComposedModal
        @open={{state.open}}
        @onClose={{close}}
        as |ModalHeader ModalBody ModalFooter|
      >
        <ModalHeader @title="Create project" />
        <ModalBody @hasScrollingContent={{true}}>
          <div class="form-story__modal-body">
            <Form
              aria-label="new project setup"
              class={{args.className}}
              {{on "submit" submit}}
            >
              {{#if args.skeleton}}
                <SkeletonFields />
              {{else}}
                <Fields @args={{args}} @closeModal={{close}} />
              {{/if}}
            </Form>
          </div>
        </ModalBody>
        <ModalFooter
          @primaryButtonText="Create project"
          @secondaryButtonText="Cancel"
          @onRequestClose={{close}}
          @onRequestSubmit={{close}}
        />
      </ComposedModal>
    {{else}}
      <div class="form-story__shell">
        <Form
          aria-label="new project setup"
          class={{args.className}}
          {{on "submit" submit}}
        >
          {{#if args.skeleton}}
            <SkeletonFields />
          {{else}}
            <Fields @args={{args}} />
          {{/if}}
        </Form>
      </div>
    {{/if}}
  </template>;
};

const args: StoryArgs = {
  className: 'some-class',
  skeleton: false,
  aiLabel: true,
  revertActive: false,
  showInModal: false,
  size: 'md',
  disabled: false,
  readOnly: false,
  invalid: false,
  invalidText: 'Error message.',
  warn: false,
  warnText: 'Warning message.',
  onSubmit: (...values: unknown[]) => console.log('onSubmit', ...values),
};

const Story = ((args) => renderForm({ ...args, size: 'md' }))(args);

<template><Story /></template>
```

### Skeleton

```gts
// As in an example above: SkeletonFields.

import { trackedObject } from '@ember/reactive/collections';
import {
  DatePickerSkeleton,
  DropdownSkeleton,
  Form,
  NumberInputSkeleton,
  SearchSkeleton,
  SelectSkeleton,
  Stack,
  TextAreaSkeleton,
  TextInputSkeleton,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

const onSubmit = (...values: unknown[]) => console.log('onSubmit', ...values);

const state = trackedObject({ open: false });

const open = () => {
  state.open = true;
};

const close = () => {
  state.open = false;
};

const submit = (event: SubmitEvent) => {
  event.preventDefault();
  onSubmit?.(event);
};

<template>
  <div class="form-story__shell">
    <Form
      aria-label="new project setup"
      class="some-class"
      {{on "submit" submit}}
    >
      <SkeletonFields />
    </Form>
  </div>
</template>
```

### Show in Modal

```gts
// As in an example above: StoryArgs, ITEMS, Fields, app/fixtures/ai-label.gts.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  Checkbox,
  ComboBox,
  ComposedModal,
  DatePicker,
  Dropdown,
  FileUploader,
  FilterableMultiSelect,
  Form,
  FormGroup,
  MultiSelect,
  NumberInput,
  PasswordInput,
  RadioButtonGroup,
  Search,
  Select,
  Stack,
  TextArea,
  TextInput,
} from 'carbon-components-ember/components';
import { ExplainedLabel } from '../fixtures/ai-label.gts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';

type Size = 'xs' | 'sm' | 'md' | 'lg';

const ACCEPT = ['.pdf', '.png', '.jpg', '.fig', '.sketch'];

const noop = () => {};

const WORKSPACE = ITEMS[1];

const PROJECT_TYPE = ITEMS[2];

const itemText = (item: { text: string } | null | undefined) =>
  item ? item.text : '';

const PASSWORD_PATTERN = '(?=.*\\d)(?=.*[a-z])(?=.*[A-Z]).{6,}';

const PASSWORD_INVALID_TEXT =
  'Your password must be at least 6 characters as well as contain at least one uppercase, one lowercase, and one number.';

// React clamps `xs`, which only TextInput, Select and Search have, to `sm`.
const listBoxSize = (size?: Size) => (size === 'xs' ? 'sm' : size);

// The AI label React's demo attaches to every control.
const DecoratorLabel: TOC<{
  Args: {
    AILabel: WithBoundArgs<typeof AILabel, 'size'>;
    revertActive?: boolean;
  };
}> = <template>
  <@AILabel @align="bottom-start" @revertActive={{@revertActive}} as |label|>
    <ExplainedLabel @label={{label}} />
  </@AILabel>
</template>;

const args: StoryArgs = {
  className: 'some-class',
  skeleton: false,
  aiLabel: false,
  revertActive: false,
  showInModal: true,
  size: 'md',
  disabled: false,
  readOnly: false,
  invalid: false,
  invalidText: 'Error message.',
  warn: false,
  warnText: 'Warning message.',
  onSubmit: (...values: unknown[]) => console.log('onSubmit', ...values),
};
const onSubmit = (...values: unknown[]) => console.log('onSubmit', ...values);

const state = trackedObject({ open: false });

const open = () => {
  state.open = true;
};

const close = () => {
  state.open = false;
};

const submit = (event: SubmitEvent) => {
  event.preventDefault();
  onSubmit?.(event);
};

<template>
  <Button {{on "click" open}}>Open form</Button>
  <ComposedModal
    @open={{state.open}}
    @onClose={{close}}
    as |ModalHeader ModalBody ModalFooter|
  >
    <ModalHeader @title="Create project" />
    <ModalBody @hasScrollingContent={{true}}>
      <div class="form-story__modal-body">
        <Form
          aria-label="new project setup"
          class="some-class"
          {{on "submit" submit}}
        >
          <Fields @args={{args}} @closeModal={{close}} />
        </Form>
      </div>
    </ModalBody>
    <ModalFooter
      @primaryButtonText="Create project"
      @secondaryButtonText="Cancel"
      @onRequestClose={{close}}
      @onRequestSubmit={{close}}
    />
  </ComposedModal>
</template>
```
