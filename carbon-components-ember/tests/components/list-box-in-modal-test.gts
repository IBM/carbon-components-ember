import { module, test } from 'qunit';
import { click, find, render } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import Dropdown from '#src/components/dropdown.gts';
import FilterableMultiSelect from '#src/components/filterable-multi-select.gts';
import Modal from '#src/components/modal.gts';
import MultiSelect from '#src/components/multi-select.gts';

import type { TOC } from '@ember/component/template-only';

const items = Array.from({ length: 12 }, (_, index) => `Item ${index + 1}`);

const listBoxes: Record<string, TOC<object>> = {
  Dropdown: <template>
    <Dropdown
      @titleText="Fruit"
      @label="Pick one"
      @items={{items}}
      @autoAlign={{true}}
    />
  </template>,
  MultiSelect: <template>
    <MultiSelect
      @titleText="Fruit"
      @label="Pick some"
      @items={{items}}
      @autoAlign={{true}}
    />
  </template>,
  FilterableMultiSelect: <template>
    <FilterableMultiSelect
      @titleText="Fruit"
      @items={{items}}
      @autoAlign={{true}}
    />
  </template>,
};

module('Integration | A list box in a Modal', function (hooks) {
  setupRenderingTest(hooks);

  for (const [name, ListBox] of Object.entries(listBoxes)) {
    test(`${name}'s menu, auto-aligned, isn't cut to the room in the Modal's body`, async function (assert) {
      await render(
        <template>
          <Modal
            @open={{true}}
            @modalHeading="Fruit"
            @primaryButtonText="Save"
            @secondaryButtonText="Cancel"
          >
            <ListBox />
          </Modal>
        </template>,
      );
      await click(find('dialog input') ?? '.cds--list-box__field');

      const menu = find('.cds--list-box__menu') as HTMLElement;
      const body = find('.cds--modal-content') as HTMLElement;
      const room =
        body.getBoundingClientRect().bottom - menu.getBoundingClientRect().top;
      // Not the menu's own height, as Carbon's styles animate it.
      const maxHeight = parseFloat(menu.style.maxHeight);

      assert.ok(
        maxHeight > room + 40,
        `${maxHeight}px, where the body has room for ${room}px`,
      );
    });
  }
});
