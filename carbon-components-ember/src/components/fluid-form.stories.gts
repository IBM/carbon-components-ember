import { trackedObject } from '@ember/reactive/collections';
import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import { items, itemToString } from '#storybook/fixtures/fluid-list-box.ts';
import Button from './button.gts';
import Checkbox from './checkbox.gts';
import ComposedModal from './composed-modal.gts';
import FileUploader from './file-uploader.gts';
import FluidComboBoxSkeleton from './fluid-combo-box-skeleton.gts';
import FluidDatePickerSkeleton from './fluid-date-picker-skeleton.gts';
import FluidDropdownSkeleton from './fluid-dropdown-skeleton.gts';
import FluidMultiSelectSkeleton from './fluid-multi-select-skeleton.gts';
import FluidForm from './fluid-form.gts';
import FluidNumberInputSkeleton from './fluid-number-input-skeleton.gts';
import FluidSearchSkeleton from './fluid-search-skeleton.gts';
import FluidSelectSkeleton from './fluid-select-skeleton.gts';
import FluidTextAreaSkeleton from './fluid-text-area-skeleton.gts';
import FluidTextInputSkeleton from './fluid-text-input-skeleton.gts';
import FormGroup from './form-group.gts';
import RadioButtonGroup from './radio-button/radio-button-group.gts';
import Stack from './stack.gts';

import '#storybook/styles/fluid-form.css';

import type { TOC } from '@ember/component/template-only';

type Args = {
  skeleton: boolean;
  showInModal: boolean;
  disabled: boolean;
  readOnly: boolean;
  invalid: boolean;
  invalidText: string;
  warn: boolean;
  warnText: string;
};

// Carbon React parity gaps (Components/Fluid Components/FluidForm):
// - React's FluidForm makes the plain inputs inside it fluid. Ours yields the
//   fluid ones instead (form.TextInput), and leaves a plain one as it is.
// - React's `role="button"` on the FileUploader's root is left out, as it would
//   nest the uploader's button in a button.

const [, workspace, projectType] = items;
const ACCEPT = ['.pdf', '.png', '.jpg', '.fig', '.sketch'];

const noop = () => {};

const stayOnPage = (event: SubmitEvent) => {
  event.preventDefault();
};

// The form, or its skeletons, as React's `Default` renders them.
const ProjectForm: TOC<{
  Args: { args: Args; closeModal?: () => void };
}> = <template>
  {{#if @args.skeleton}}
    <FluidForm aria-label="new project setup">
      <Stack @gap={{5}}>
        <FluidSearchSkeleton />
        <div class="fluid-form-story__row">
          <FluidTextInputSkeleton class="fluid-form-story__col" />
          <FluidTextInputSkeleton class="fluid-form-story__col" />
        </div>
        <div class="fluid-form-story__row">
          <FluidDropdownSkeleton class="fluid-form-story__col" />
          <FluidComboBoxSkeleton class="fluid-form-story__col" />
        </div>
        <FluidMultiSelectSkeleton />
        <div class="fluid-form-story__row fluid-form-story__row--dates">
          <FluidDatePickerSkeleton
            @datePickerType="range"
            class="fluid-form-story__col--wide"
          />
          <FluidDatePickerSkeleton
            @datePickerType="simple"
            class="fluid-form-story__col--narrow"
          />
        </div>
        <div class="fluid-form-story__row">
          <FluidNumberInputSkeleton class="fluid-form-story__col" />
          <FluidSelectSkeleton class="fluid-form-story__col" />
        </div>
        <FluidDropdownSkeleton />
        <FluidMultiSelectSkeleton />
        <FluidTextAreaSkeleton />
        <FluidTextInputSkeleton />
        <FluidTextInputSkeleton />
      </Stack>
    </FluidForm>
  {{else}}
    <FluidForm
      aria-label="new project setup"
      {{on "submit" stayOnPage}}
      as |form|
    >
      <Stack @gap={{5}}>
        <form.Search
          @id="search-members"
          @labelText="Search members"
          placeholder="e.g. Jane Smith"
          @disabled={{@args.disabled}}
        />
        <div class="fluid-form-story__row">
          <div class="fluid-form-story__col">
            <form.TextInput
              @id="project-name"
              @labelText="Project name"
              placeholder="e.g. Carbon Design System"
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            />
          </div>
          <div class="fluid-form-story__col">
            <form.TextInput
              @id="project-id"
              @labelText="Project ID"
              placeholder="e.g. carbon-design-system"
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            />
          </div>
        </div>
        <div class="fluid-form-story__row">
          <div class="fluid-form-story__col">
            <form.Dropdown
              @id="workspace"
              @titleText="Workspace"
              @initialSelectedItem={{workspace}}
              @label="Select workspace"
              @items={{items}}
              @itemToString={{itemToString}}
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            />
          </div>
          <div class="fluid-form-story__col">
            <form.ComboBox
              @id="project-lead"
              @items={{items}}
              @itemToString={{itemToString}}
              @titleText="Project lead"
              placeholder="Search members..."
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            />
          </div>
        </div>
        <form.MultiSelect
          @id="team-members"
          @titleText="Team members"
          @label="Select members"
          @items={{items}}
          @itemToString={{itemToString}}
          @selectionFeedback="top-after-reopen"
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        />
        <div class="fluid-form-story__row fluid-form-story__row--dates">
          <div class="fluid-form-story__date">
            <form.DatePicker
              @datePickerType="range"
              @readOnly={{@args.readOnly}}
              as |Input|
            >
              <Input
                @id="start-date"
                placeholder="mm/dd/yyyy"
                @labelText="Start date"
                @disabled={{@args.disabled}}
                @readOnly={{@args.readOnly}}
                @invalid={{@args.invalid}}
                @invalidText={{@args.invalidText}}
                @warn={{@args.warn}}
                @warnText={{@args.warnText}}
              />
              <Input
                @id="end-date"
                placeholder="mm/dd/yyyy"
                @labelText="End date"
                @disabled={{@args.disabled}}
                @readOnly={{@args.readOnly}}
                @invalid={{@args.invalid}}
                @invalidText={{@args.invalidText}}
                @warn={{@args.warn}}
                @warnText={{@args.warnText}}
              />
            </form.DatePicker>
          </div>
          <div class="fluid-form-story__date">
            <form.DatePicker
              @datePickerType="simple"
              @readOnly={{@args.readOnly}}
              as |Input|
            >
              <Input
                @id="deadline"
                placeholder="mm/dd/yyyy"
                @labelText="Deadline"
                @disabled={{@args.disabled}}
                @readOnly={{@args.readOnly}}
                @invalid={{@args.invalid}}
                @invalidText={{@args.invalidText}}
                @warn={{@args.warn}}
                @warnText={{@args.warnText}}
              />
            </form.DatePicker>
          </div>
        </div>
        <div class="fluid-form-story__row">
          <div class="fluid-form-story__col">
            <form.NumberInput
              @id="budget"
              @label="Budget"
              @min={{0}}
              @max={{10000000}}
              @defaultValue={{5000}}
              @step={{500}}
              @iconDescription="Adjust budget"
              @disabled={{@args.disabled}}
              @readOnly={{@args.readOnly}}
              @invalid={{@args.invalid}}
              @invalidText={{@args.invalidText}}
              @warn={{@args.warn}}
              @warnText={{@args.warnText}}
            />
          </div>
          <div class="fluid-form-story__col">
            <form.Select
              @id="currency"
              @labelText="Currency"
              @defaultValue="usd"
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
            </form.Select>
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
        <form.Dropdown
          @id="project-type"
          @titleText="Project type"
          @initialSelectedItem={{projectType}}
          @label="Select type"
          @items={{items}}
          @itemToString={{itemToString}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        />
        <form.MultiSelect
          @id="tags"
          @isFilterable={{true}}
          @titleText="Tags"
          @label="Select tags"
          @placeholder="Filter"
          @items={{items}}
          @itemToString={{itemToString}}
          @selectionFeedback="top-after-reopen"
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        />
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
        <form.TextArea
          @id="project-description"
          @labelText="Description"
          placeholder="What is this project about?"
          rows={{4}}
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        />
        <form.TextInput
          @id="repo-url"
          @labelText="Repository URL"
          placeholder="https://github.com/org/repo"
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText={{@args.invalidText}}
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
        />
        <form.PasswordInput
          @id="repo-password"
          @labelText="Password"
          placeholder="Enter password"
          required
          pattern="(?=.*\d)(?=.*[a-z])(?=.*[A-Z]).{6,}"
          @disabled={{@args.disabled}}
          @readOnly={{@args.readOnly}}
          @invalid={{@args.invalid}}
          @invalidText="Your password must be at least 6 characters as well as contain at least one uppercase, one lowercase, and one number."
          @warn={{@args.warn}}
          @warnText={{@args.warnText}}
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
    </FluidForm>
  {{/if}}
</template>;

const renderForm = (args: Args) => {
  const state = trackedObject({ open: false });

  const open = () => {
    state.open = true;
  };

  const close = () => {
    state.open = false;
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
          <div class="fluid-form-story__modal-body">
            <ProjectForm @args={{args}} @closeModal={{close}} />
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
      <div class="fluid-form-story__container">
        <ProjectForm @args={{args}} />
      </div>
    {{/if}}
  </template>;
};

const meta = preview.meta({
  title: 'Components/Fluid Components/FluidForm',
  component: FluidForm,
  parameters: {
    docs: {
      description: {
        component:
          'FluidForm is a Form in the fluid style. It yields the inputs Carbon React\'s FluidForm makes fluid, as their Fluid components: `<FluidForm as |form|>` gives `form.TextInput`, `form.PasswordInput`, `form.TextArea`, `form.NumberInput`, `form.Search`, `form.Select`, `form.Dropdown`, `form.ComboBox`, `form.MultiSelect` (with `@isFilterable` for a FilterableMultiSelect) and `form.DatePicker`. Unlike Carbon React\'s, it leaves a plain input inside it as it is. Attributes go to the `<form>`: handle submission with `{{on "submit"}}`, and name it with `aria-label`.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/fluid-form.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/form/usage) | [Accessibility](https://www.carbondesignsystem.com/components/form/accessibility)',
      },
    },
  },
  argTypes: {
    showInModal: {
      control: 'boolean',
      description:
        'Render the entire form inside a ComposedModal with a trigger button',
    },
  },
  args: {
    skeleton: false,
    showInModal: false,
    disabled: false,
    readOnly: false,
    invalid: false,
    invalidText:
      'Error message that is really long can wrap to more lines but should not be excessively long.',
    warn: false,
    warnText:
      'Warning message that is really long can wrap to more lines but should not be excessively long.',
  },
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "`FluidForm` yields the inputs Carbon React's `FluidForm` makes fluid (`form.TextInput`, `form.Dropdown`, `form.ComboBox`, ...), here as a form for setting up a project. `skeleton` swaps in their skeletons.",
      },
    },
  },
  render: renderForm,
});

Default.test('renders a fluid form', async ({ canvas }) => {
  const form = canvas.getByRole('form', { name: 'new project setup' });

  await expect(form).toHaveClass('cds--form--fluid');
  await expect(
    canvas.getByRole('combobox', { name: 'Currency' }),
  ).toBeInTheDocument();
});
