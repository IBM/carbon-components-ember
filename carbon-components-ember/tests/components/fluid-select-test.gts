import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { blur, focus, render, select } from '@ember/test-helpers';
import FluidSelect from '#src/components/fluid-select.gts';
import FluidSelectSkeleton from '#src/components/fluid-select-skeleton.gts';

module('Integration | Component | FluidSelect', (hooks) => {
  setupRenderingTest(hooks);

  test('renders a select in the fluid style, as Carbon React does', async function (assert) {
    await render(
      <template>
        <FluidSelect
          @id="fluid"
          @labelText="Choose"
          @className="my-select"
          @defaultValue="b"
          as |SelectItem|
        >
          <SelectItem @value="a" @text="A" />
          <SelectItem @value="b" @text="B" />
        </FluidSelect>
      </template>,
    );

    assert
      .dom('.cds--form-item')
      .hasClass('cds--select--fluid')
      .hasClass('my-select');
    assert.dom('label[for="fluid"]').hasText('Choose');
    assert.dom('select').hasValue('b');
    assert
      .dom('.cds--select-input__wrapper hr.cds--select__divider')
      .exists('a divider sits in the field');
  });

  test('puts the invalid or warning text inside the field', async function (assert) {
    await render(
      <template>
        <FluidSelect
          @id="invalid"
          @labelText="Invalid"
          @invalid={{true}}
          @invalidText="Pick one"
          as |SelectItem|
        >
          <SelectItem @value="a" @text="A" />
        </FluidSelect>
        <FluidSelect
          @id="warn"
          @labelText="Warn"
          @warn={{true}}
          @warnText="Careful"
          as |SelectItem|
        >
          <SelectItem @value="a" @text="A" />
        </FluidSelect>
      </template>,
    );

    assert
      .dom('#invalid-error-msg')
      .hasText('Pick one')
      .matchesSelector('.cds--select-input__wrapper > hr + *');
    assert.dom('.cds--select--invalid').hasClass('cds--select--fluid--invalid');
    assert.dom('#invalid').hasAria('describedby', 'invalid-error-msg');
    assert
      .dom('#warn-warn-msg')
      .hasText('Careful')
      .matchesSelector('.cds--select-input__wrapper > hr + *');
  });

  test('marks the field focused while its select is', async function (assert) {
    await render(
      <template>
        <FluidSelect @labelText="Choose" as |SelectItem|>
          <SelectItem @value="a" @text="A" />
        </FluidSelect>
      </template>,
    );

    assert.dom('.cds--select').doesNotHaveClass('cds--select--fluid--focus');
    await focus('select');
    assert.dom('.cds--select').hasClass('cds--select--fluid--focus');
    await blur('select');
    assert.dom('.cds--select').doesNotHaveClass('cds--select--fluid--focus');
  });

  test('reports changes', async function (assert) {
    const values: string[] = [];
    const onChange = (event: Event) =>
      void values.push((event.target as HTMLSelectElement).value);

    await render(
      <template>
        <FluidSelect
          @labelText="Choose"
          {{on "change" onChange}}
          as |SelectItem|
        >
          <SelectItem @value="a" @text="A" />
          <SelectItem @value="b" @text="B" />
        </FluidSelect>
      </template>,
    );

    await select('select', 'b');
    assert.deepEqual(values, ['b']);
  });

  test('the skeleton renders a fluid list box placeholder', async function (assert) {
    await render(<template><FluidSelectSkeleton class="extra" /></template>);

    assert.dom('.cds--list-box__wrapper--fluid').hasClass('extra').hasNoText();
    assert.dom('.cds--skeleton.cds--list-box .cds--list-box__field').exists();
  });
});
