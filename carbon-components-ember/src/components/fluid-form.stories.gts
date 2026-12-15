import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Checkbox from './checkbox.gts';
import FluidForm from './fluid-form.gts';
import FluidNumberInput from './fluid-number-input.gts';
import FluidNumberInputSkeleton from './fluid-number-input-skeleton.gts';
import FluidPasswordInput from './fluid-password-input.gts';
import FluidSearch from './fluid-search.gts';
import FluidSearchSkeleton from './fluid-search-skeleton.gts';
import FluidSelect from './fluid-select.gts';
import FluidSelectSkeleton from './fluid-select-skeleton.gts';
import FluidTextArea from './fluid-text-area.gts';
import FluidTextAreaSkeleton from './fluid-text-area-skeleton.gts';
import FluidTextInput from './fluid-text-input.gts';
import FluidTextInputSkeleton from './fluid-text-input-skeleton.gts';
import FormGroup from './form-group.gts';
import RadioButtonGroup from './radio-button/radio-button-group.gts';
import Stack from './stack.gts';

import '#storybook/styles/fluid-form.css';

type Args = {
  skeleton: boolean;
  disabled: boolean;
  readOnly: boolean;
  invalid: boolean;
  invalidText: string;
  warn: boolean;
  warnText: string;
};

// Carbon React parity gaps (Components/Fluid Components/FluidForm):
// - A plain TextInput, Select, TextArea or NumberInput inside it isn't fluid:
//   Carbon React's FluidForm makes them fluid through a context.
// - The project setup form has no workspace, lead, members, dates or tags
//   fields yet: FluidDropdown, FluidComboBox, FluidMultiSelect and
//   FluidDatePicker aren't in the addon yet.
// - No `showInModal`, `aiLabel` or `revertActive` controls.
// - The Visibility group has no helper text: RadioButtonGroup has no
//   `@helperText` yet.

const meta = preview.meta({
  title: 'Components/Fluid Components/FluidForm',
  component: FluidForm,
  parameters: {
    docs: {
      description: {
        component:
          "FluidForm is a Form in the fluid style. Fill it with the fluid components, such as `FluidTextInput`, `FluidSelect` and `FluidTextArea`: Carbon React's FluidForm also makes its plain inputs fluid, through a React context Ember has no equivalent of.",
      },
    },
  },
  args: {
    skeleton: false,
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
  render: (args: Args) => <template>
    <div class="fluid-form-story__container">
      {{#if args.skeleton}}
        <FluidForm aria-label="new project setup">
          <Stack @gap={{5}}>
            <FluidSearchSkeleton />
            <div class="fluid-form-story__row">
              <FluidTextInputSkeleton class="fluid-form-story__col" />
              <FluidTextInputSkeleton class="fluid-form-story__col" />
            </div>
            <div class="fluid-form-story__row">
              <FluidNumberInputSkeleton class="fluid-form-story__col" />
              <FluidSelectSkeleton class="fluid-form-story__col" />
            </div>
            <FluidTextAreaSkeleton />
            <FluidTextInputSkeleton />
            <FluidTextInputSkeleton />
          </Stack>
        </FluidForm>
      {{else}}
        <FluidForm aria-label="new project setup">
          <Stack @gap={{5}}>
            <FluidSearch
              @id="search-members"
              @labelText="Search members"
              @placeholder="e.g. Jane Smith"
              @disabled={{args.disabled}}
            />
            <div class="fluid-form-story__row">
              <div class="fluid-form-story__col">
                <FluidTextInput
                  @id="project-name"
                  @labelText="Project name"
                  @placeholder="e.g. Carbon Design System"
                  @disabled={{args.disabled}}
                  @readOnly={{args.readOnly}}
                  @invalid={{args.invalid}}
                  @invalidText={{args.invalidText}}
                  @warn={{args.warn}}
                  @warnText={{args.warnText}}
                />
              </div>
              <div class="fluid-form-story__col">
                <FluidTextInput
                  @id="project-id"
                  @labelText="Project ID"
                  @placeholder="e.g. carbon-design-system"
                  @disabled={{args.disabled}}
                  @readOnly={{args.readOnly}}
                  @invalid={{args.invalid}}
                  @invalidText={{args.invalidText}}
                  @warn={{args.warn}}
                  @warnText={{args.warnText}}
                />
              </div>
            </div>
            <div class="fluid-form-story__row">
              <div class="fluid-form-story__col">
                <FluidNumberInput
                  @id="budget"
                  @label="Budget"
                  @defaultValue={{10000}}
                  @min={{0}}
                  @step={{1000}}
                  @disabled={{args.disabled}}
                  @readOnly={{args.readOnly}}
                  @invalid={{args.invalid}}
                  @invalidText={{args.invalidText}}
                  @warn={{args.warn}}
                  @warnText={{args.warnText}}
                />
              </div>
              <div class="fluid-form-story__col">
                <FluidSelect
                  @id="currency"
                  @labelText="Currency"
                  @disabled={{args.disabled}}
                  @readOnly={{args.readOnly}}
                  @invalid={{args.invalid}}
                  @invalidText={{args.invalidText}}
                  @warn={{args.warn}}
                  @warnText={{args.warnText}}
                  as |SelectItem|
                >
                  <SelectItem @value="usd" @text="USD" />
                  <SelectItem @value="eur" @text="EUR" />
                  <SelectItem @value="gbp" @text="GBP" />
                </FluidSelect>
              </div>
            </div>
            <RadioButtonGroup
              @name="project-visibility"
              @defaultSelected="private"
              @legendText="Visibility"
              @disabled={{args.disabled}}
              @readOnly={{args.readOnly}}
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
            <FormGroup @legendText="Features">
              <Checkbox
                @id="feat-issues"
                @labelText="Issue tracking"
                @defaultChecked={{true}}
                @disabled={{args.disabled}}
              />
              <Checkbox
                @id="feat-wiki"
                @labelText="Wiki"
                @defaultChecked={{true}}
                @disabled={{args.disabled}}
              />
              <Checkbox
                @id="feat-ci"
                @labelText="CI / CD pipeline"
                @disabled={{args.disabled}}
              />
              <Checkbox
                @id="feat-releases"
                @labelText="Releases"
                @disabled={{args.disabled}}
              />
            </FormGroup>
            <FluidTextArea
              @id="project-description"
              @labelText="Description"
              @placeholder="What is this project about?"
              @rows={{4}}
              @disabled={{args.disabled}}
              @readOnly={{args.readOnly}}
              @invalid={{args.invalid}}
              @invalidText={{args.invalidText}}
              @warn={{args.warn}}
              @warnText={{args.warnText}}
            />
            <FluidTextInput
              @id="repo-url"
              @labelText="Repository URL"
              @placeholder="https://github.com/org/repo"
              @disabled={{args.disabled}}
              @readOnly={{args.readOnly}}
              @invalid={{args.invalid}}
              @invalidText={{args.invalidText}}
              @warn={{args.warn}}
              @warnText={{args.warnText}}
            />
            <FluidPasswordInput
              @id="repo-password"
              @labelText="Password"
              @disabled={{args.disabled}}
              @readOnly={{args.readOnly}}
              @invalid={{args.invalid}}
              @invalidText={{args.invalidText}}
              @warn={{args.warn}}
              @warnText={{args.warnText}}
            />
          </Stack>
        </FluidForm>
      {{/if}}
    </div>
  </template>,
});

Default.test('renders a fluid form', async ({ canvas }) => {
  const form = canvas.getByRole('form', { name: 'new project setup' });
  await expect(form).toHaveClass('cds--form--fluid');
  await expect(
    canvas.getByRole('combobox', { name: 'Currency' }),
  ).toBeInTheDocument();
});
