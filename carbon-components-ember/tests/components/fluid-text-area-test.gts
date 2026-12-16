import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { fillIn, render } from '@ember/test-helpers';
import FluidTextArea from '#src/components/fluid-text-area.gts';
import FluidTextAreaSkeleton from '#src/components/fluid-text-area-skeleton.gts';

module('Integration | Component | FluidTextArea', (hooks) => {
  setupRenderingTest(hooks);

  test('renders a text area in the fluid style, as Carbon React does', async function (assert) {
    await render(
      <template>
        <FluidTextArea
          @id="notes"
          @labelText="Notes"
          @className="my-notes"
          @helperText="Not shown when fluid"
          @hideLabel={{true}}
        />
      </template>,
    );

    assert
      .dom('.cds--form-item')
      .hasClass('cds--text-area--fluid')
      .hasClass('my-notes');
    assert
      .dom('label[for="notes"]')
      .hasText('Notes')
      .doesNotHaveClass(
        'cds--visually-hidden',
        'the label stays visible, inside the field',
      );
    assert.dom('.cds--form__helper-text').doesNotExist();
    assert.dom('textarea').doesNotHaveAria('describedby');
    assert.dom('.cds--text-area__wrapper hr.cds--text-area__divider').exists();
  });

  test('puts the invalid text, then its icon, inside the field', async function (assert) {
    await render(
      <template>
        <FluidTextArea
          @id="notes"
          @labelText="Notes"
          @invalid={{true}}
          @invalidText="Too short"
        />
      </template>,
    );

    assert
      .dom('#notes-error-msg')
      .hasText('Too short')
      .hasAttribute('role', 'alert')
      .matchesSelector('.cds--text-area__wrapper > hr + *');
    assert
      .dom('#notes-error-msg svg.cds--text-area__invalid-icon')
      .exists('the icon follows the text');
    assert
      .dom('.cds--text-area__wrapper > svg')
      .doesNotExist('no icon before the textarea');
    assert.dom('textarea').hasAria('errormessage', 'notes-error-msg');
  });

  test('puts the warning text inside the field, without describing it', async function (assert) {
    await render(
      <template>
        <FluidTextArea
          @id="notes"
          @labelText="Notes"
          @warn={{true}}
          @warnText="Check this"
        />
      </template>,
    );

    assert
      .dom('#notes-warn-msg')
      .hasText('Check this')
      .matchesSelector('.cds--text-area__wrapper > hr + *');
    assert
      .dom('#notes-warn-msg svg.cds--text-area__invalid-icon--warning')
      .exists();
    assert.dom('textarea').doesNotHaveAria('describedby');
  });

  test('reports changes', async function (assert) {
    const values: string[] = [];
    const onChange = (event: Event & { target: HTMLTextAreaElement }) =>
      void values.push(event.target.value);
    await render(
      <template>
        <FluidTextArea @labelText="Notes" @onChange={{onChange}} />
      </template>,
    );

    await fillIn('textarea', 'hello');
    assert.deepEqual(values, ['hello']);
  });

  test('the skeleton renders a fluid text area placeholder', async function (assert) {
    await render(<template><FluidTextAreaSkeleton class="extra" /></template>);

    assert
      .dom('.cds--form-item')
      .hasClass('cds--text-area--fluid__skeleton')
      .hasClass('extra');
    assert.dom('.cds--skeleton.cds--text-area').exists();
  });
});
