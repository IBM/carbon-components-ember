import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, find, focus } from '@ember/test-helpers';
import RadioTile from '#src/components/radio-tile.gts';
import TileGroup from '#src/components/tile/tile-group.gts';
import { tracked } from '@glimmer/tracking';

function setValue(target: { value: unknown }, value: unknown) {
  target.value = value;
}

module('Integration | Component | TileGroup', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a standalone RadioTile', async function (assert) {
    await render(
      <template>
        <RadioTile @value="a">Option</RadioTile>
      </template>,
    );

    assert.dom('input.cds--tile-input').exists();
    assert.dom('label.cds--tile--radio').exists();
    assert.dom('.cds--tile-content').hasText('Option');
  });

  test('a RadioTile takes a decorator, wrapped as in Carbon React', async function (assert) {
    await render(
      <template>
        <RadioTile @value="a" @hasRoundedCorners={{true}} @id="deco">
          <:default>Option</:default>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </RadioTile>
      </template>,
    );

    assert
      .dom('.cds--radio-tile__wrapper.cds--radio-tile__wrapper--decorator')
      .exists();
    assert
      .dom('label.cds--tile--radio')
      .hasClass('cds--tile--decorator')
      .hasClass('cds--tile--decorator-rounded');
    assert
      .dom(
        '.cds--radio-tile__wrapper > .cds--tile--inner-decorator .cds--ai-label__button--xs',
      )
      .exists();
  });

  test('a RadioTile takes @tabIndex as a number, and none while disabled', async function (assert) {
    await render(
      <template>
        <RadioTile @value="a" @tabIndex={{-1}}>One</RadioTile>
        <RadioTile @value="b" @tabIndex={{2}} @disabled={{true}}>Two</RadioTile>
        <RadioTile @value="c">Three</RadioTile>
      </template>,
    );

    const inputs = [...document.querySelectorAll('input.cds--tile-input')];

    assert.deepEqual(
      inputs.map((input) => input.getAttribute('tabindex')),
      ['-1', null, '0'],
    );
  });

  test('should respect the checked argument', async function (assert) {
    await render(
      <template>
        <RadioTile @value="a" @checked={{true}}>Option</RadioTile>
      </template>,
    );

    assert.dom('input.cds--tile-input').isChecked();
    assert.dom('label.cds--tile--radio').hasClass('cds--tile--is-selected');
  });

  test('should respect the disabled argument', async function (assert) {
    await render(
      <template>
        <RadioTile @value="a" @disabled={{true}}>Option</RadioTile>
      </template>,
    );

    assert.dom('input.cds--tile-input').isDisabled();
  });

  test('TileGroup should render a legend and only allow one selection', async function (assert) {
    await render(
      <template>
        <TileGroup @name="tiles" @legend="Choose one" as |Tile|>
          <Tile @value="a">A</Tile>
          <Tile @value="b">B</Tile>
        </TileGroup>
      </template>,
    );

    assert.dom('legend.cds--label').hasText('Choose one');

    const inputs = document.querySelectorAll('.cds--tile-group input');

    assert.strictEqual(inputs.length, 2);

    await click(inputs[0] as Element);
    assert.dom(inputs[0]).isChecked();
    assert.dom(inputs[1]).isNotChecked();

    await click(inputs[1] as Element);
    assert.dom(inputs[0]).isNotChecked();
    assert.dom(inputs[1]).isChecked();
  });

  test('TileGroup should respect defaultSelected on the group', async function (assert) {
    await render(
      <template>
        <TileGroup @name="tiles" @defaultSelected="a" as |Tile|>
          <Tile @value="a">A</Tile>
          <Tile @value="b">B</Tile>
        </TileGroup>
      </template>,
    );

    const inputs = document.querySelectorAll('.cds--tile-group input');

    assert.dom(inputs[0]).isChecked();
    assert.dom(inputs[1]).isNotChecked();
  });

  test('TileGroup should call onChange with the selected value', async function (assert) {
    const selected = tracked<string | undefined>(undefined);

    await render(
      <template>
        <TileGroup @name="tiles" @onChange={{fn setValue selected}} as |Tile|>
          <Tile @value="a">A</Tile>
          <Tile @value="b">B</Tile>
        </TileGroup>
      </template>,
    );

    const inputs = document.querySelectorAll('.cds--tile-group input');

    await click(inputs[1] as Element);

    assert.strictEqual(selected.value, 'b');
  });

  test('TileGroup should disable all radio tiles when disabled', async function (assert) {
    await render(
      <template>
        <TileGroup @name="tiles" @disabled={{true}} as |Tile|>
          <Tile @value="a">A</Tile>
          <Tile @value="b">B</Tile>
        </TileGroup>
      </template>,
    );

    const inputs = document.querySelectorAll('.cds--tile-group input');

    assert.dom(inputs[0]).isDisabled();
    assert.dom(inputs[1]).isDisabled();
  });

  test('TileGroup should use the group name for each RadioTile input', async function (assert) {
    await render(
      <template>
        <TileGroup @name="my-tiles" as |Tile|>
          <Tile @value="a">A</Tile>
        </TileGroup>
      </template>,
    );

    assert.dom('.cds--tile-group input').hasAttribute('name', 'my-tiles');
  });

  test('a RadioTile puts class and attributes on its label, as Carbon React does', async function (assert) {
    await render(
      <template>
        <RadioTile @value="a" class="my-tile" data-test-tile>Option</RadioTile>
      </template>,
    );

    assert
      .dom('label.cds--tile')
      .hasClass('my-tile')
      .hasAttribute('data-test-tile');
  });

  test('a RadioTile puts @aria-describedby and @aria-labelledby on its input, as Carbon React does', async function (assert) {
    await render(
      <template>
        <RadioTile
          @value="a"
          @aria-describedby="tile-hint"
          @aria-labelledby="tile-title"
        >Option</RadioTile>
      </template>,
    );

    assert
      .dom('input.cds--tile-input')
      .hasAttribute('aria-describedby', 'tile-hint')
      .hasAttribute('aria-labelledby', 'tile-title');
  });

  test('a focused RadioTile scrolls its tile into view, as Carbon React does', async function (assert) {
    await render(
      <template>
        <RadioTile @value="a">Option</RadioTile>
      </template>,
    );
    const label = find('label.cds--tile') as HTMLElement;
    let options: ScrollIntoViewOptions | boolean | undefined;

    label.scrollIntoView = (arg) => (options = arg);

    await focus('input.cds--tile-input');
    assert.deepEqual(options, { block: 'nearest', inline: 'nearest' });
  });
});
