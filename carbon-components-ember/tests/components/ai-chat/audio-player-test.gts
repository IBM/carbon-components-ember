import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  rerender,
  waitUntil,
  find,
  settled,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Component from '@glimmer/component';
import AudioPlayer from '#src/components/ai-chat/audio-player.gts';
import { ScriptLoader } from '#src/components/ai-chat/-media/script-loader.ts';

import type { SoundCloudWidget } from '#src/components/ai-chat/-audio-player/soundcloud-provider.ts';

// A real, tiny (10-sample, 8kHz mono) WAV encoded as a data URI - loads
// instantly with no network request and reliably fires a real
// `loadedmetadata` event in Chromium, unlike a network URL (which would
// either need a live external host or trip the native `error` event).
const NATIVE_AUDIO_SOURCE =
  'data:audio/wav;base64,UklGRjgAAABXQVZFZm10IBAAAAABAAEAQB8AAIA+AAACABAAZGF0YRQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA==';

const SOUNDCLOUD_SOURCE = 'https://soundcloud.com/example/example-track';

// Never with SoundCloud's real SDK: it would load from the network, and its
// global `SC` can't be deleted after a test.
function stubSoundCloudSDK() {
  type Listener = Parameters<SoundCloudWidget['bind']>[1];
  const listeners = new Map<string, Listener[]>();
  const widget = {
    bind(event: string, callback: Listener) {
      const existing = listeners.get(event) ?? [];

      existing.push(callback);
      listeners.set(event, existing);
    },
    unbind() {},
    load(_url: string, options: { auto_play: boolean; callback: () => void }) {
      options.callback();
    },
    getDuration(callback: (duration: number) => void) {
      callback(1000);
    },
    play() {
      listeners.get('play')?.forEach((cb) => cb({ currentPosition: 0 }));
    },
    pause() {
      listeners.get('pause')?.forEach((cb) => cb({ currentPosition: 0 }));
    },
  };

  window.SC = {
    Widget: Object.assign(() => widget, {
      Events: {
        PLAY: 'play',
        PLAY_PROGRESS: 'playProgress',
        PAUSE: 'pause',
        FINISH: 'finish',
        ERROR: 'error',
      },
    }),
  };
}

async function waitForReady(
  selector = '.cds-aichat-audio-player__provider--ready',
) {
  // Real `loadedmetadata`/network events back this, not app timing - give
  // CI's slower/contended runner more room than the 1000ms default.
  await waitUntil(() => find(selector), { timeout: 5000 });
}

module('Integration | Component | ai-chat/AudioPlayer', (hooks) => {
  setupRenderingTest(hooks);

  hooks.afterEach(function () {
    ScriptLoader.clearCache();
    delete (window as unknown as { SC?: unknown }).SC;
  });

  test('an unsupported source surfaces the error state and @onError, not a silent no-op', async function (assert) {
    const errors: Array<{ message: string }> = [];
    const onError = (detail: { message: string }) => errors.push(detail);

    await render(
      <template>
        <AudioPlayer
          @source="https://example.com/not-audio"
          @errorMessage="Could not play this audio"
          @onError={{onError}}
        />
      </template>,
    );

    await waitUntil(() => find('.cds-aichat-audio-player__error'));

    assert
      .dom('.cds-aichat-audio-player__error-message')
      .hasText('Could not play this audio');
    assert.strictEqual(errors.length, 1);
    assert.strictEqual(errors[0]?.message, 'Could not play this audio');
    assert
      .dom('.cds-aichat-audio-player__provider')
      .hasClass('cds-aichat-audio-player__provider--hidden');
  });

  test('a native source renders a real <audio> element and fires @onReady', async function (assert) {
    let readyCount = 0;
    const onReady = () => (readyCount += 1);

    await render(
      <template>
        <AudioPlayer @source={{NATIVE_AUDIO_SOURCE}} @onReady={{onReady}} />
      </template>,
    );

    await waitForReady();

    assert.dom('.cds-aichat-audio-player__provider audio').exists();
    assert
      .dom('.cds-aichat-audio-player__provider audio')
      .hasAttribute('controls');
    assert
      .dom('.cds-aichat-audio-player__provider audio')
      .hasAttribute('crossorigin', 'anonymous');
    assert.strictEqual(readyCount, 1);
  });

  test('native play/pause events forward through @onPlay/@onPause', async function (assert) {
    const plays: string[] = [];
    const onPlay = () => plays.push('play');
    const onPause = () => plays.push('pause');

    await render(
      <template>
        <AudioPlayer
          @source={{NATIVE_AUDIO_SOURCE}}
          @onPlay={{onPlay}}
          @onPause={{onPause}}
        />
      </template>,
    );

    await waitForReady();

    const audioElement = find(
      '.cds-aichat-audio-player__provider audio',
    ) as HTMLAudioElement;

    audioElement.dispatchEvent(new Event('play'));
    audioElement.dispatchEvent(new Event('pause'));
    await settled();

    assert.deepEqual(plays, ['play', 'pause']);
  });

  test('@playing toggling after ready calls the provider play/pause methods', async function (assert) {
    // eslint-disable-next-line @typescript-eslint/unbound-method -- saved only to restore after stubbing
    const originalPlay = HTMLMediaElement.prototype.play;
    // eslint-disable-next-line @typescript-eslint/unbound-method -- saved only to restore after stubbing
    const originalPause = HTMLMediaElement.prototype.pause;
    let playCalls = 0;
    let pauseCalls = 0;

    HTMLMediaElement.prototype.play = function (this: HTMLMediaElement) {
      playCalls += 1;

      return originalPlay.call(this).catch(() => {});
    };

    HTMLMediaElement.prototype.pause = function (this: HTMLMediaElement) {
      pauseCalls += 1;

      return originalPause.call(this);
    };

    try {
      class State {
        @tracked playing = false;
      }
      const state = new State();

      class Host extends Component {
        state = state;
        <template>
          <AudioPlayer
            @source={{NATIVE_AUDIO_SOURCE}}
            @playing={{this.state.playing}}
          />
        </template>
      }

      await render(<template><Host /></template>);
      await waitForReady();

      const callsBeforeToggle = playCalls;

      state.playing = true;
      await rerender();
      assert.strictEqual(
        playCalls,
        callsBeforeToggle + 1,
        'toggling @playing to true calls provider.play()',
      );

      state.playing = false;
      await rerender();
      assert.strictEqual(
        pauseCalls,
        1,
        'toggling @playing to false calls provider.pause()',
      );
    } finally {
      HTMLMediaElement.prototype.play = originalPlay;
      HTMLMediaElement.prototype.pause = originalPause;
    }
  });

  test('an unrelated rerender (e.g. toggling @playing) does not tear down and reload the same-source provider', async function (assert) {
    let readyCount = 0;
    const onReady = () => (readyCount += 1);

    class State {
      @tracked playing = false;
    }
    const state = new State();

    class Host extends Component {
      state = state;
      <template>
        <AudioPlayer
          @source={{NATIVE_AUDIO_SOURCE}}
          @playing={{this.state.playing}}
          @onReady={{onReady}}
        />
      </template>
    }

    await render(<template><Host /></template>);
    await waitForReady();
    assert.strictEqual(readyCount, 1);

    const audioElementBefore = find('.cds-aichat-audio-player__provider audio');

    state.playing = true;
    await rerender();
    state.playing = false;
    await rerender();

    assert.strictEqual(
      readyCount,
      1,
      'the provider was not torn down and reloaded, so @onReady never fires a second time',
    );
    assert.strictEqual(
      find('.cds-aichat-audio-player__provider audio'),
      audioElementBefore,
      'the same <audio> element instance is still in the DOM, not replaced',
    );
  });

  test('changing @source from native to SoundCloud tears down the old provider and swaps the rendered element', async function (assert) {
    stubSoundCloudSDK();

    class State {
      @tracked source = NATIVE_AUDIO_SOURCE;
    }
    const state = new State();

    class Host extends Component {
      state = state;
      <template><AudioPlayer @source={{this.state.source}} /></template>
    }

    await render(<template><Host /></template>);
    await waitForReady();
    assert.dom('.cds-aichat-audio-player__provider audio').exists();
    assert.dom('.cds-aichat-audio-player__provider iframe').doesNotExist();

    state.source = SOUNDCLOUD_SOURCE;
    await waitUntil(() => find('.cds-aichat-audio-player__provider iframe'));

    assert.dom('.cds-aichat-audio-player__provider audio').doesNotExist();
    assert
      .dom('.cds-aichat-audio-player__provider iframe')
      .hasAttribute(
        'src',
        `https://w.soundcloud.com/player/?url=${encodeURIComponent(SOUNDCLOUD_SOURCE)}`,
      );

    // `SoundCloudProvider.load()` awaits the iframe's real `load` event
    // before it considers the SDK widget ready - left alone, that's a real
    // network navigation to soundcloud.com, which is what actually made
    // this test flaky/slow under CI (not just a too-tight waitUntil
    // timeout). `stubSoundCloudSDK()` already fakes `window.SC`; dispatch
    // a synthetic `load` here the same way, so `waitForReady()` below
    // settles from the stub instead of racing a real network round trip.
    // Idempotent even if the real navigation's `load` also fires later.
    find('.cds-aichat-audio-player__provider iframe')?.dispatchEvent(
      new Event('load'),
    );
    await waitForReady();
  });

  test("the audio's label follows the app's language, without loading it again", async function (assert) {
    const language = tracked('en');
    const german: Record<string, string> = {
      'carbon.ai-chat.audio-player.aria-label': 'Wiedergabe',
      'carbon.ai-chat.audio-player.ready-label': 'Bereit',
    };

    this.owner.lookup('service:carbon.i18n').configure({
      translate: (id) => (language.value === 'de' ? german[id] : undefined),
    });

    await render(
      <template><AudioPlayer @source={{NATIVE_AUDIO_SOURCE}} /></template>,
    );
    await waitForReady();

    const media = find('audio');

    assert.dom(media).hasAttribute('aria-label', 'Audio player - Ready');

    language.value = 'de';
    await settled();
    assert.dom(media).hasAttribute('aria-label', 'Wiedergabe - Bereit');
    assert.strictEqual(find('audio'), media, 'the element stays');
  });

  test('@onError for an unsupported source can update tracked state that it reads', async function (assert) {
    class Host extends Component {
      @tracked failures: string[] = [];
      record = ({ message }: { message: string }) =>
        (this.failures = [...this.failures, message]);
      <template>
        <p data-test-log>{{this.failures.length}}</p>
        <AudioPlayer
          @source="https://example.com/not-audio"
          @onError={{this.record}}
        />
      </template>
    }

    await render(<template><Host /></template>);

    assert.dom('[data-test-log]').hasText('1');
  });

  for (const wanted of [true, false]) {
    test(`@playing changed to ${wanted} while the audio loads applies once it is ready`, async function (assert) {
      stubSoundCloudSDK();

      const calls: string[] = [];
      let ready: (() => void) | undefined;
      const widget = window.SC!.Widget(document.createElement('iframe'));

      widget.load = (_url, options) => (ready = options.callback);
      widget.play = () => calls.push('play');
      widget.pause = () => calls.push('pause');

      const playing = tracked(!wanted);

      await render(
        <template>
          <AudioPlayer
            @source={{SOUNDCLOUD_SOURCE}}
            @playing={{playing.value}}
          />
        </template>,
      );
      // The provider waits for its iframe, which would load soundcloud.com.
      await waitUntil(() => find('iframe'));
      find('iframe')?.dispatchEvent(new Event('load'));
      await waitUntil(() => ready);

      playing.value = wanted;
      await settled();
      ready!();
      await settled();

      assert.deepEqual(calls, [wanted ? 'play' : 'pause']);
    });
  }
});
