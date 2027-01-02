# Audio player/Transcript

A transcript for audio or video, such as an `AudioPlayer`'s, behind a toggle that shows and hides it. `@text` is markdown. Without `@onToggle` it toggles itself, and follows `@expanded` when that changes; with both, `@expanded` decides.

```js
import { Transcript } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@text` | `string` |  | The transcript, as markdown. |
| `@label` | `string` | `'Transcript'` | Names the transcript, on its toggle and its region. |
| `@language` | `string` |  | The transcript's language code, shown after the label. |
| `@showLabel` | `string` | `'Show'` | Starts the toggle's name while the transcript is hidden. |
| `@hideLabel` | `string` | `'Hide'` | Starts the toggle's name while the transcript shows. |
| `@expanded` | `boolean` | `false` | Whether the transcript shows. Without `@onToggle`, the toggle changes it too. |
| `@onToggle` | `(expanded: boolean) => void` |  | Called with the state a click on the toggle asks for. With it, a passed `@expanded` is the only source of truth, as upstream's always is. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Transcript } from 'carbon-components-ember/ai-chat';

const TEXT =
  'My text input is, you know, I am a teapot and then my image input is a picture of David Hasselhoff.';

<template>
  <Transcript @text={{TEXT}} @label="English Transcript" @language="en" />
</template>
```

### Long Transcript

```gts
import { Transcript } from 'carbon-components-ember/ai-chat';

const LONG_TEXT = `This is a much longer transcript that demonstrates how the component handles extensive content.

The transcript component is designed to be collapsible, allowing users to expand and view the full content when needed, while keeping the interface clean and uncluttered by default.

**Key Features:**
- Expandable/collapsible interface
- Markdown support for formatting
- Accessibility-focused design
- Clean visual presentation

This makes it ideal for providing detailed transcripts of audio content without overwhelming the user interface. Users can choose to read the transcript when they need it, making the content more accessible to those who prefer or require text-based alternatives to audio.`;

<template>
  <Transcript @text={{LONG_TEXT}} @label="Full Transcript" @language="en" />
</template>
```

### With Audio Player

```gts
import { AudioPlayer, Card, Transcript } from 'carbon-components-ember/ai-chat';

const TEXT =
  'My text input is, you know, I am a teapot and then my image input is a picture of David Hasselhoff.';

<template>
  <Card>
    <:media>
      <AudioPlayer
        data-rounded="top"
        @source="demo-support/sample-audio.mp3"
        @ariaLabel="Your own mp3 file with transcript"
      />
    </:media>
    <:body>
      <div class="ai-chat-transcript-story__padded">
        <h4 class="ai-chat-transcript-story__heading">Your own mp3 file with
          transcript</h4>
        <p class="ai-chat-transcript-story__text">
          This example includes a transcript for accessibility.
        </p>
        <Transcript @text={{TEXT}} @label="English Transcript" @language="en" />
      </div>
    </:body>
  </Card>
</template>
```

### Multiple Languages

```gts
import { Transcript } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-transcript-story__stack">
    <Transcript
      @text="This is an English transcript."
      @label="English Transcript"
      @language="en"
    />
    <Transcript
      @text="Esta es una transcripción en español."
      @label="Transcripción en español"
      @language="es"
    />
    <Transcript
      @text="これは日本語の文字起こしです。"
      @label="日本語の文字起こし"
      @language="ja"
    />
  </div>
</template>
```

### Controlled

With `@onToggle`, `@expanded` decides whether the transcript shows, as upstream's `expanded` always does. The story keeps it in a `trackedObject`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Transcript } from 'carbon-components-ember/ai-chat';

const TEXT =
  'My text input is, you know, I am a teapot and then my image input is a picture of David Hasselhoff.';

const args = {
  onToggle: (...values: unknown[]) => console.log('onToggle', ...values),
};

const state = trackedObject({ expanded: false });

const onToggle = (expanded: boolean) => {
  state.expanded = expanded;
  args.onToggle?.(expanded);
};

<template>
  <Transcript
    @text={{TEXT}}
    @label="English Transcript"
    @language="en"
    @expanded={{state.expanded}}
    @onToggle={{onToggle}}
  />
</template>
```
