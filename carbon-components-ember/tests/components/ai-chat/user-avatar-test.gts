import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, render, settled, waitUntil } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import UserAvatar from '#src/components/ai-chat/user-avatar.gts';

const PIXEL =
  'data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7';

module('Integration | Component | ai-chat/UserAvatar', (hooks) => {
  setupRenderingTest(hooks);

  test('@image renders the profile image, with @label as its alt text', async function (assert) {
    await render(
      <template>
        <UserAvatar @name="Alice" @image={{PIXEL}} @label="Agent avatar" />
      </template>,
    );

    assert.dom('img').hasAttribute('src', PIXEL);
    assert.dom('img').hasAttribute('alt', 'Agent avatar');
    assert.dom('.cds-aichat-user-avatar__initial').doesNotExist();
  });

  test('an image without a label has an empty alt', async function (assert) {
    await render(<template><UserAvatar @image={{PIXEL}} /></template>);

    assert.dom('img').hasAttribute('alt', '');
  });

  test('without an image, @name gives its first character as the initial', async function (assert) {
    await render(
      <template><UserAvatar @name="  alice" @label="Alice" /></template>,
    );

    assert.dom('img').doesNotExist();
    assert.dom('.cds-aichat-user-avatar__letter').hasText('a');
    assert.dom('.cds-aichat-user-avatar__icon').doesNotExist();
  });

  test('with @label the initial is an image named by it', async function (assert) {
    await render(
      <template><UserAvatar @name="Alice" @label="Agent avatar" /></template>,
    );

    assert
      .dom('.cds-aichat-user-avatar__initial')
      .hasAttribute('role', 'img')
      .hasAttribute('aria-label', 'Agent avatar')
      .doesNotHaveAttribute('aria-hidden');
  });

  test('without @label the initial is hidden from assistive technology', async function (assert) {
    await render(<template><UserAvatar @name="Alice" /></template>);

    assert
      .dom('.cds-aichat-user-avatar__initial')
      .hasAttribute('aria-hidden', 'true')
      .doesNotHaveAttribute('role')
      .doesNotHaveAttribute('aria-label');
  });

  test('a name with characters beyond U+00FE gets the icon', async function (assert) {
    await render(<template><UserAvatar @name="李雷" /></template>);

    assert.dom('.cds-aichat-user-avatar__initial').doesNotExist();
    assert.dom('.cds-aichat-user-avatar__icon svg').exists();
  });

  test('no name and no image gets the icon, named by @label', async function (assert) {
    await render(<template><UserAvatar @label="Guest" /></template>);

    assert
      .dom('.cds-aichat-user-avatar__icon')
      .hasAttribute('role', 'img')
      .hasAttribute('aria-label', 'Guest');
    assert
      .dom('.cds-aichat-user-avatar__icon svg')
      .hasClass('cds-aichat-user-avatar__icon-svg')
      .hasAttribute('aria-hidden', 'true');
  });

  // `/missing.png` is a real 404, so the browser fires `error` itself.
  test('a failed image falls back to the initial', async function (assert) {
    await render(
      <template><UserAvatar @name="Alice" @image="/missing.png" /></template>,
    );
    await waitUntil(() => !find('img'));

    assert.dom('.cds-aichat-user-avatar__letter').hasText('A');
  });

  test('a failed image falls back to the icon without a usable name', async function (assert) {
    await render(<template><UserAvatar @image="/missing.png" /></template>);
    await waitUntil(() => !find('img'));

    assert.dom('.cds-aichat-user-avatar__icon svg').exists();
  });

  test('a new @image is tried after one failed', async function (assert) {
    const image = tracked('/missing.png');

    await render(
      <template><UserAvatar @name="Alice" @image={{image.value}} /></template>,
    );
    await waitUntil(() => !find('img'));

    image.value = PIXEL;
    await waitUntil(() => find('img'));

    assert.dom('img').hasAttribute('src', PIXEL);
    assert.dom('.cds-aichat-user-avatar__initial').doesNotExist();
  });

  test('an image that failed is tried again when @image goes to another image and back', async function (assert) {
    const image = tracked('/missing.png');
    const tried: string[] = [];
    const observer = new MutationObserver((records) => {
      for (const record of records) {
        const targets = [record.target, ...record.addedNodes].filter(
          (node) => node instanceof HTMLImageElement,
        );

        for (const img of targets) {
          tried.push(img.getAttribute('src') ?? '');
        }
      }
    });

    await render(
      <template><UserAvatar @name="Alice" @image={{image.value}} /></template>,
    );
    await waitUntil(() => !find('img'));

    observer.observe(document.querySelector('.cds-aichat-user-avatar')!, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ['src'],
    });

    image.value = PIXEL;
    await waitUntil(() => find('img'));

    image.value = '/missing.png';
    await settled();
    observer.disconnect();

    assert.deepEqual(tried, [PIXEL, '/missing.png']);
  });

  test('@width and @height size the avatar', async function (assert) {
    await render(
      <template>
        <UserAvatar @name="A" @width="48px" @height="40px" />
      </template>,
    );

    const avatar = document.querySelector<HTMLElement>(
      '.cds-aichat-user-avatar',
    )!;

    assert.strictEqual(avatar.style.inlineSize, '48px');
    assert.strictEqual(avatar.style.blockSize, '40px');
  });

  test('the size is left to the stylesheet without @width and @height', async function (assert) {
    await render(<template><UserAvatar @name="A" /></template>);

    const avatar = document.querySelector<HTMLElement>(
      '.cds-aichat-user-avatar',
    )!;

    assert.strictEqual(avatar.style.inlineSize, '');
    assert.strictEqual(avatar.style.blockSize, '');
    assert.strictEqual(getComputedStyle(avatar).width, '32px');
  });

  test('...attributes land on the root', async function (assert) {
    await render(
      <template>
        <UserAvatar @name="A" data-test-avatar class="extra" />
      </template>,
    );

    assert
      .dom('.cds-aichat-user-avatar')
      .hasAttribute('data-test-avatar')
      .hasClass('extra');
  });
});
