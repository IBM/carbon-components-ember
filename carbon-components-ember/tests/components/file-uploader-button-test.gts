import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  find,
  rerender,
  settled,
  triggerEvent,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import FileUploaderButton from '#src/components/file-uploader/file-uploader-button.gts';
import type { FileUploaderButtonSignature } from '#src/components/file-uploader/file-uploader-button.gts';

function setInputFiles(input: HTMLInputElement, files: File[]) {
  Object.defineProperty(input, 'files', { value: files, configurable: true });
}

module('Integration | Component | FileUploaderButton', (hooks) => {
  setupRenderingTest(hooks);

  test('renders a button and a hidden file input with the default label', async function (assert) {
    await render(<template><FileUploaderButton /></template>);

    assert
      .dom('button')
      .hasClass('cds--btn')
      .hasClass('cds--btn--primary')
      .hasText('Add file');
    assert.dom('input[type="file"]').exists();
  });

  test('@labelText sets the initial label', async function (assert) {
    await render(
      <template><FileUploaderButton @labelText="Upload" /></template>,
    );

    assert.dom('button').hasText('Upload');
  });

  test('clicking the button clicks the hidden input', async function (assert) {
    await render(<template><FileUploaderButton /></template>);

    const input = find('input[type="file"]') as HTMLInputElement;
    let clicked = false;
    input.addEventListener('click', () => (clicked = true));

    await click('button');

    assert.true(clicked);
  });

  test('selecting a file updates the label unless @disableLabelChanges', async function (assert) {
    await render(<template><FileUploaderButton /></template>);

    const input = find('input[type="file"]') as HTMLInputElement;
    setInputFiles(input, [new File(['x'], 'report.pdf')]);
    await triggerEvent(input, 'change');

    assert.dom('button').hasText('report.pdf');
  });

  test("a change of @labelText replaces the chosen files' label, as in Carbon React", async function (assert) {
    const labelText = tracked<string | undefined>(undefined);
    await render(
      <template>
        <FileUploaderButton @labelText={{labelText.value}} />
      </template>,
    );

    const input = find('input[type="file"]') as HTMLInputElement;
    setInputFiles(input, [new File(['x'], 'a.pdf'), new File(['y'], 'b.pdf')]);
    await triggerEvent(input, 'change');
    assert.dom('button').hasText('2 files');

    labelText.value = 'Upload';
    await rerender();
    assert.dom('button').hasText('Upload');

    labelText.value = undefined;
    await settled();
    assert
      .dom('button')
      .hasText('Add file', 'changing it back keeps them gone');
  });

  test('@disableLabelChanges keeps the label fixed to @labelText', async function (assert) {
    await render(
      <template>
        <FileUploaderButton @labelText="Upload" @disableLabelChanges={{true}} />
      </template>,
    );

    const input = find('input[type="file"]') as HTMLInputElement;
    setInputFiles(input, [new File(['x'], 'report.pdf')]);
    await triggerEvent(input, 'change');

    assert.dom('button').hasText('Upload');
  });

  test('@onChange is called when the input changes', async function (assert) {
    let called = false;
    const onChange = () => (called = true);

    await render(
      <template><FileUploaderButton @onChange={{onChange}} /></template>,
    );

    const input = find('input[type="file"]') as HTMLInputElement;
    setInputFiles(input, [new File(['x'], 'a.txt')]);
    await triggerEvent(input, 'change');

    assert.true(called);
  });

  test('@disabled disables both the button and the input', async function (assert) {
    await render(
      <template><FileUploaderButton @disabled={{true}} /></template>,
    );

    assert.dom('button').isDisabled();
    assert.dom('input[type="file"]').isDisabled();
  });

  test('@buttonKind and @size affect the rendered classes', async function (assert) {
    await render(
      <template>
        <FileUploaderButton @buttonKind="ghost" @size="sm" />
      </template>,
    );

    assert.dom('button').hasClass('cds--btn--ghost').hasClass('cds--btn--sm');
  });

  test('@size sets the layout size, with none by default', async function (assert) {
    const size =
      tracked<FileUploaderButtonSignature['Args']['size']>(undefined);
    await render(
      <template><FileUploaderButton @size={{size.value}} /></template>,
    );

    assert
      .dom('button')
      .hasClass('cds--file-uploader-button')
      .doesNotHaveClass('cds--btn--md')
      .doesNotHaveClass('cds--layout--size-md');

    size.value = 'xs';
    await rerender();
    assert
      .dom('button')
      .hasClass('cds--btn--xs')
      .hasClass('cds--layout--size-xs');

    size.value = 'field';
    await rerender();
    assert
      .dom('button')
      .hasClass('cds--btn--md')
      .hasClass('cds--layout--size-md');

    size.value = 'small';
    await rerender();
    assert
      .dom('button')
      .hasClass('cds--btn--sm')
      .hasClass('cds--layout--size-sm');
  });

  test('@onButtonInsert is called with the underlying button element', async function (assert) {
    let inserted: HTMLButtonElement | undefined;
    const onButtonInsert = (element: HTMLButtonElement) => (inserted = element);

    await render(
      <template>
        <FileUploaderButton @onButtonInsert={{onButtonInsert}} />
      </template>,
    );

    assert.strictEqual(inserted, find('button'));
  });
});
