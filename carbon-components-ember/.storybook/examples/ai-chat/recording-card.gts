import AudioPlayer from '../../../src/components/ai-chat/audio-player.gts';
import Card from '../../../src/components/ai-chat/card.gts';
import Transcript from '../../../src/components/ai-chat/transcript.gts';
import VideoPlayer from '../../../src/components/ai-chat/video-player.gts';

import type { TOC } from '@ember/component/template-only';
import type { Recording } from './backend.ts';

const captions = ({ captions: src }: Recording) =>
  src
    ? [
        {
          src,
          kind: 'captions' as const,
          language: 'en',
          label: 'English',
          default: true,
        },
      ]
    : [];

export interface RecordingCardSignature {
  Element: HTMLDivElement;
  Args: { recording: Recording };
}

/** A recording, with its player. */
const RecordingCard: TOC<RecordingCardSignature> = <template>
  <Card @isFlush={{true}} class="ai-chat-example__card" ...attributes>
    <:media>
      {{#if (eq @recording.type "video")}}
        <VideoPlayer
          @source={{@recording.source}}
          @ariaLabel={{@recording.title}}
          @subtitleTracks={{captions @recording}}
        />
      {{else}}
        <AudioPlayer
          @source={{@recording.source}}
          @ariaLabel={{@recording.title}}
        />
      {{/if}}
    </:media>
    <:body>
      <div class="ai-chat-example__card-body">
        <h3 class="ai-chat-example__card-title">{{@recording.title}}</h3>
      </div>
      {{#if @recording.transcript}}
        <Transcript @text={{@recording.transcript}} />
      {{/if}}
    </:body>
  </Card>
</template>;

export default RecordingCard;
