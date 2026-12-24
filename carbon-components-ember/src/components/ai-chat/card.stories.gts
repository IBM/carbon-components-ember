import { fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Card from './card.gts';
import CardFooter from './card-footer.gts';
import ArrowRight from '../icons/arrow-right.ts';
import Launch from '../icons/launch.ts';

import style from 'ember-style-modifier';
import '#storybook/styles/ai-chat/card.css';

import type { CardSignature } from './card.gts';
import type { CardFooterAction, CardFooterSignature } from './card-footer.gts';

// Mirrors `@carbon/ai-chat-components`' `Components/Card` stories
// (card/__stories__/card.stories.js). `CardFooter` has its own page too, with
// every preset and the states upstream's story doesn't show.
//
// Parity gaps:
// - Upstream's media slot sets `data-rounded`; `Card` doesn't
//   implement externally-set rounding (see its class doc).
// - Upstream uses a bundled `placeholder.png`; an inline SVG data URI stands
//   in for it here.
// - `WithAudio` and `OnlyVideo` embed SoundCloud/YouTube iframes from the
//   network, so they're excluded from the test run (`!test` tag).

// Upstream's stories give every action the same payload.
const payload = { test: 'value' };

// upstream card/__stories__/story-data.js `cardFooterPresets`.
const CARD_FOOTER_PRESETS: Record<string, CardFooterAction[]> = {
  'primary danger buttons': [
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
    { id: 'danger', label: 'Danger', kind: 'danger', payload },
  ],
  'ghost button with icon': [
    {
      id: 'docs',
      label: 'View carbon docs',
      kind: 'ghost',
      icon: Launch,
      payload,
    },
  ],
  'secondary button': [
    {
      id: 'secondary',
      label: 'Secondary',
      kind: 'secondary',
      icon: Launch,
      payload,
    },
  ],
  '3 ghost buttons vertical': [
    {
      id: 'docs1',
      label: 'View Carbon Docs 1',
      kind: 'ghost',
      icon: Launch,
      payload,
    },
    {
      id: 'docs2',
      label: 'View Carbon Docs 2',
      kind: 'ghost',
      icon: Launch,
      payload,
    },
    {
      id: 'docs3',
      label: 'View Carbon Docs 3',
      kind: 'ghost',
      icon: Launch,
      payload,
    },
  ],
  'primary button': [
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
  ],
  'primary button with icon': [
    {
      id: 'primary-icon',
      label: 'Primary',
      kind: 'primary',
      icon: ArrowRight,
      payload,
    },
  ],
  'danger button': [{ id: 'danger', label: 'Danger', kind: 'danger', payload }],
  'ghost button': [{ id: 'ghost', label: 'Ghost', kind: 'ghost', payload }],
  'secondary primary buttons': [
    { id: 'secondary', label: 'Secondary', kind: 'secondary', payload },
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
  ],
};

// Stands in for upstream's bundled `placeholder.png`.
const PLACEHOLDER_IMAGE = `data:image/svg+xml,${encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 9"><rect width="16" height="9" fill="#8d8d8d"/></svg>',
)}`;

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

type StoryArgs = CardSignature['Args'] & {
  /** Story-only: max width of the story wrapper (not the card itself). */
  maxWidth?: keyof typeof MAX_WIDTHS;
  /** Story-only: preset actions shown in a `CardFooter`. */
  footerActions?: string;
  /** Story-only: the `CardFooter`'s size. */
  footerSize?: CardFooterSignature['Args']['size'];
  /** Story-only: called with the clicked footer action. */
  onAction?: (action: CardFooterAction) => void;
  /** Story-only: URL of the image in the media block. */
  image?: string;
  /** Story-only: URL of the audio iframe in the media block. */
  audio?: string;
  /** Story-only: URL of the video iframe in the media block. */
  video?: string;
};

const maxWidthStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const footerActionsFor = (preset: StoryArgs['footerActions']) =>
  preset ? CARD_FOOTER_PRESETS[preset] : undefined;

const CardContent = <template>
  <div class="ai-chat-card-story__padded">
    <h4 class="ai-chat-card-story__heading">AI Chat Card</h4>
    <p class="ai-chat-card-story__text">
      The Carbon Design System provides a comprehensive library of components,
      tokens, and guidelines. We need to implement the new AI Chat component
      following Carbon's design principles and accessibility standards.
    </p>
  </div>
</template>;

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Card',
  component: Card,
  subcomponents: { CardFooter },
  parameters: {
    docs: {
      description: {
        component: `\`Card\` is a card container for
[Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat),
typically rendered inside a message in \`ChatShell\`'s \`<:messages>\` block.
Content is supplied through \`<:header>\`, \`<:media>\`, \`<:body>\`, \`<:footer>\`
(commonly a \`CardFooter\`), and \`<:decorator>\` named blocks.`,
      },
    },
  },
  argTypes: {
    maxWidth: {
      control: 'radio',
      options: Object.keys(MAX_WIDTHS),
    },
    footerActions: {
      control: 'select',
      options: Object.keys(CARD_FOOTER_PRESETS),
    },
    footerSize: { control: 'radio', options: ['md', 'lg'] },
  },
  args: {
    isLayered: false,
    isFlush: true,
    maxWidth: 'sm',
    onAction: fn(),
  },
  render: (args) => <template>
    <div {{style (maxWidthStyle args.maxWidth)}}>
      <Card @isLayered={{args.isLayered}} @isFlush={{args.isFlush}}>
        <:body><CardContent /></:body>
      </Card>
    </div>
  </template>,
});

export const Default = meta.story();

export const WithActions = meta.story({
  args: {
    footerActions: 'primary danger buttons',
    footerSize: 'lg',
  },
  render: (args) => <template>
    <div {{style (maxWidthStyle args.maxWidth)}}>
      <Card @isLayered={{args.isLayered}} @isFlush={{args.isFlush}}>
        <:body><CardContent /></:body>
        <:footer>
          <CardFooter
            @size={{args.footerSize}}
            @actions={{footerActionsFor args.footerActions}}
            @onAction={{args.onAction}}
          />
        </:footer>
      </Card>
    </div>
  </template>,
});

export const WithImage = meta.story({
  args: {
    footerActions: 'primary danger buttons',
    footerSize: 'lg',
    image: PLACEHOLDER_IMAGE,
  },
  render: (args) => <template>
    <div {{style (maxWidthStyle args.maxWidth)}}>
      <Card @isLayered={{args.isLayered}} @isFlush={{args.isFlush}}>
        <:media>
          <div class="ai-chat-card-story__media">
            <img
              src={{args.image}}
              alt="Card"
              class="ai-chat-card-story__image"
            />
          </div>
        </:media>
        <:body><CardContent /></:body>
        <:footer>
          <CardFooter
            @size={{args.footerSize}}
            @actions={{footerActionsFor args.footerActions}}
            @onAction={{args.onAction}}
          />
        </:footer>
      </Card>
    </div>
  </template>,
});

export const OnlyImage = meta.story({
  args: {
    image: PLACEHOLDER_IMAGE,
  },
  render: (args) => <template>
    <div {{style (maxWidthStyle args.maxWidth)}}>
      <Card @isLayered={{args.isLayered}} @isFlush={{args.isFlush}}>
        <:media>
          <div class="ai-chat-card-story__media">
            <img
              src={{args.image}}
              alt="Card"
              class="ai-chat-card-story__image"
            />
          </div>
        </:media>
      </Card>
    </div>
  </template>,
});

export const WithAudio = meta.story({
  tags: ['!test'],
  args: {
    audio:
      'https://w.soundcloud.com/player/?url=https://soundcloud.com/kelab-gklm/baby-shark-do-do-do&visual=true&buying=false&liking=false&download=false&sharing=false&show_comments=false&show_playcount=false&callback=true',
  },
  render: (args) => <template>
    <div {{style (maxWidthStyle args.maxWidth)}}>
      <Card @isLayered={{args.isLayered}} @isFlush={{args.isFlush}}>
        <:media>
          <div class="ai-chat-card-story__media">
            <iframe
              title="audio example"
              allow="autoplay"
              src={{args.audio}}
              class="ai-chat-card-story__embed"
            ></iframe>
          </div>
        </:media>
        <:body>
          <div class="ai-chat-card-story__padded">
            <h4 class="ai-chat-card-story__heading-flush">An audio clip from
              SoundCloud</h4>
            <p class="ai-chat-card-story__text">
              This description and the title above are optional.
            </p>
          </div>
        </:body>
      </Card>
    </div>
  </template>,
});

export const OnlyVideo = meta.story({
  tags: ['!test'],
  args: {
    maxWidth: 'md',
    video: 'https://www.youtube.com/embed/QuW4_bRHbUk?si=oSsaxYKCvO_gEuzN',
  },
  render: (args) => <template>
    <div {{style (maxWidthStyle args.maxWidth)}}>
      <Card @isLayered={{args.isLayered}} @isFlush={{args.isFlush}}>
        <:media>
          <div class="ai-chat-card-story__media">
            <iframe
              src={{args.video}}
              title="YouTube video player"
              allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
              referrerpolicy="strict-origin-when-cross-origin"
              allowfullscreen
              class="ai-chat-card-story__embed"
            ></iframe>
          </div>
        </:media>
      </Card>
    </div>
  </template>,
});

// The export can't be `CardFooter`, the component's name; `name` keeps
// upstream's.
export const CardFooterStory = meta.story({
  name: 'Card Footer',
  parameters: {
    controls: { include: ['footerActions', 'footerSize', 'maxWidth'] },
    docs: {
      description: {
        story:
          '`CardFooter` on its own. Its own page has every preset and its other states.',
      },
    },
  },
  args: {
    footerActions: 'primary danger buttons',
    footerSize: 'lg',
  },
  render: (args) => <template>
    <div {{style (maxWidthStyle args.maxWidth)}}>
      <CardFooter
        @size={{args.footerSize}}
        @actions={{footerActionsFor args.footerActions}}
        @onAction={{args.onAction}}
      />
    </div>
  </template>,
});

export const Variants = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "The default card, a layered card (`@isLayered`, Carbon's layered-tile styling instead of the chat shell's default background) and a flush card (`@isFlush`, no default padding, useful when the body needs to reach the card's edges).",
      },
    },
  },
  render: () => <template>
    <div class="ai-chat-card-story__row">
      <Card class="ai-chat-card-story__card">
        <:header><h5>Default card</h5></:header>
        <:body>Card content goes here.</:body>
      </Card>
      <Card @isLayered={{true}} class="ai-chat-card-story__card">
        <:header><h5>Layered card</h5></:header>
        <:body>Uses Carbon's layered-tile styling instead of the chat shell's
          default background.</:body>
      </Card>
      <Card @isFlush={{true}} class="ai-chat-card-story__card">
        <:header><h5>Flush card</h5></:header>
        <:body>Removes the default padding, useful when the body needs to reach
          the card's edges.</:body>
      </Card>
    </div>
  </template>,
});
