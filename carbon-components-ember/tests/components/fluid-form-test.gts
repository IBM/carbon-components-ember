import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import FluidForm from '#src/components/fluid-form.gts';
import FluidTextInput from '#src/components/fluid-text-input.gts';

module('Integration | Component | FluidForm', (hooks) => {
  setupRenderingTest(hooks);

  test('renders a form in the fluid style around its content', async function (assert) {
    await render(
      <template>
        <FluidForm class="my-form" aria-label="Profile">
          <FluidTextInput @labelText="Name" />
        </FluidForm>
      </template>,
    );

    assert
      .dom('form')
      .hasClass('cds--form')
      .hasClass('cds--form--fluid')
      .hasClass('my-form')
      .hasAria('label', 'Profile');
    assert.dom('form .cds--text-input--fluid').exists();
  });

  test('yields the inputs it makes fluid, as Carbon React does', async function (assert) {
    const items = [
      { id: 'a', text: 'Option A' },
      { id: 'b', text: 'Option B' },
    ];
    const itemToString = (item: (typeof items)[number] | null) =>
      item?.text ?? '';

    await render(
      <template>
        <FluidForm aria-label="Project" as |form|>
          <form.TextInput @id="name" @labelText="Name" />
          <form.PasswordInput @id="secret" @labelText="Secret" />
          <form.TextArea @id="notes" @labelText="Notes" />
          <form.NumberInput @id="budget" @label="Budget" />
          <form.Search @id="find" @labelText="Find" />
          <form.Select @id="currency" @labelText="Currency" as |SelectItem|>
            <SelectItem @value="usd" @text="USD" />
          </form.Select>
          <form.Dropdown
            @id="workspace"
            @titleText="Workspace"
            @label="Choose"
            @items={{items}}
            @itemToString={{itemToString}}
          />
          <form.ComboBox
            @id="lead"
            @titleText="Lead"
            @items={{items}}
            @itemToString={{itemToString}}
          />
          <form.MultiSelect
            @id="members"
            @titleText="Members"
            @label="Choose"
            @items={{items}}
            @itemToString={{itemToString}}
          />
          <form.MultiSelect
            @isFilterable={{true}}
            @id="tags"
            @titleText="Tags"
            @label="Choose"
            @items={{items}}
            @itemToString={{itemToString}}
          />
          <form.DatePicker @datePickerType="simple" as |Input|>
            <Input @id="deadline" @labelText="Deadline" />
          </form.DatePicker>
        </FluidForm>
      </template>,
    );

    assert.dom('.cds--text-input--fluid #name').exists();
    assert.dom('.cds--text-input--fluid #secret').exists();
    assert.dom('.cds--text-area--fluid #notes').exists();
    assert.dom('.cds--number-input--fluid #budget').exists();
    assert.dom('.cds--search--fluid #find').exists();
    assert.dom('.cds--select--fluid #currency').exists();
    const fluidListBox = '.cds--list-box__wrapper--fluid';

    assert.dom(`${fluidListBox} .cds--dropdown`).exists({ count: 1 });
    assert
      .dom(
        `${fluidListBox} .cds--combo-box:not(.cds--multi-select--filterable)`,
      )
      .exists({ count: 1 });
    assert
      .dom(
        `${fluidListBox} .cds--multi-select:not(.cds--multi-select--filterable)`,
      )
      .exists({ count: 1 });
    assert
      .dom(`${fluidListBox} .cds--multi-select--filterable`)
      .exists({ count: 1 });
    assert.dom('.cds--date-picker--fluid #deadline').exists();
  });
});
