import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, rerender, click, waitUntil, find } from '@ember/test-helpers';
import FileUploadItem from '#src/components/ai-chat/file-upload-item.gts';
import { tracked } from '@glimmer/tracking';

module('Integration | Component | ai-chat/FileUploadItem', (hooks) => {
  setupRenderingTest(hooks);

  test('renders the file name and a file-type icon for a known extension', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['hello'], 'report.pdf', { type: 'application/pdf' }),
      status: 'edit' as const,
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    assert.dom('.cds--file-filename').hasText('report.pdf');
    assert.dom('.cds-aichat-file-upload-item__icon svg').exists();
  });

  test('status "edit" renders a remove button that calls @onRemove with the file id', async function (assert) {
    const calls: string[] = [];
    const upload = {
      id: '42',
      file: new File(['x'], 'notes.txt', { type: 'text/plain' }),
      status: 'edit' as const,
    };
    const onRemove = (detail: { fileId: string }) => calls.push(detail.fileId);

    await render(
      <template>
        <FileUploadItem @upload={{upload}} @onRemove={{onRemove}} />
      </template>,
    );

    await click('.cds--file-close');
    assert.deepEqual(calls, ['42']);
  });

  test('the status icon sits in cds--file__state-container, so @carbon/styles styles it', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], 'a.txt', { type: 'text/plain' }),
      status: 'edit' as const,
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    assert.dom('.cds--file__state-container .cds--file-close').exists();
  });

  test('status "uploading" shows a loading indicator, not a remove button', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], 'a.txt', { type: 'text/plain' }),
      status: 'uploading' as const,
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    assert.dom('.cds--file-loading').exists();
    assert.dom('.cds--file-close').doesNotExist();
  });

  test('status "success" shows a checkmark, not a remove/loading affordance', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], 'a.txt', { type: 'text/plain' }),
      status: 'success' as const,
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    await waitUntil(() => find('.cds--file-complete'));
    assert
      .dom('svg.cds--file-complete')
      .hasAttribute('aria-label', 'File uploaded')
      .hasText('File uploaded');
    assert.dom('.cds--file-close').doesNotExist();
    assert.dom('.cds--file-loading').doesNotExist();
  });

  test('status "complete" (settled) renders no status affordance at all', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], 'a.txt', { type: 'text/plain' }),
      status: 'complete' as const,
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    assert.dom('.cds--file-loading').doesNotExist();
    assert.dom('.cds--file-close').doesNotExist();
  });

  test('@readOnly hides the status affordance even for an uploading status', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], 'a.txt', { type: 'text/plain' }),
      status: 'uploading' as const,
    };

    await render(
      <template>
        <FileUploadItem @readOnly={{true}} @upload={{upload}} />
      </template>,
    );

    assert.dom('.cds--file-loading').doesNotExist();
  });

  test('a failed chip names its error and hides the form requirement block', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], 'a.txt', { type: 'text/plain' }),
      status: 'edit' as const,
      isError: true,
      errorMessage: 'Too large',
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    assert
      .dom('.cds-aichat-file-upload-item')
      .hasAttribute('aria-invalid', 'true')
      .hasAttribute('aria-label', 'a.txt. Too large');
    assert.dom('.cds--form-requirement').isNotVisible();
    assert.dom('.cds--form-requirement__title').hasText('Too large');
    assert.dom('.cds--file-invalid + .cds--file-close').exists();
  });

  test('the form requirement block is hidden without an error', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], 'a.txt', { type: 'text/plain' }),
      status: 'edit' as const,
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    assert.dom('.cds--form-requirement').isNotVisible();
  });

  test('read-only, isError alone hides the block but error text still shows', async function (assert) {
    const file = new File(['x'], 'a.txt', { type: 'text/plain' });
    const upload = tracked({
      id: '1',
      file,
      status: 'edit' as const,
      isError: true,
      errorMessage: undefined as string | undefined,
    });

    await render(
      <template>
        <FileUploadItem @readOnly={{true}} @upload={{upload.value}} />
      </template>,
    );
    assert.dom('.cds--form-requirement').isNotVisible();

    upload.value = { ...upload.value, errorMessage: 'Too large' };
    await rerender();
    assert.dom('.cds--form-requirement').isVisible();
    // Carbon collapses a form requirement outside a form field.
    assert.true(
      find('.cds--form-requirement__title')!.getBoundingClientRect().height > 0,
    );
  });

  test('a FileAttachment with no live File uses its stated name/type', async function (assert) {
    const attachment = {
      id: '1',
      name: 'archive.zip',
      mimeType: 'application/zip',
    };

    await render(
      <template>
        <FileUploadItem @readOnly={{true}} @upload={{attachment}} />
      </template>,
    );

    assert.dom('.cds--file-filename').hasText('archive.zip');
    assert.dom('.cds-aichat-file-upload-item__icon svg').exists();
  });

  test('an image file renders a preview via an object URL, without crashing on first render', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], 'photo.png', { type: 'image/png' }),
      status: 'edit' as const,
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    assert.dom('.cds-aichat-file-upload-item__preview').exists();
    const src = find('.cds-aichat-file-upload-item__preview')?.getAttribute(
      'src',
    );

    assert.ok(
      src?.startsWith('blob:'),
      'renders a blob: object URL for the preview src',
    );
  });

  test('a video file renders a preview via an object URL, without crashing on first render', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], 'clip.mp4', { type: 'video/mp4' }),
      status: 'edit' as const,
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    assert.dom('.cds-aichat-file-upload-item__preview-wrapper').exists();
    const src = find('.cds-aichat-file-upload-item__preview')?.getAttribute(
      'src',
    );

    assert.ok(
      src?.startsWith('blob:'),
      'renders a blob: object URL for the preview src',
    );
  });

  test('changing @upload to a different File (same instance) revokes the old object URL and mints a new one', async function (assert) {
    // eslint-disable-next-line @typescript-eslint/unbound-method -- saved only to restore after stubbing
    const originalRevoke = URL.revokeObjectURL;
    const revoked: string[] = [];

    URL.revokeObjectURL = (url: string) => {
      revoked.push(url);
      originalRevoke.call(URL, url);
    };

    try {
      const upload = tracked({
        id: '1',
        file: new File(['a'], 'first.png', { type: 'image/png' }),
        status: 'edit' as const,
      });

      await render(
        <template><FileUploadItem @upload={{upload.value}} /></template>,
      );
      const firstSrc = find(
        '.cds-aichat-file-upload-item__preview',
      )?.getAttribute('src');

      upload.value = {
        id: '1',
        file: new File(['b'], 'second.png', { type: 'image/png' }),
        status: 'edit' as const,
      };
      await rerender();

      const secondSrc = find(
        '.cds-aichat-file-upload-item__preview',
      )?.getAttribute('src');

      assert.notStrictEqual(
        firstSrc,
        secondSrc,
        'a new File identity produces a new object URL, on the same component instance',
      );
      assert.deepEqual(
        revoked,
        [firstSrc],
        'the previous object URL was revoked exactly once, and no more',
      );
    } finally {
      URL.revokeObjectURL = originalRevoke;
    }
  });

  test('@removeFileNamedLabel names the remove button, and an unnamed file reads "Remove file"', async function (assert) {
    const named = {
      id: '1',
      file: new File(['x'], 'notes.txt', { type: 'text/plain' }),
      status: 'edit' as const,
    };
    const unnamed = {
      id: '2',
      file: new File(['x'], '', { type: 'text/plain' }),
      status: 'edit' as const,
    };

    await render(
      <template>
        <FileUploadItem
          @upload={{named}}
          @removeFileNamedLabel="Drop notes.txt"
        />
        <FileUploadItem @upload={{unnamed}} />
      </template>,
    );

    const [first, second] = [...document.querySelectorAll('.cds--file-close')];

    assert.dom(first).hasAttribute('aria-label', 'Drop notes.txt');
    assert.dom(second).hasAttribute('aria-label', 'Remove file');
  });

  test('@errorDescription is the failure in the chip name and marks it invalid', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], 'notes.txt', { type: 'text/plain' }),
      status: 'edit' as const,
      isError: true,
    };

    await render(
      <template>
        <FileUploadItem @upload={{upload}} @errorDescription="Too large" />
      </template>,
    );

    assert
      .dom('.cds-aichat-file-upload-item')
      .hasAttribute('aria-invalid', 'true')
      .hasAttribute('aria-label', 'notes.txt. Too large');
  });

  test('a failed chip for an unnamed file still states its failure', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], '', { type: 'text/plain' }),
      status: 'edit' as const,
      isError: true,
      errorMessage: 'Too large',
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    assert
      .dom('.cds-aichat-file-upload-item')
      .hasAttribute('aria-label', 'Attachment. Too large');
  });

  test('an image preview is a link that opens the image in a new tab', async function (assert) {
    const upload = {
      id: '1',
      file: new File(['x'], 'photo.png', { type: 'image/png' }),
      status: 'edit' as const,
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    assert
      .dom('a.cds-aichat-file-upload-item__preview-wrapper')
      .hasAttribute('aria-label', 'Open image')
      .hasAttribute('target', '_blank')
      .hasAttribute('rel', 'noopener noreferrer');
    assert
      .dom('a.cds-aichat-file-upload-item__preview-wrapper')
      .hasAttribute(
        'href',
        find('.cds-aichat-file-upload-item__preview')!.getAttribute('src')!,
      );
  });

  test("an SVG file's preview isn't a link, as its blob URL would run its scripts in the app's origin", async function (assert) {
    const upload = {
      id: '1',
      file: new File(['<svg/>'], 'logo.svg', { type: 'image/svg+xml' }),
      status: 'edit' as const,
    };

    await render(<template><FileUploadItem @upload={{upload}} /></template>);

    assert.dom('a.cds-aichat-file-upload-item__preview-wrapper').doesNotExist();
    assert
      .dom(
        'span.cds-aichat-file-upload-item__preview-wrapper .cds-aichat-file-upload-item__preview',
      )
      .exists();
  });

  test("an attachment's preview is a link, unless its URL is a blob URL, whose type it can't know", async function (assert) {
    const blobURL = URL.createObjectURL(
      new Blob(
        ['<svg xmlns="http://www.w3.org/2000/svg" width="1" height="1"/>'],
        {
          type: 'image/svg+xml',
        },
      ),
    );
    const dataURL =
      'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';
    const remote = {
      id: '1',
      name: 'photo.png',
      mimeType: 'image/png',
      url: dataURL,
    };
    const blob = {
      id: '2',
      name: 'photo.png',
      mimeType: 'image/png',
      url: blobURL,
    };
    // Parsed, it's the same blob URL.
    const spelled = { ...blob, id: '3', url: ` BLOB:${blobURL.slice(5)}` };

    await render(
      <template>
        <FileUploadItem class="remote" @upload={{remote}} />
        <FileUploadItem class="blob" @upload={{blob}} />
        <FileUploadItem class="spelled" @upload={{spelled}} />
      </template>,
    );

    assert
      .dom('.remote a.cds-aichat-file-upload-item__preview-wrapper')
      .hasAttribute('href', dataURL);
    assert
      .dom('.blob a.cds-aichat-file-upload-item__preview-wrapper')
      .doesNotExist();
    assert
      .dom('.blob .cds-aichat-file-upload-item__preview')
      .hasAttribute('src', blobURL);
    assert
      .dom('.spelled a.cds-aichat-file-upload-item__preview-wrapper')
      .doesNotExist();
    assert
      .dom('.spelled .cds-aichat-file-upload-item__preview')
      .hasAttribute('src', spelled.url);
    URL.revokeObjectURL(blobURL);
  });
});
