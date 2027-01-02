# Audio player

`AudioPlayer` plays audio for
[Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat).
It supports native `<audio>` files (mp3, wav, m4a, aac, ...) and SoundCloud
track URLs, auto-detected from `@source`. A source it doesn't recognize
surfaces `@errorMessage` through the error state and `@onError` rather than
failing silently.

```js
import { AudioPlayer } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@source` (required) | `string` |  | Audio source URL (required). |
| `@ariaLabel` | `string` | `'Audio player'` | The accessible name of the player's region. The audio inside it is named with `@loadingLabel`, `@readyLabel` or `@errorLabel` too, as in "Audio player - Loading". |
| `@playing` | `boolean` | `false` | Whether the audio should be playing. Only reacted to on later change - the initial value is applied via provider autoplay. |
| `@errorMessage` | `string` | `'Failed to load audio'` | Generic error message shown/reported regardless of the actual failure. |
| `@loadingStatusMessage` | `string` | `'Audio player loading'` | What a screen reader hears while the audio loads, unless it's ready at once. |
| `@readyStatusMessage` | `string` | `'Audio player ready'` | What a screen reader hears once the audio can play. |
| `@loadingLabel` | `string` | `'Loading'` | Follows `@ariaLabel` in the audio's name while it loads. |
| `@readyLabel` | `string` | `'Ready'` | Follows `@ariaLabel` in the audio's name once it can play. |
| `@errorLabel` | `string` | `'Error'` | Follows `@ariaLabel` in the audio's name when it fails to load. |
| `@onReady` | `() => void` |  | Called when the audio has loaded and can play. |
| `@onPlay` | `() => void` |  | Called when playback starts. |
| `@onPause` | `() => void` |  | Called when playback pauses. |
| `@onError` | `(detail: { message: string; }) => void` |  | Called with `{ message }`, the error message shown, when the audio fails to load or play. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { AudioPlayer, Card } from 'carbon-components-ember/ai-chat';

const SOUNDCLOUD_SOURCE =
  'https://soundcloud.com/ibmthinkleaders/leveraging-ai-to-tackle-large-problems-being-an-optimistic-futurist-feat-kate-oneill';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <Card @isFlush={{true}}>
    <:media>
      <AudioPlayer
        data-rounded="top"
        @source={{SOUNDCLOUD_SOURCE}}
        @playing={{false}}
        @ariaLabel="Audio player"
        @onReady={{onReady}}
        @onPlay={{onPlay}}
        @onPause={{onPause}}
        @onError={{onError}}
      />
    </:media>
    <:body>
      <div class="ai-chat-audio-player-story__padded">
        <h4 class="ai-chat-audio-player-story__heading">Leveraging AI to Tackle
          Large Problems</h4>
        <p class="ai-chat-audio-player-story__text">
          A conversation about being an optimistic futurist featuring Kate
          O'Neill from IBM Think Leaders.
        </p>
      </div>
    </:body>
  </Card>
</template>
```

### Standalone

```gts
import { AudioPlayer } from 'carbon-components-ember/ai-chat';

const SOUNDCLOUD_SOURCE =
  'https://soundcloud.com/ibmthinkleaders/leveraging-ai-to-tackle-large-problems-being-an-optimistic-futurist-feat-kate-oneill';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <AudioPlayer
    @source={{SOUNDCLOUD_SOURCE}}
    @playing={{false}}
    @ariaLabel="Audio player"
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```

### With Metadata

```gts
import { AudioPlayer, Card } from 'carbon-components-ember/ai-chat';

const SOUNDCLOUD_SOURCE =
  'https://soundcloud.com/ibmthinkleaders/leveraging-ai-to-tackle-large-problems-being-an-optimistic-futurist-feat-kate-oneill';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <Card @isFlush={{true}}>
    <:media>
      <AudioPlayer
        data-rounded="top"
        @source={{SOUNDCLOUD_SOURCE}}
        @playing={{false}}
        @ariaLabel="Audio player"
        @onReady={{onReady}}
        @onPlay={{onPlay}}
        @onPause={{onPause}}
        @onError={{onError}}
      />
    </:media>
    <:body>
      <div class="ai-chat-audio-player-story__padded">
        <h4 class="ai-chat-audio-player-story__heading">Leveraging AI to Tackle
          Large Problems</h4>
        <p class="ai-chat-audio-player-story__text">
          Join us for an insightful conversation about being an optimistic
          futurist featuring Kate O'Neill from IBM Think Leaders. Explore how AI
          can be leveraged to solve complex challenges facing our world today.
        </p>
      </div>
    </:body>
  </Card>
</template>
```

### With Transcript

```gts
import { AudioPlayer, Card, Transcript } from 'carbon-components-ember/ai-chat';

// Mirrors `@carbon/ai-chat-components`' `Components/Audio player` stories
// (audio-player/__stories__/audio-player.stories.js).
//
// The native-audio stories play a real sample, `demo-support/sample-audio.mp3`,
// served from `.storybook/public/` (relative to the preview, so it works under
// any deploy path, and keeps the tests offline). Screenshots skip them: the
// browser draws the player's controls, which fill in the duration and the
// loaded range as the file loads.
//
// SoundCloud stories load the SoundCloud Widget API from the network, so
// they are excluded from the test run (`!test` tag) to keep it deterministic.
const NATIVE_AUDIO_SOURCE = 'demo-support/sample-audio.mp3';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <Card @isFlush={{true}}>
    <:media>
      <AudioPlayer
        data-rounded="top"
        @source={{NATIVE_AUDIO_SOURCE}}
        @playing={{false}}
        @ariaLabel="Audio player"
        @onReady={{onReady}}
        @onPlay={{onPlay}}
        @onPause={{onPause}}
        @onError={{onError}}
      />
    </:media>
    <:body>
      <div class="ai-chat-audio-player-story__padded">
        <h4 class="ai-chat-audio-player-story__heading">Your own mp3 file with
          transcript</h4>
        <p class="ai-chat-audio-player-story__text">
          This example includes a transcript for accessibility.
        </p>
        <Transcript
          class="ai-chat-audio-player-story__transcript"
          @text="My text input is, you know, I am a teapot and then my image input is a picture of David Hasselhoff."
          @label="English Transcript"
          @language="en"
        />
      </div>
    </:body>
  </Card>
</template>
```

### Error State

```gts
import { AudioPlayer, Card } from 'carbon-components-ember/ai-chat';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <Card @isFlush={{true}}>
    <:media>
      <AudioPlayer
        data-rounded="top"
        @source="https://invalid-url-that-will-cause-error.com/audio.mp3"
        @playing={{false}}
        @ariaLabel="Audio player"
        @onReady={{onReady}}
        @onPlay={{onPlay}}
        @onPause={{onPause}}
        @onError={{onError}}
      />
    </:media>
    <:body>
      <div class="ai-chat-audio-player-story__padded">
        <h4 class="ai-chat-audio-player-story__heading">Error State Example</h4>
        <p class="ai-chat-audio-player-story__text">
          This demonstrates the error state when an audio file fails to load.
        </p>
      </div>
    </:body>
  </Card>
</template>
```

### Native Audio

A native audio file (here a tiny WAV data URI) renders a native `<audio>` element.

```gts
import { AudioPlayer } from 'carbon-components-ember/ai-chat';

// Mirrors `@carbon/ai-chat-components`' `Components/Audio player` stories
// (audio-player/__stories__/audio-player.stories.js).
//
// The native-audio stories play a real sample, `demo-support/sample-audio.mp3`,
// served from `.storybook/public/` (relative to the preview, so it works under
// any deploy path, and keeps the tests offline). Screenshots skip them: the
// browser draws the player's controls, which fill in the duration and the
// loaded range as the file loads.
//
// SoundCloud stories load the SoundCloud Widget API from the network, so
// they are excluded from the test run (`!test` tag) to keep it deterministic.
const NATIVE_AUDIO_SOURCE = 'demo-support/sample-audio.mp3';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <AudioPlayer
    @source={{NATIVE_AUDIO_SOURCE}}
    @playing={{false}}
    @ariaLabel="Sample audio clip"
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```

### Sound Cloud

Passing a SoundCloud track URL loads the SoundCloud Widget API and renders it in an iframe instead.

```gts
import { AudioPlayer } from 'carbon-components-ember/ai-chat';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <AudioPlayer
    @source="https://soundcloud.com/forss/flickermood"
    @playing={{false}}
    @ariaLabel="SoundCloud track"
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```

### Controlling Playback

`@playing` is only reacted to on a *change* after mount (the initial value is
applied via the provider's own autoplay) - `@onPlay`/`@onPause` reflect the
real native play/pause state, including user interaction with the player's
own controls.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { AudioPlayer } from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';

// Mirrors `@carbon/ai-chat-components`' `Components/Audio player` stories
// (audio-player/__stories__/audio-player.stories.js).
//
// The native-audio stories play a real sample, `demo-support/sample-audio.mp3`,
// served from `.storybook/public/` (relative to the preview, so it works under
// any deploy path, and keeps the tests offline). Screenshots skip them: the
// browser draws the player's controls, which fill in the duration and the
// loaded range as the file loads.
//
// SoundCloud stories load the SoundCloud Widget API from the network, so
// they are excluded from the test run (`!test` tag) to keep it deterministic.
const NATIVE_AUDIO_SOURCE = 'demo-support/sample-audio.mp3';

const args = {
  onPlay: (...values: unknown[]) => console.log('onPlay', ...values),
  onPause: (...values: unknown[]) => console.log('onPause', ...values),
};
const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

const state = trackedObject({ playing: false, status: 'paused' });

const toggle = () => {
  state.playing = !state.playing;
};

const onPlay = () => {
  state.status = 'playing';
  args.onPlay?.();
};

const onPause = () => {
  state.status = 'paused';
  args.onPause?.();
};

<template>
  <p>Status: {{state.status}}</p>
  <Button {{on "click" toggle}}>{{if state.playing "Pause" "Play"}}</Button>
  <AudioPlayer
    @source={{NATIVE_AUDIO_SOURCE}}
    @playing={{state.playing}}
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```

### Unsupported Source

A URL `AudioPlayer` can't classify (SoundCloud or a native audio file) surfaces `@errorMessage` instead of rendering nothing.

```gts
import { AudioPlayer } from 'carbon-components-ember/ai-chat';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <AudioPlayer
    @source="https://example.com/not-actually-audio"
    @playing={{false}}
    @ariaLabel="Audio player"
    @errorMessage="This audio source isn't supported."
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```
