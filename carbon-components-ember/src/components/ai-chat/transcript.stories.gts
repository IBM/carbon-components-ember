import { trackedObject } from '@ember/reactive/collections';
import { expect, fn, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import AudioPlayer from './audio-player.gts';
import Card from './card.gts';
import Transcript from './transcript.gts';

import '#storybook/styles/ai-chat/transcript.css';

import type { TranscriptSignature } from './transcript.gts';

// Mirrors `@carbon/ai-chat-components`' `Components/Audio player/Transcript`
// stories (audio-player/__stories__/transcript.stories.js). Upstream's are
// controlled, applying the state each toggle asks for; these toggle
// themselves, which looks the same. `Controlled` is Ember-only.
//
// `WithAudioPlayer` plays `demo-support/sample-audio.mp3` from
// `.storybook/public/`, as AudioPlayer's native-audio stories do, and skips
// screenshots for the same reason: the browser fills in the player's controls
// as the file loads.

const TEXT =
  'My text input is, you know, I am a teapot and then my image input is a picture of David Hasselhoff.';

const LONG_TEXT = `This is a much longer transcript that demonstrates how the component handles extensive content.

The transcript component is designed to be collapsible, allowing users to expand and view the full content when needed, while keeping the interface clean and uncluttered by default.

**Key Features:**
- Expandable/collapsible interface
- Markdown support for formatting
- Accessibility-focused design
- Clean visual presentation

This makes it ideal for providing detailed transcripts of audio content without overwhelming the user interface. Users can choose to read the transcript when they need it, making the content more accessible to those who prefer or require text-based alternatives to audio.`;

type StoryArgs = TranscriptSignature['Args'] & {
  /** Story-only: the audio file `WithAudioPlayer` plays. */
  audioSource?: string;
  /** Story-only: the audio's title. */
  audioTitle?: string;
  /** Story-only: the audio's description. */
  audioDescription?: string;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Audio player/Transcript',
  component: Transcript,
  parameters: {
    docs: {
      description: {
        component:
          "A transcript for audio or video, such as an `AudioPlayer`'s, behind a toggle that shows and hides it. `@text` is markdown. Without `@onToggle` it toggles itself, and follows `@expanded` when that changes; with both, `@expanded` decides.",
      },
    },
  },
  argTypes: {
    // Without `@onToggle`, the toggle changes it too.
    expanded: { control: false },
  },
  args: {
    text: TEXT,
    label: 'English Transcript',
    language: 'en',
  },
  render: (args: StoryArgs) => <template>
    <Transcript
      @text={{args.text}}
      @label={{args.label}}
      @language={{args.language}}
      @showLabel={{args.showLabel}}
      @hideLabel={{args.hideLabel}}
    />
  </template>,
});

export const Default = meta.story();

Default.test(
  'shows and hides the transcript',
  async ({ canvas, userEvent }) => {
    await userEvent.click(
      canvas.getByRole('button', { name: 'Show English Transcript' }),
    );

    const region = canvas.getByRole('region', { name: 'English Transcript' });

    await waitFor(() => expect(region).toHaveTextContent('I am a teapot'));

    await userEvent.click(
      canvas.getByRole('button', { name: 'Hide English Transcript' }),
    );
    await expect(canvas.queryByRole('region')).toBeNull();
  },
);

export const LongTranscript = meta.story({
  args: {
    text: LONG_TEXT,
    label: 'Full Transcript',
  },
});

export const WithAudioPlayer = meta.story({
  args: {
    audioSource: 'demo-support/sample-audio.mp3',
    audioTitle: 'Your own mp3 file with transcript',
    audioDescription: 'This example includes a transcript for accessibility.',
  },
  parameters: { screenshot: { disable: true } },
  render: (args: StoryArgs) => <template>
    <Card>
      <:media>
        {{#if args.audioSource}}
          <AudioPlayer
            data-rounded="top"
            @source={{args.audioSource}}
            @ariaLabel={{args.audioTitle}}
          />
        {{/if}}
      </:media>
      <:body>
        <div class="ai-chat-transcript-story__padded">
          <h4 class="ai-chat-transcript-story__heading">{{args.audioTitle}}</h4>
          <p class="ai-chat-transcript-story__text">
            {{args.audioDescription}}
          </p>
          <Transcript
            @text={{args.text}}
            @label={{args.label}}
            @language={{args.language}}
            @showLabel={{args.showLabel}}
            @hideLabel={{args.hideLabel}}
          />
        </div>
      </:body>
    </Card>
  </template>,
});

export const MultipleLanguages = meta.story({
  render: () => <template>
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
  </template>,
});

export const Controlled = meta.story({
  args: {
    onToggle: fn(),
  },
  parameters: {
    docs: {
      description: {
        story:
          "With `@onToggle`, `@expanded` decides whether the transcript shows, as upstream's `expanded` always does. The story keeps it in a `trackedObject`.",
      },
    },
  },
  render: (args: StoryArgs) => {
    const state = trackedObject({ expanded: false });

    const onToggle = (expanded: boolean) => {
      state.expanded = expanded;
      args.onToggle?.(expanded);
    };

    return <template>
      <Transcript
        @text={{args.text}}
        @label={{args.label}}
        @language={{args.language}}
        @showLabel={{args.showLabel}}
        @hideLabel={{args.hideLabel}}
        @expanded={{state.expanded}}
        @onToggle={{onToggle}}
      />
    </template>;
  },
});

Controlled.test(
  'reports the state a click asks for',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(
      canvas.getByRole('button', { name: 'Show English Transcript' }),
    );
    await expect(args.onToggle).toHaveBeenCalledWith(true);
    await expect(
      canvas.getByRole('button', { name: 'Hide English Transcript' }),
    ).toHaveAttribute('aria-expanded', 'true');
  },
);
