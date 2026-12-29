import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  find,
  getRootElement,
  render,
  settled,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { spokenText } from '#src/components/ai-chat/-spoken-text.ts';
import AudioPlayer from '#src/components/ai-chat/audio-player.gts';
import VideoPlayer from '#src/components/ai-chat/video-player.gts';

import type { ComponentLike } from '@glint/template';

const PLAYERS: {
  name: string;
  Player: ComponentLike<{ Args: { source: string } }>;
  media: string;
  source: string;
}[] = [
  {
    name: 'Audio player',
    Player: AudioPlayer,
    media: 'audio',
    source: '/never-loads.wav',
  },
  {
    name: 'Video player',
    Player: VideoPlayer,
    media: 'video',
    source: '/never-loads.mp4',
  },
];

module('Integration | Component | ai-chat/media status', (hooks) => {
  setupRenderingTest(hooks);

  const src = Object.getOwnPropertyDescriptor(
    HTMLMediaElement.prototype,
    'src',
  )!;

  // Nothing loads, so a test says when it's ready or fails.
  hooks.beforeEach(() => {
    Object.defineProperty(HTMLMediaElement.prototype, 'src', {
      configurable: true,
      set() {},
    });
  });

  hooks.afterEach(() => {
    Object.defineProperty(HTMLMediaElement.prototype, 'src', src);
  });

  // A screen reader says nothing of a region that arrives with its text.
  for (const { name, Player, media, source } of PLAYERS) {
    test(`${name} says it loads and is ready in a region that was there before`, async function (assert) {
      const rendered = render(
        <template><Player @source={{source}} /></template>,
      );

      await waitUntil(() => find('[role="status"]'));
      const region = find('[role="status"]');

      assert.dom(region).hasText('', 'it arrives empty');

      await rendered;
      assert.dom(region).hasText(`${name} loading`);

      find(media)!.dispatchEvent(new Event('loadedmetadata'));
      await settled();
      assert.dom(region).hasText(`${name} ready`);
      assert.strictEqual(
        spokenText(getRootElement()),
        `${name} ${name} - Ready`,
        'SessionShell leaves it out of an answer, or it would be read twice',
      );

      find(media)!.dispatchEvent(new Event('error'));
      await settled();
      assert.dom(region).hasText('', 'the alert says the rest');
      assert.dom('[role="status"]').exists({ count: 1 });
    });

    test(`${name} says it's ready again after a quick change of @source`, async function (assert) {
      const current = tracked(source);

      await render(<template><Player @source={{current.value}} /></template>);
      find(media)!.dispatchEvent(new Event('loadedmetadata'));
      await settled();

      const region = find('[role="status"]');

      assert.dom(region).hasText(`${name} ready`);

      current.value = `${source}?another`;
      await waitUntil(() => region?.textContent === '');
      find(media)!.dispatchEvent(new Event('loadedmetadata'));
      await settled();
      assert.dom(region).hasText(`${name} ready`);
    });

    test(`${name} doesn't say it loads when it's soon ready`, async function (assert) {
      const rendered = render(
        <template><Player @source={{source}} /></template>,
      );

      await waitUntil(() => find(media));
      find(media)!.dispatchEvent(new Event('loadedmetadata'));
      await rendered;

      assert.dom('[role="status"]').hasText(`${name} ready`);
    });
  }
});
