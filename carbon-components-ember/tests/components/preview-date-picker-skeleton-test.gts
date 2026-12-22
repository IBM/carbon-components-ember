import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import PreviewDatePickerSkeleton from '#src/components/preview-date-picker-skeleton.gts';

module('Integration | Component | PreviewDatePickerSkeleton', (hooks) => {
  setupRenderingTest(hooks);

  test('renders one input with a label, and attributes on its form item', async function (assert) {
    await render(
      <template>
        <PreviewDatePickerSkeleton data-test-skeleton class="own" />
      </template>,
    );

    assert
      .dom('[data-test-skeleton]')
      .hasClass('cds--form-item')
      .hasClass('own');
    assert
      .dom('[data-test-skeleton] > .cds--date-picker')
      .hasClass('cds--date-picker--next')
      .hasClass('cds--date-picker--single')
      .hasClass('cds--skeleton');
    assert.dom('.cds--date-picker-container').exists({ count: 1 });
    assert.dom('.cds--label.cds--skeleton').exists({ count: 1 });
    assert.dom('.cds--date-picker__input.cds--skeleton').exists({ count: 1 });
  });

  test('renders two inputs for a range, and @className on the date picker', async function (assert) {
    await render(
      <template>
        <PreviewDatePickerSkeleton @range={{true}} @className="own" />
      </template>,
    );

    assert
      .dom('.cds--date-picker')
      .hasClass('cds--date-picker--range')
      .hasClass('own');
    assert.dom('.cds--form-item').doesNotHaveClass('own');
    assert.dom('.cds--date-picker-container').exists({ count: 2 });
    assert.dom('.cds--date-picker__input').exists({ count: 2 });
  });
});
