# Video player

`VideoPlayer` plays video for [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat). It supports native `<video>` files (mp4, webm, HLS, DASH, ...) plus YouTube, Vimeo, and Kaltura URLs, auto-detected from `@source`. A source it doesn't recognize surfaces `@errorMessage` through the error state and `@onError` rather than failing silently.

```js
import { VideoPlayer } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@source` (required) | `string` |  | Video source URL (required). |
| `@ariaLabel` | `string` | `'Video player'` | The accessible name of the player's region. The video inside it is named with `@loadingLabel`, `@readyLabel` or `@errorLabel` too, as in "Video player - Loading". |
| `@playing` | `boolean` | `false` | Whether the video should be playing. Only reacted to on later change - the initial value is applied via provider autoplay. |
| `@aspectRatioPercentage` | `number` | `56.25` | Aspect ratio as a padding-top percentage: `56.25` is 16:9. |
| `@subtitleTracks` | `SubtitleTrack[]` |  | WebVTT caption/subtitle tracks - only honored by the native `<video>` provider, ignored by embed providers (matches upstream). |
| `@errorMessage` | `string` | `'Failed to load video'` | Generic error message shown/reported regardless of the actual failure. |
| `@loadingStatusMessage` | `string` | `'Video player loading'` | What a screen reader hears while the video loads, unless it's ready at once. |
| `@readyStatusMessage` | `string` | `'Video player ready'` | What a screen reader hears once the video can play. |
| `@loadingLabel` | `string` | `'Loading'` | Follows `@ariaLabel` in the video's name while it loads. |
| `@readyLabel` | `string` | `'Ready'` | Follows `@ariaLabel` in the video's name once it can play. |
| `@errorLabel` | `string` | `'Error'` | Follows `@ariaLabel` in the video's name when it fails to load. |
| `@onReady` | `() => void` |  | Called when the video has loaded and can play. |
| `@onPlay` | `() => void` |  | Called when playback starts. |
| `@onPause` | `() => void` |  | Called when playback pauses. |
| `@onError` | `(detail: { message: string; }) => void` |  | Called with `{ message }`, the error message shown, when the video fails to load or play. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Card, VideoPlayer } from 'carbon-components-ember/ai-chat';

const youTubeSource = 'https://www.youtube.com/watch?v=eZ1NizUx9U4';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <Card @isFlush={{true}}>
    <:media>
      <VideoPlayer
        data-rounded="top"
        @source={{youTubeSource}}
        @playing={{false}}
        @aspectRatioPercentage={{56.25}}
        @ariaLabel="Video player"
        @onReady={{onReady}}
        @onPlay={{onPlay}}
        @onPause={{onPause}}
        @onError={{onError}}
      />
    </:media>
    <:body>
      <div class="ai-chat-video-player-story__padded">
        <h4 class="ai-chat-video-player-story__heading">Sample Video Title</h4>
        <p class="ai-chat-video-player-story__text">
          This is a sample video description that provides context about the
          video content.
        </p>
      </div>
    </:body>
  </Card>
</template>
```

### Standalone

```gts
import { VideoPlayer } from 'carbon-components-ember/ai-chat';

const youTubeSource = 'https://www.youtube.com/watch?v=eZ1NizUx9U4';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <VideoPlayer
    @source={{youTubeSource}}
    @playing={{false}}
    @aspectRatioPercentage={{56.25}}
    @ariaLabel="Video player"
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```

### With Metadata

```gts
import { Card, VideoPlayer } from 'carbon-components-ember/ai-chat';

const youTubeSource = 'https://www.youtube.com/watch?v=eZ1NizUx9U4';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <Card @isFlush={{true}}>
    <:media>
      <VideoPlayer
        data-rounded="top"
        @source={{youTubeSource}}
        @playing={{false}}
        @aspectRatioPercentage={{56.25}}
        @ariaLabel="Video player"
        @onReady={{onReady}}
        @onPlay={{onPlay}}
        @onPause={{onPause}}
        @onError={{onError}}
      />
    </:media>
    <:body>
      <div class="ai-chat-video-player-story__padded">
        <h4 class="ai-chat-video-player-story__heading">Understanding AI and
          Machine Learning</h4>
        <p class="ai-chat-video-player-story__text">
          An in-depth exploration of artificial intelligence and machine
          learning concepts, covering neural networks, deep learning, and
          practical applications in modern technology.
        </p>
      </div>
    </:body>
  </Card>
</template>
```

### Error State

A URL `VideoPlayer` can't classify surfaces `@errorMessage` instead of rendering nothing.

```gts
import { Card, VideoPlayer } from 'carbon-components-ember/ai-chat';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <Card @isFlush={{true}}>
    <:media>
      <VideoPlayer
        data-rounded="top"
        @source="https://example.com/not-actually-a-video"
        @playing={{false}}
        @aspectRatioPercentage={{56.25}}
        @ariaLabel="Video player"
        @errorMessage="This video source isn't supported."
        @onReady={{onReady}}
        @onPlay={{onPlay}}
        @onPause={{onPause}}
        @onError={{onError}}
      />
    </:media>
    <:body>
      <div class="ai-chat-video-player-story__padded">
        <h4 class="ai-chat-video-player-story__heading">Error State Example</h4>
        <p class="ai-chat-video-player-story__text">
          This demonstrates the error state when a video fails to load.
        </p>
      </div>
    </:body>
  </Card>
</template>
```

### Native

```gts
import { VideoPlayer } from 'carbon-components-ember/ai-chat';

const sampleVideoSource = 'demo-support/sample-video.mp4';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <VideoPlayer
    @source={{sampleVideoSource}}
    @playing={{false}}
    @aspectRatioPercentage={{56.25}}
    @ariaLabel="Sample video clip"
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```

### Aspect Ratio

`@aspectRatioPercentage` sizes the player's box before the video itself loads (defaults to `56.25`, 16:9) - upstream writes this through a CSP-safe constructable stylesheet; this port binds it directly into a `style` attribute instead, since Glimmer (unlike Lit) can bind a computed value straight into a template.

```gts
import { VideoPlayer } from 'carbon-components-ember/ai-chat';

const sampleVideoSource = 'demo-support/sample-video.mp4';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <VideoPlayer
    @source={{sampleVideoSource}}
    @playing={{false}}
    @aspectRatioPercentage={{100}}
    @ariaLabel="Video player"
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```

### Subtitle Tracks

`@subtitleTracks` adds WebVTT `<track>` elements to the native `<video>` provider - iframe-based embed providers (YouTube/Vimeo/Kaltura) ignore it, matching upstream.

```gts
import { VideoPlayer } from 'carbon-components-ember/ai-chat';

const sampleVideoSource = 'demo-support/sample-video.mp4';

const sampleCaptionsSource = 'demo-support/sample-captions.vtt';

const subtitleTracks = [
  {
    src: sampleCaptionsSource,
    language: 'en',
    label: 'English',
    default: true,
  },
];
const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <VideoPlayer
    @source={{sampleVideoSource}}
    @playing={{false}}
    @aspectRatioPercentage={{56.25}}
    @ariaLabel="Video player"
    @subtitleTracks={{subtitleTracks}}
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```

### You Tube

```gts
import { VideoPlayer } from 'carbon-components-ember/ai-chat';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <VideoPlayer
    @source="https://www.youtube.com/watch?v=dQw4w9WgXcQ"
    @playing={{false}}
    @aspectRatioPercentage={{56.25}}
    @ariaLabel="YouTube video"
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```

### Vimeo

```gts
import { VideoPlayer } from 'carbon-components-ember/ai-chat';

const vimeoSource = 'https://vimeo.com/22439234';

const onReady = (...values: unknown[]) => console.log('onReady', ...values);
const onPlay = (...values: unknown[]) => console.log('onPlay', ...values);
const onPause = (...values: unknown[]) => console.log('onPause', ...values);
const onError = (...values: unknown[]) => console.log('onError', ...values);

<template>
  <VideoPlayer
    @source={{vimeoSource}}
    @playing={{false}}
    @aspectRatioPercentage={{56.25}}
    @ariaLabel="Vimeo video"
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```

### Controlling Playback

`@playing` is only reacted to on a *change* after mount (the initial value is applied via the provider's own autoplay) - `@onPlay`/`@onPause` reflect the real native play/pause state, including user interaction with the player's own controls.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { VideoPlayer } from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';

const sampleVideoSource = 'demo-support/sample-video.mp4';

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
  <VideoPlayer
    @source={{sampleVideoSource}}
    @playing={{state.playing}}
    @ariaLabel="Video player"
    @onReady={{onReady}}
    @onPlay={{onPlay}}
    @onPause={{onPause}}
    @onError={{onError}}
  />
</template>
```
