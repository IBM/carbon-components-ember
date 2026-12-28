/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { rawTimeout, task } from 'ember-concurrency';
import { registerDestructor } from '@ember/destroyable';
import { Announcer } from './-announcer.ts';
import {
  detectAudioSource,
  AudioSource,
} from './-audio-player/url-detector.ts';
import { NativeAudioProvider } from './-audio-player/native-audio-provider.ts';
import { SoundCloudProvider } from './-audio-player/soundcloud-provider.ts';
import { LOADING_TIMEOUT_MS } from './-media/loading-timeout.ts';
import { afterRender } from '../../utils/after-render.ts';
import { textDefaults } from '../../utils/translator.ts';
import './audio-player.scss';
import './rounded.scss';

import type Owner from '@ember/owner';
import type {
  BaseProvider,
  ProviderLabels,
} from './-audio-player/base-provider.ts';

export interface AudioPlayerSignature {
  Element: HTMLDivElement;
  Args: {
    /** Audio source URL (required). */
    source: string;
    /**
     * The accessible name of the player's region. The audio inside it is named
     * with `@loadingLabel`, `@readyLabel` or `@errorLabel` too, as in
     * "Audio player - Loading".
     * @default 'Audio player'
     */
    ariaLabel?: string;
    /**
     * Whether the audio should be playing. Only reacted to on later change - the initial value is applied via provider autoplay.
     * @default false
     */
    playing?: boolean;
    /**
     * Generic error message shown/reported regardless of the actual failure.
     * @default 'Failed to load audio'
     */
    errorMessage?: string;
    /**
     * What a screen reader hears while the audio loads, unless it's ready at once.
     * @default 'Audio player loading'
     */
    loadingStatusMessage?: string;
    /**
     * What a screen reader hears once the audio can play.
     * @default 'Audio player ready'
     */
    readyStatusMessage?: string;
    /**
     * Follows `@ariaLabel` in the audio's name while it loads.
     * @default 'Loading'
     */
    loadingLabel?: string;
    /**
     * Follows `@ariaLabel` in the audio's name once it can play.
     * @default 'Ready'
     */
    readyLabel?: string;
    /**
     * Follows `@ariaLabel` in the audio's name when it fails to load.
     * @default 'Error'
     */
    errorLabel?: string;
    /** Called when the audio has loaded and can play. */
    onReady?: () => void;
    /** Called when playback starts. */
    onPlay?: () => void;
    /** Called when playback pauses. */
    onPause?: () => void;
    /** Called with `{ message }`, the error message shown, when the audio fails to load or play. */
    onError?: (detail: { message: string }) => void;
  };
}

/**
 * Audio player supporting native `<audio>` files and SoundCloud URLs.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-audio-player`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/audio-player).
 *
 * `@source` drives a real provider abstraction (`BaseProvider` and its
 * `NativeAudioProvider`/`SoundCloudProvider` subclasses, both ported
 * verbatim from upstream) exactly like upstream: a `<div>` provider
 * container is handed to whichever provider `detectAudioSource` selects,
 * and that provider owns everything appended inside it imperatively -
 * mirroring the same "hand a runtime library an empty container it alone
 * reparents/manages" pattern already established by `Carousel`'s
 * `attachCarousel` modifier. An unrecognized URL (`AudioSource.UNKNOWN`)
 * still surfaces through `@errorMessage`/`@onError`, matching upstream -
 * it is never silently ignored.
 *
 * Upstream's shared `shared/media-utils/script-loader.ts` (`ScriptLoader`,
 * `-media/script-loader.ts` here) is ported verbatim and reused by
 * `VideoPlayer`'s SDK-backed providers too - the reason these two
 * components were ported together rather than separately.
 *
 * Upstream's `shared/dynamic-css-var-sheet.ts` is deliberately NOT used
 * here (`AudioPlayer` has no dynamic CSS custom property to write) - see
 * `VideoPlayer`'s class doc for why it's skipped there too.
 *
 * Upstream's sibling `cds-aichat-transcript` element is the separate
 * `Transcript` component here.
 *
 * At the edge of a `Card`, `data-rounded="top"` gives it the card's corners.
 */
export default class AudioPlayer extends Component<AudioPlayerSignature> {
  defaultText = textDefaults(this, 'ai-chat.audio-player', {
    'aria-label': 'Audio player',
    'error-label': 'Error',
    'error-message': 'Failed to load audio',
    'loading-label': 'Loading',
    'loading-status-message': 'Audio player loading',
    'ready-label': 'Ready',
    'ready-status-message': 'Audio player ready',
  });

  announcer = new Announcer(this, 1);

  @tracked isLoading = true;
  @tracked hasError = false;
  @tracked isReady = false;
  @tracked audioSourceType: AudioSource | null = null;

  private provider: BaseProvider | null = null;
  private loadGeneration = 0;
  // The `@source` last (re)loaded - see `attachProvider` below for why this
  // explicit diff is required rather than trusting the modifier's own
  // re-invocation to mean `@source` itself changed.
  private lastLoadedSource: string | undefined;
  // Plain (non-tracked) shadow of `isReady`, read by `syncPlaying` below.
  // Reading the real `@tracked isReady` from inside that modifier would
  // auto-entangle it as a dependency, rerunning the modifier (and calling
  // `provider.play()`/`pause()`) the instant the provider becomes ready -
  // not just when `@playing` itself changes, which is the only thing that
  // modifier's positional arg is meant to react to.
  private providerReady = false;
  // The `@playing` value last acted on, seeded once the provider becomes
  // ready (see `handleReady`). `syncPlaying` diffs the incoming value
  // against this rather than trusting that every modifier re-invocation
  // means `@playing` itself changed - empirically, a render triggered by
  // unrelated tracked state (e.g. `isReady` flipping) can
  // still re-run this modifier with the same `@playing` value, and upstream's
  // own `changedProperties.has('playing')` check (Lit's dirty-checking) is
  // exactly this kind of explicit before/after diff, not "was this render
  // caused by a playing-arg change."
  private lastSyncedPlaying = false;

  constructor(owner: Owner, args: AudioPlayerSignature['Args']) {
    super(owner, args);
    registerDestructor(this, () => this.teardownProvider());
  }

  get ariaLabel(): string {
    return this.args.ariaLabel ?? this.defaultText('aria-label');
  }

  get errorMessage(): string {
    return this.args.errorMessage ?? this.defaultText('error-message');
  }

  @cached
  get labels(): ProviderLabels {
    return {
      ariaLabel: this.ariaLabel,
      errorMessage: this.errorMessage,
      loadingLabel: this.args.loadingLabel ?? this.defaultText('loading-label'),
      readyLabel: this.args.readyLabel ?? this.defaultText('ready-label'),
      errorLabel: this.args.errorLabel ?? this.defaultText('error-label'),
    };
  }

  get containerClasses(): string {
    const classes = ['cds-aichat-audio-player__container'];

    if (this.audioSourceType === AudioSource.SOUNDCLOUD) {
      classes.push('cds-aichat-audio-player__container--soundcloud');
    }

    return classes.join(' ');
  }

  get providerClasses(): string {
    const classes = ['cds-aichat-audio-player__provider'];

    if (this.hasError) {
      classes.push('cds-aichat-audio-player__provider--hidden');
    }

    if (this.isReady) {
      classes.push('cds-aichat-audio-player__provider--ready');
    }

    return classes.join(' ');
  }

  private createProvider(audioSourceType: AudioSource): BaseProvider | null {
    switch (audioSourceType) {
      case AudioSource.SOUNDCLOUD:
        return new SoundCloudProvider();
      case AudioSource.NATIVE:
        return new NativeAudioProvider();
      default:
        return null;
    }
  }

  private teardownProvider(): void {
    this.providerReady = false;
    this.loadGeneration++;
    void this.failIfStillLoading.cancelAll();

    if (this.provider) {
      this.provider.teardown();
      this.provider = null;
    }
  }

  private handleReady(): void {
    this.isLoading = false;
    this.isReady = true;
    this.providerReady = true;
    // `@playing` may have changed while loading.
    this.applyPlaying(this.args.playing ?? false);
    this.announce(
      this.args.readyStatusMessage ?? this.defaultText('ready-status-message'),
    );
    this.args.onReady?.();
  }

  private applyPlaying(playing: boolean): void {
    if (playing === this.lastSyncedPlaying) {
      return;
    }

    this.lastSyncedPlaying = playing;

    if (playing) {
      this.provider?.play();
    } else {
      this.provider?.pause();
    }
  }

  // Only the latest: audio that's soon ready needn't be heard loading.
  private announce(message: string): void {
    this.announcer.clear();
    this.announcer.announce(message);
  }

  private handlePlay(): void {
    this.args.onPlay?.();
  }

  private handlePause(): void {
    this.args.onPause?.();
  }

  private handleError(): void {
    this.isLoading = false;
    this.hasError = true;
    this.announcer.clear();
    this.args.onError?.({ message: this.errorMessage });
  }

  // rawTimeout, not timeout: settled() mustn't wait out a load that never
  // finishes.
  private failIfStillLoading = task({ restartable: true }, async () => {
    await rawTimeout(LOADING_TIMEOUT_MS);

    if (this.isLoading) {
      this.handleError();
    }
  });

  private async loadAudio(
    container: HTMLDivElement,
    source: string,
  ): Promise<void> {
    const generation = ++this.loadGeneration;

    const audioSourceType = detectAudioSource(source);

    this.audioSourceType = audioSourceType;
    this.isLoading = true;
    this.hasError = false;
    this.isReady = false;
    this.announce(
      this.args.loadingStatusMessage ??
        this.defaultText('loading-status-message'),
    );

    void this.failIfStillLoading.perform();

    const provider = this.createProvider(audioSourceType);

    if (!provider) {
      // Outside the modifier, so `@onError` can update state that it reads.
      afterRender(this, () => {
        if (generation === this.loadGeneration) {
          this.handleError();
        }
      });

      return;
    }

    this.provider = provider;

    provider.onReady(() => {
      if (generation === this.loadGeneration) {
        this.handleReady();
      }
    });
    provider.onPlay(() => {
      if (generation === this.loadGeneration) {
        this.handlePlay();
      }
    });
    provider.onPause(() => {
      if (generation === this.loadGeneration) {
        this.handlePause();
      }
    });
    provider.onError(() => {
      if (generation === this.loadGeneration) {
        this.handleError();
      }
    });

    this.lastSyncedPlaying = this.args.playing ?? false;

    try {
      await provider.initialize(container, {
        ...this.labels,
        playing: this.lastSyncedPlaying,
      });

      // Teardown may have destroyed this same provider instance while the
      // await above was pending (a fast `@source` change, or unmount) -
      // bail without touching it further, matching the destroy-while-
      // awaiting guard already established for PromptLine's rich-editor
      // upgrade.
      if (generation !== this.loadGeneration) {
        return;
      }

      await provider.load(source);
    } catch {
      if (generation === this.loadGeneration) {
        this.handleError();
      }
    }
  }

  // Loads (tearing down any previous provider first) only when `@source`
  // itself actually changed, mirroring upstream's `updated()` reload-on-
  // source-change check plus its `firstUpdated()` initial load in one path.
  //
  // This modifier's own re-invocation is NOT a reliable "source changed"
  // signal: `ember-modifier` reruns a functional modifier's install/cleanup
  // pair on any render that touches this element's render node - which
  // includes renders caused by this very component's OWN tracked writes
  // inside `loadAudio` (`isLoading`/`isReady`, both read by
  // the template) - not only when `[source]` differs. Relying on
  // reinvocation alone would tear down and reload the whole provider on
  // every such unrelated render, discarding playback position and
  // re-fetching the source. `lastLoadedSource` makes the actual reload
  // decision explicit, the same fix already needed for `syncPlaying` below.
  attachProvider = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [string] };
  }>((element, [source]) => {
    if (source === this.lastLoadedSource) {
      return;
    }

    this.lastLoadedSource = source;
    this.teardownProvider();
    void this.loadAudio(element, source);
  });

  // Only reacts to a *change* in `@playing` after mount - the initial
  // value is threaded through `provider.initialize()`'s `playing` config instead
  // (matches upstream's own `changedProperties.has('playing')` gate, which
  // likewise never fires on first render).
  syncPlaying = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [boolean | undefined] };
  }>((_element, [playing]) => {
    if (!this.provider || !this.providerReady) {
      return;
    }

    this.applyPlaying(playing ?? false);
  });

  // Labels the media element again when its text changes, as with the app's
  // language, which mustn't load it again.
  syncLabels = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [ProviderLabels] };
  }>((_element, [labels]) => {
    this.provider?.updateLabels(labels);
  });

  <template>
    <div
      class="cds-aichat-audio-player"
      role="region"
      aria-label={{this.ariaLabel}}
      ...attributes
    >
      {{#each this.announcer.regions key="@index" as |announcement|}}
        <div
          class="cds-aichat-audio-player__status"
          role="status"
          aria-live="polite"
          aria-atomic="true"
        >{{announcement}}</div>
      {{/each}}
      <div class={{this.containerClasses}}>
        {{#if this.hasError}}
          <div
            class="cds-aichat-audio-player__error"
            role="alert"
            aria-live="assertive"
          >
            <p
              class="cds-aichat-audio-player__error-message"
            >{{this.errorMessage}}</p>
          </div>
        {{/if}}
        <div
          class={{this.providerClasses}}
          {{this.attachProvider @source}}
          {{this.syncLabels this.labels}}
          {{this.syncPlaying @playing}}
        ></div>
      </div>
    </div>
  </template>
}
