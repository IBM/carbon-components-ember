import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, focus, settled, find } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Component from '@glimmer/component';
import FileUploads, {
  FileStatusValue,
} from '#src/components/ai-chat/file-uploads.gts';
import { waitForAnimationFrame } from '../../helpers';

import type Owner from '@ember/owner';
import type { FileUpload } from '#src/components/ai-chat/file-uploads.gts';

module('Integration | Component | ai-chat/FileUploads', (hooks) => {
  setupRenderingTest(hooks);

  test('renders one FileUploadItem per upload, nothing when empty', async function (assert) {
    const uploads = [
      {
        id: '1',
        file: new File(['a'], 'a.txt', { type: 'text/plain' }),
        status: FileStatusValue.EDIT,
      },
      {
        id: '2',
        file: new File(['b'], 'b.txt', { type: 'text/plain' }),
        status: FileStatusValue.EDIT,
      },
    ];

    await render(<template><FileUploads @uploads={{uploads}} /></template>);

    assert.dom('.cds-aichat-file-upload-item').exists({ count: 2 });
  });

  test('an empty @uploads renders no container, but keeps its live regions mounted', async function (assert) {
    const uploads: never[] = [];

    await render(<template><FileUploads @uploads={{uploads}} /></template>);

    assert.dom('.cds-aichat-file-uploads__gradient-wrapper').doesNotExist();
    assert.dom('.cds-aichat-file-uploads__live-region').exists({ count: 4 });
  });

  test('seeding the initial uploads does not produce an "added" announcement', async function (assert) {
    const uploads = [
      {
        id: '1',
        file: new File(['a'], 'a.txt', { type: 'text/plain' }),
        status: FileStatusValue.EDIT,
      },
    ];

    await render(<template><FileUploads @uploads={{uploads}} /></template>);

    const regions = document.querySelectorAll(
      '.cds-aichat-file-uploads__live-region',
    );

    assert.strictEqual(regions[0]?.textContent, '');
    assert.strictEqual(regions[1]?.textContent, '');
  });

  test('a newly-added file after initial render is announced', async function (assert) {
    class Demo extends Component {
      @tracked uploads = [
        {
          id: '1',
          file: new File(['a'], 'a.txt', { type: 'text/plain' }),
          status: FileStatusValue.EDIT,
        },
      ];

      addOne = () => {
        this.uploads = [
          ...this.uploads,
          {
            id: '2',
            file: new File(['b'], 'b.txt', { type: 'text/plain' }),
            status: FileStatusValue.EDIT,
          },
        ];
      };

      <template>
        <FileUploads @uploads={{this.uploads}} />
        <button
          type="button"
          class="add-one"
          {{on "click" this.addOne}}
        >add</button>
      </template>
    }

    await render(<template><Demo /></template>);
    await click('.add-one');

    const text = [
      ...document.querySelectorAll('.cds-aichat-file-uploads__live-region'),
    ]
      .map((el) => el.textContent)
      .join('');

    assert.true(
      text.includes('added'),
      `expected an "added" announcement, got: "${text}"`,
    );
  });

  test('@onRemove is called and a removal is announced', async function (assert) {
    const calls: string[] = [];
    const onRemove = (detail: { fileId: string }) => calls.push(detail.fileId);
    const uploads = [
      {
        id: '1',
        file: new File(['a'], 'a.txt', { type: 'text/plain' }),
        status: FileStatusValue.EDIT,
      },
    ];

    await render(
      <template>
        <FileUploads @uploads={{uploads}} @onRemove={{onRemove}} />
      </template>,
    );

    await click('.cds--file-close');

    assert.deepEqual(calls, ['1']);
    const text = [
      ...document.querySelectorAll('.cds-aichat-file-uploads__live-region'),
    ]
      .map((el) => el.textContent)
      .join('');

    assert.true(
      text.includes('removed'),
      `expected a "removed" announcement, got: "${text}"`,
    );
  });

  test('a failed upload is listed first and announced assertively, with its reason', async function (assert) {
    class Demo extends Component {
      @tracked uploads: FileUpload[] = [
        {
          id: '1',
          file: new File(['a'], 'a.txt', { type: 'text/plain' }),
          status: FileStatusValue.EDIT,
        },
        {
          id: '2',
          file: new File(['b'], 'b.txt', { type: 'text/plain' }),
          status: FileStatusValue.EDIT,
        },
      ];

      fail = () => {
        this.uploads = this.uploads.map((upload) =>
          upload.id === '2'
            ? { ...upload, isError: true, errorMessage: 'Too large' }
            : upload,
        );
      };

      <template>
        <FileUploads @uploads={{this.uploads}} />
        <button
          type="button"
          class="fail"
          {{on "click" this.fail}}
        >fail</button>
      </template>
    }

    await render(<template><Demo /></template>);
    await click('.fail');

    assert
      .dom('.cds-aichat-file-upload-item:first-child')
      .hasAttribute('aria-invalid', 'true')
      .hasAttribute(
        'aria-label',
        'b.txt. There was an error uploading the file. Too large',
      );
    assert
      .dom('[aria-live="assertive"]:not(:empty)')
      .hasText('There was an error uploading the file. Too large');
  });

  test('the same failures in a new order are not announced again', async function (assert) {
    const failure = (id: string): FileUpload => ({
      id,
      file: new File([id], `${id}.txt`, { type: 'text/plain' }),
      status: FileStatusValue.EDIT,
      isError: true,
      errorMessage: `${id} is too large`,
    });
    const uploads = tracked<FileUpload[]>([failure('a'), failure('b')]);

    await render(
      <template><FileUploads @uploads={{uploads.value}} /></template>,
    );
    const regions = () =>
      [...document.querySelectorAll('[aria-live="assertive"]')].map(
        (region) => region.textContent,
      );
    const announced = regions();

    assert.true(announced.some(Boolean), 'announced at mount');

    uploads.value = [...uploads.value].reverse();
    await settled();

    assert.deepEqual(regions(), announced);
  });

  test('@getRemoveFileLabel names each remove button', async function (assert) {
    const uploads = [
      {
        id: '1',
        file: new File(['a'], 'a.txt', { type: 'text/plain' }),
        status: FileStatusValue.EDIT,
      },
    ];
    const getRemoveFileLabel = ({ name }: { name?: string }) => `Drop ${name}`;

    await render(
      <template>
        <FileUploads
          @uploads={{uploads}}
          @getRemoveFileLabel={{getRemoveFileLabel}}
        />
      </template>,
    );

    assert.dom('.cds--file-close').hasAttribute('aria-label', 'Drop a.txt');
  });

  test('failures present at mount are announced', async function (assert) {
    const uploads = [
      {
        id: '1',
        file: new File(['a'], 'a.txt', { type: 'text/plain' }),
        status: FileStatusValue.EDIT,
        isError: true,
        errorMessage: 'Too large',
      },
    ];

    await render(<template><FileUploads @uploads={{uploads}} /></template>);

    assert
      .dom('[aria-live="assertive"]:not(:empty)')
      .hasText('There was an error uploading the file. Too large');
  });

  test('@getFileUploadFailureText words the announcement and the chip', async function (assert) {
    const uploads = [
      {
        id: '1',
        file: new File(['a'], 'a.txt', { type: 'text/plain' }),
        status: FileStatusValue.EDIT,
        isError: true,
        errorMessage: 'Too large',
      },
    ];
    const getFileUploadFailureText = ({ messages }: { messages: string[] }) =>
      `Failed: ${messages.join(', ')}`;

    await render(
      <template>
        <FileUploads
          @uploads={{uploads}}
          @getFileUploadFailureText={{getFileUploadFailureText}}
        />
      </template>,
    );

    assert
      .dom('[aria-live="assertive"]:not(:empty)')
      .hasText('Failed: Too large');
    assert
      .dom('.cds-aichat-file-upload-item')
      .hasAttribute('aria-label', 'a.txt. Failed: Too large');
  });

  test('an empty @uploadFailureLabel leaves no stray space', async function (assert) {
    const uploads = [
      {
        id: '1',
        file: new File(['a'], 'a.txt', { type: 'text/plain' }),
        status: FileStatusValue.EDIT,
        isError: true,
        errorMessage: 'Too large',
      },
    ];

    await render(
      <template>
        <FileUploads @uploads={{uploads}} @uploadFailureLabel="" />
      </template>,
    );

    assert.dom('[aria-live="assertive"]:not(:empty)').hasText('Too large');
    assert
      .dom('[aria-live="assertive"]:not(:empty)')
      .hasProperty('textContent', 'Too large');
  });

  test('the overflow fade follows files being added and removed', async function (assert) {
    const file = (name: string) => ({
      id: name,
      file: new File(['x'], `${name}.txt`, { type: 'text/plain' }),
      status: FileStatusValue.EDIT,
    });
    const uploads = tracked([file('a')]);
    const overflow = 'cds-aichat-file-uploads__gradient-wrapper--overflow';

    // A ResizeObserver reports in one frame and observeResize calls in the next.
    const measured = async () => {
      await waitForAnimationFrame();
      await waitForAnimationFrame();
      await waitForAnimationFrame();
      await settled();
    };

    await render(
      <template>
        <div data-test-box><FileUploads @uploads={{uploads.value}} /></div>
      </template>,
    );
    (find('[data-test-box]') as HTMLElement).style.width = '320px';
    await measured();

    uploads.value = [...uploads.value, file('b'), file('c'), file('d')];
    await settled();
    await measured();

    assert.dom('.cds-aichat-file-uploads__gradient-wrapper').hasClass(overflow);

    uploads.value = [file('a')];
    await settled();
    await measured();

    assert
      .dom('.cds-aichat-file-uploads__gradient-wrapper')
      .doesNotHaveClass(overflow);
  });

  module('focus after a reorder', function () {
    class Demo extends Component<{ Args: { onReady: (demo: Demo) => void } }> {
      @tracked uploads: FileUpload[] = [
        {
          id: '1',
          file: new File(['a'], 'a.txt', { type: 'text/plain' }),
          status: FileStatusValue.EDIT,
        },
        {
          id: '2',
          file: new File(['b'], 'b.txt', { type: 'text/plain' }),
          status: FileStatusValue.EDIT,
        },
      ];

      constructor(owner: Owner, args: { onReady: (demo: Demo) => void }) {
        super(owner, args);
        args.onReady(this);
      }

      fail = () => {
        this.uploads = this.uploads.map((upload) =>
          upload.id === '2' ? { ...upload, isError: true } : upload,
        );
      };

      <template>
        <FileUploads @uploads={{this.uploads}} />
        <input class="outside" />
      </template>
    }

    test('a focused chip keeps its focus when it moves', async function (assert) {
      let demo!: Demo;

      const ready = (d: Demo) => {
        demo = d;
      };

      await render(<template><Demo @onReady={{ready}} /></template>);
      await focus('.cds--file-close[aria-label="Remove a.txt"]');

      demo.fail();
      await settled();

      assert
        .dom('.cds-aichat-file-upload-item:last-child .cds--file-close')
        .isFocused();
    });

    test('focus the user moved elsewhere is left alone', async function (assert) {
      let demo!: Demo;

      const ready = (d: Demo) => {
        demo = d;
      };

      await render(<template><Demo @onReady={{ready}} /></template>);
      await focus('.outside');

      demo.fail();
      await settled();

      assert.dom('.outside').isFocused();
    });
  });
});
