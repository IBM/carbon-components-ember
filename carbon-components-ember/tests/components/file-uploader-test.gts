import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  find,
  findAll,
  rerender,
  triggerEvent,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import FeatureFlags from '#src/components/feature-flags.gts';
import FileUploader from '#src/components/file-uploader.gts';
import { setInputFiles } from '../helpers';

import type {
  FileUploaderChange,
  FileUploaderDeletion,
  FileUploaderFileItem,
  FileUploaderSignature,
} from '#src/components/file-uploader.gts';

async function selectFiles(files: File[]) {
  const input = find('input[type="file"]') as HTMLInputElement;

  setInputFiles(input, files);
  await triggerEvent(input, 'change');
}

const names = (items: FileUploaderFileItem[]) => items.map((item) => item.name);

module('Integration | Component | FileUploader', (hooks) => {
  setupRenderingTest(hooks);

  test('renders label title, description, and the upload button', async function (assert) {
    await render(
      <template>
        <FileUploader
          @labelTitle="Upload files"
          @labelDescription="Max file size is 1 MB."
          @buttonLabel="Add file"
          @filenameStatus="uploading"
        />
      </template>,
    );

    assert.dom('.cds--file--label').hasText('Upload files');
    assert.dom('.cds--label-description').hasText('Max file size is 1 MB.');
    assert.dom('button').hasText('Add file');
    assert.dom('.cds--file-container').exists();
  });

  test('selecting a file adds it to the list with @filenameStatus applied', async function (assert) {
    await render(
      <template><FileUploader @filenameStatus="complete" /></template>,
    );

    await selectFiles([new File(['x'], 'report.pdf')]);

    assert.dom('.cds--file__selected-file').exists({ count: 1 });
    assert.dom('.cds--file-filename').hasText('report.pdf');
    await waitUntil(() => find('.cds--file-complete'));
    assert.dom('.cds--file-complete').exists();
  });

  test('@size sizes the selected files, which have no size by default', async function (assert) {
    const size = tracked<FileUploaderSignature['Args']['size']>(undefined);

    await render(
      <template>
        <FileUploader @filenameStatus="complete" @size={{size.value}} />
      </template>,
    );
    await selectFiles([new File(['x'], 'report.pdf')]);

    assert
      .dom('.cds--file__selected-file')
      .doesNotHaveClass('cds--file__selected-file--md')
      .doesNotHaveClass('cds--layout--size-md');

    size.value = 'field';
    await rerender();
    assert
      .dom('.cds--file__selected-file')
      .hasClass('cds--file__selected-file--md')
      .hasClass('cds--layout--size-md');
  });

  test('@multiple accumulates files, single mode replaces the selection', async function (assert) {
    await render(
      <template>
        <FileUploader @filenameStatus="complete" @multiple={{true}} />
      </template>,
    );

    await selectFiles([new File(['x'], 'one.txt')]);
    await selectFiles([new File(['x'], 'two.txt')]);

    assert.dom('.cds--file__selected-file').exists({ count: 2 });

    await render(
      <template><FileUploader @filenameStatus="complete" /></template>,
    );

    await selectFiles([new File(['x'], 'one.txt')]);
    await selectFiles([new File(['x'], 'two.txt')]);

    assert.dom('.cds--file__selected-file').exists({ count: 1 });
    assert.dom('.cds--file-filename').hasText('two.txt');
  });

  test('@maxFileSize filters oversized files out of the rendered list', async function (assert) {
    await render(
      <template>
        <FileUploader @filenameStatus="complete" @maxFileSize={{5}} />
      </template>,
    );

    await selectFiles([
      new File(['this is way more than five bytes'], 'big.txt'),
    ]);

    assert.dom('.cds--file__selected-file').doesNotExist();
  });

  test('@onAddFiles and @onChange fire when files are added', async function (assert) {
    let addFilesCount = 0;
    const changes: FileUploaderChange[] = [];
    const onAddFiles = () => addFilesCount++;

    const onChange = (_event: Event, data: FileUploaderChange) => {
      changes.push(data);
    };

    await render(
      <template>
        <FileUploader
          @filenameStatus="complete"
          @multiple={{true}}
          @onAddFiles={{onAddFiles}}
          @onChange={{onChange}}
        />
      </template>,
    );

    const report = new File(['x'], 'report.pdf');

    await selectFiles([new File(['x'], 'a.txt')]);
    await selectFiles([report]);

    assert.strictEqual(addFilesCount, 2);

    const [, change] = changes;

    assert.strictEqual(change?.action, 'add');

    if (change?.action === 'add') {
      assert.deepEqual(names(change.addedFiles), ['report.pdf']);
      assert.deepEqual(names(change.currentFiles), ['a.txt', 'report.pdf']);
      assert.strictEqual(change.files[1], report);
    }
  });

  test('with @filenameStatus="edit", activating a file removes it and calls @onDelete, not @onChange', async function (assert) {
    let deletion: FileUploaderDeletion | undefined;
    const actions: string[] = [];

    const onDelete = (_event: Event, data: FileUploaderDeletion) => {
      deletion = data;
    };

    const onChange = (_event: Event, data: FileUploaderChange) => {
      actions.push(data.action);
    };

    await render(
      <template>
        <FileUploader
          @filenameStatus="edit"
          @multiple={{true}}
          @onChange={{onChange}}
          @onDelete={{onDelete}}
        />
      </template>,
    );

    await selectFiles([
      new File(['x'], 'report.pdf'),
      new File(['x'], 'a.txt'),
    ]);
    assert.dom('.cds--file__selected-file').exists({ count: 2 });

    await click('.cds--file-close');

    assert.dom('.cds--file__selected-file').exists({ count: 1 });
    assert.strictEqual(deletion?.deletedFile.name, 'report.pdf');
    assert.strictEqual(deletion?.deletedFileName, 'report.pdf');
    assert.deepEqual(names(deletion?.remainingFiles ?? []), ['a.txt']);
    assert.deepEqual(names(deletion?.currentFiles ?? []), ['a.txt']);
    assert.strictEqual(deletion?.files[0]?.name, 'a.txt');
    assert.deepEqual(
      actions,
      ['add'],
      "without Carbon's enable-enhanced-file-uploader flag, as in Carbon React",
    );
  });

  test('with @filenameStatus="edit", removing a file returns focus to the upload button', async function (assert) {
    await render(<template><FileUploader @filenameStatus="edit" /></template>);

    await selectFiles([new File(['x'], 'report.pdf')]);
    await click('.cds--file-close');

    assert.dom('button').isFocused();
  });

  test('with @disabled, removing a file focuses the remove button in its place, or the one before it', async function (assert) {
    const disabled = tracked(false);

    await render(
      <template>
        <FileUploader
          @filenameStatus="edit"
          @multiple={{true}}
          @disabled={{disabled.value}}
        />
      </template>,
    );

    await selectFiles([
      new File(['a'], 'a.txt'),
      new File(['b'], 'b.txt'),
      new File(['c'], 'c.txt'),
    ]);
    disabled.value = true;
    await rerender();

    await click(findAll('.cds--file-close')[1]!);
    assert
      .dom('.cds--file__selected-file:nth-child(2) .cds--file-close')
      .isFocused("the next file's");
    assert
      .dom('.cds--file__selected-file:nth-child(2) .cds--file-filename')
      .hasText('c.txt');

    await click(findAll('.cds--file-close')[1]!);
    assert
      .dom('.cds--file__selected-file:nth-child(1) .cds--file-close')
      .isFocused('the one before it, with none after it');
  });

  test('the yielded clearFiles action resets the selected-file list, without calling @onChange', async function (assert) {
    const actions: string[] = [];

    const onChange = (_event: Event, data: FileUploaderChange) => {
      actions.push(data.action);
    };

    await render(
      <template>
        <FileUploader
          @filenameStatus="complete"
          @onChange={{onChange}}
          as |clearFiles|
        >
          <button
            type="button"
            class="clear-files"
            {{on "click" clearFiles}}
          >Clear</button>
        </FileUploader>
      </template>,
    );

    await selectFiles([new File(['x'], 'report.pdf')]);
    assert.dom('.cds--file__selected-file').exists({ count: 1 });

    await click('.clear-files');

    assert.dom('.cds--file__selected-file').doesNotExist();
    assert.deepEqual(actions, ['add']);
  });

  test("with Carbon's enable-enhanced-file-uploader flag, @onChange also reports removed and cleared files", async function (assert) {
    const calls: string[] = [];
    const changes: FileUploaderChange[] = [];
    const onDelete = () => calls.push('delete');

    const onChange = (_event: Event, data: FileUploaderChange) => {
      calls.push(`change:${data.action}`);
      changes.push(data);
    };

    await render(
      <template>
        <FeatureFlags @enableEnhancedFileUploader={{true}}>
          <FileUploader
            @filenameStatus="edit"
            @multiple={{true}}
            @onChange={{onChange}}
            @onDelete={{onDelete}}
            as |clearFiles|
          >
            <button
              type="button"
              class="clear-files"
              {{on "click" clearFiles}}
            >Clear</button>
          </FileUploader>
        </FeatureFlags>
      </template>,
    );

    await selectFiles([
      new File(['x'], 'one.txt'),
      new File(['x'], 'two.txt'),
      new File(['x'], 'three.txt'),
    ]);
    await click('.cds--file-close');
    await click('.clear-files');
    await click('.clear-files');

    assert.deepEqual(
      calls,
      ['change:add', 'delete', 'change:remove', 'change:clear'],
      'it reports the removal after @onDelete, and nothing for an empty list',
    );

    const [, removal, clear] = changes;

    assert.strictEqual(
      removal?.action === 'remove' && removal.deletedFileName,
      'one.txt',
    );
    assert.deepEqual(clear?.action === 'clear' && names(clear.clearedFiles), [
      'two.txt',
      'three.txt',
    ]);
    assert.deepEqual(clear?.currentFiles, []);
    assert.deepEqual(clear?.files, []);
  });

  test('the yielded getCurrentFiles and setCurrentFiles read and replace the files, which can be disabled', async function (assert) {
    const actions: string[] = [];

    const onChange = (_event: Event, data: FileUploaderChange) => {
      actions.push(data.action);
    };

    const disableFirst = (
      getCurrentFiles: () => FileUploaderFileItem[],
      setCurrentFiles: (files: FileUploaderFileItem[]) => void,
    ) => {
      setCurrentFiles(
        getCurrentFiles().map((item, index) =>
          index === 0 ? { ...item, disabled: true } : item,
        ),
      );
    };

    await render(
      <template>
        <FileUploader
          @filenameStatus="edit"
          @multiple={{true}}
          @onChange={{onChange}}
          as |clearFiles getCurrentFiles setCurrentFiles|
        >
          <button
            type="button"
            class="disable-first"
            {{on "click" (fn disableFirst getCurrentFiles setCurrentFiles)}}
          >Disable</button>
        </FileUploader>
      </template>,
    );

    await selectFiles([new File(['x'], 'one.txt'), new File(['x'], 'two.txt')]);
    await click('.disable-first');

    assert
      .dom('.cds--file__selected-file:first-child')
      .hasClass('cds--file__selected-file--disabled');
    assert
      .dom('.cds--file__selected-file:first-child .cds--file-close')
      .isDisabled();
    assert
      .dom('.cds--file__selected-file:last-child')
      .doesNotHaveClass('cds--file__selected-file--disabled');
    assert
      .dom('.cds--file__selected-file:last-child .cds--file-close')
      .isEnabled();
    assert.deepEqual(actions, ['add'], 'setCurrentFiles calls no callback');
  });

  test('with @filenameStatus="uploading" or "complete", the status icon is not interactive', async function (assert) {
    await render(
      <template><FileUploader @filenameStatus="uploading" /></template>,
    );

    await selectFiles([new File(['x'], 'report.pdf')]);

    assert.dom('.cds--file-close').doesNotExist();
  });

  test('@disabled disables the upload button', async function (assert) {
    await render(
      <template>
        <FileUploader @filenameStatus="uploading" @disabled={{true}} />
      </template>,
    );

    assert.dom('button').isDisabled();
  });

  test("@disabled leaves the files' remove buttons enabled, as in Carbon React", async function (assert) {
    const disabled = tracked(false);

    await render(
      <template>
        <FileUploader
          @filenameStatus="edit"
          @multiple={{true}}
          @disabled={{disabled.value}}
        />
      </template>,
    );
    await selectFiles([new File(['x'], 'report.pdf')]);

    disabled.value = true;
    await rerender();

    assert.dom('.cds--form-item > button').isDisabled();
    assert.dom('.cds--file-close').isEnabled();
    assert
      .dom('.cds--file__selected-file')
      .doesNotHaveClass('cds--file__selected-file--disabled');
  });
});
