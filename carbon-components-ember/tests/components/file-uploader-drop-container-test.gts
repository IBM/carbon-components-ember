import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, find, triggerEvent } from '@ember/test-helpers';
import FileUploaderDropContainer from '#src/components/file-uploader/file-uploader-drop-container.gts';
import { setInputFiles } from '../helpers';

module('Integration | Component | FileUploaderDropContainer', (hooks) => {
  setupRenderingTest(hooks);

  test('renders the drop area with @labelText', async function (assert) {
    await render(
      <template>
        <FileUploaderDropContainer @labelText="Drag and drop a file" />
      </template>,
    );

    assert.dom('.cds--file__drop-container').hasText('Drag and drop a file');
    assert.dom('input[type="file"]').exists();
  });

  test('dragover applies the drag-over class, dragleave removes it', async function (assert) {
    await render(<template><FileUploaderDropContainer /></template>);

    await triggerEvent('.cds--file', 'dragover', { dataTransfer: {} });
    assert
      .dom('.cds--file__drop-container')
      .hasClass('cds--file__drop-container--drag-over');

    await triggerEvent('.cds--file', 'dragleave', { dataTransfer: {} });
    assert
      .dom('.cds--file__drop-container')
      .doesNotHaveClass('cds--file__drop-container--drag-over');
  });

  test('dropping files calls @onAddFiles with the dropped files', async function (assert) {
    let received: File[] = [];

    const onAddFiles = (_event: Event, data: { addedFiles: File[] }) => {
      received = data.addedFiles;
    };

    await render(
      <template>
        <FileUploaderDropContainer @onAddFiles={{onAddFiles}} />
      </template>,
    );

    const file = new File(['content'], 'photo.png', { type: 'image/png' });

    await triggerEvent('.cds--file', 'drop', {
      dataTransfer: { files: [file] },
    });

    assert.strictEqual(received.length, 1);
    assert.strictEqual(received[0]?.name, 'photo.png');
  });

  test('@maxFileSize marks oversized files as invalid but still includes them', async function (assert) {
    let received: (File & { invalidFileType?: boolean })[] = [];

    const onAddFiles = (
      _event: Event,
      data: { addedFiles: (File & { invalidFileType?: boolean })[] },
    ) => {
      received = data.addedFiles;
    };

    await render(
      <template>
        <FileUploaderDropContainer
          @maxFileSize={{5}}
          @onAddFiles={{onAddFiles}}
        />
      </template>,
    );

    const file = new File(['this is longer than five bytes'], 'big.txt');

    await triggerEvent('.cds--file', 'drop', {
      dataTransfer: { files: [file] },
    });

    assert.strictEqual(received.length, 1);
    assert.true(received[0]?.invalidFileType);
  });

  test('@accept filters out files whose extension is not accepted', async function (assert) {
    let received: (File & { invalidFileType?: boolean })[] = [];

    const onAddFiles = (
      _event: Event,
      data: { addedFiles: (File & { invalidFileType?: boolean })[] },
    ) => {
      received = data.addedFiles;
    };

    await render(
      <template>
        <FileUploaderDropContainer
          @accept={{array ".png"}}
          @onAddFiles={{onAddFiles}}
        />
      </template>,
    );

    const file = new File(['x'], 'notes.txt');

    await triggerEvent('.cds--file', 'drop', {
      dataTransfer: { files: [file] },
    });

    assert.strictEqual(received.length, 1);
    assert.true(received[0]?.invalidFileType);
  });

  test("@accept takes the browser's wildcards, in any case", async function (assert) {
    const invalid: (boolean | undefined)[] = [];
    const add = (
      _event: Event,
      { addedFiles }: { addedFiles: (File & { invalidFileType?: boolean })[] },
    ) => invalid.push(...addedFiles.map((file) => file.invalidFileType));

    await render(
      <template>
        <FileUploaderDropContainer
          @accept={{array "image/*" "Application/PDF" ".TXT"}}
          @multiple={{true}}
          @onAddFiles={{add}}
        />
      </template>,
    );

    await triggerEvent('.cds--file', 'drop', {
      dataTransfer: {
        files: [
          new File(['x'], 'a.png', { type: 'image/png' }),
          new File(['x'], 'b.pdf', { type: 'application/pdf' }),
          new File(['x'], 'c.txt'),
          new File(['x'], 'd.mp4', { type: 'video/mp4' }),
        ],
      },
    });

    assert.deepEqual(invalid, [undefined, undefined, undefined, true]);
  });

  test('attributes and {{on "click"}} go on the drop area, as in Carbon React', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <FileUploaderDropContainer
          class="my-drop-area"
          data-test-drop
          {{on "click" onClick}}
        />
      </template>,
    );

    assert
      .dom('button.cds--file__drop-container')
      .hasClass('my-drop-area')
      .hasAttribute('data-test-drop');
    await click('button.cds--file__drop-container');
    assert.strictEqual(clicks, 1);
  });

  test('a click handler that prevents the default keeps the picker closed', async function (assert) {
    const preventDefault = (event: MouseEvent) => event.preventDefault();

    await render(
      <template>
        <FileUploaderDropContainer {{on "click" preventDefault}} />
      </template>,
    );

    const input = find('input[type="file"]') as HTMLInputElement;
    let opened = false;

    input.addEventListener('click', () => (opened = true));
    await click('.cds--file-browse-btn');

    assert.false(opened);
  });

  test('clicking the drop area button clicks the hidden input', async function (assert) {
    await render(<template><FileUploaderDropContainer /></template>);

    const input = find('input[type="file"]') as HTMLInputElement;
    let clicked = false;

    input.addEventListener('click', () => (clicked = true));

    await click('.cds--file-browse-btn');

    assert.true(clicked);
  });

  test('selecting a file via the input calls @onAddFiles', async function (assert) {
    let received: File[] = [];

    const onAddFiles = (_event: Event, data: { addedFiles: File[] }) => {
      received = data.addedFiles;
    };

    await render(
      <template>
        <FileUploaderDropContainer @onAddFiles={{onAddFiles}} />
      </template>,
    );

    const input = find('input[type="file"]') as HTMLInputElement;

    setInputFiles(input, [new File(['x'], 'a.txt')]);
    await triggerEvent(input, 'change');

    assert.strictEqual(received.length, 1);
  });

  test('@disabled prevents the click handler from opening the file picker', async function (assert) {
    await render(
      <template><FileUploaderDropContainer @disabled={{true}} /></template>,
    );

    const input = find('input[type="file"]') as HTMLInputElement;
    let clicked = false;

    input.addEventListener('click', () => (clicked = true));

    await click('.cds--file-browse-btn');

    assert.false(clicked);
    assert
      .dom('.cds--file-browse-btn')
      .hasClass('cds--file-browse-btn--disabled');
  });
});
