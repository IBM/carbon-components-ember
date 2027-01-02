# Card

`Card` is a card container for
[Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat),
typically rendered inside a message in `ChatShell`'s `<:messages>` block.
Content is supplied through `<:header>`, `<:media>`, `<:body>`, `<:footer>`
(commonly a `CardFooter`), and `<:decorator>` named blocks.

```js
import { Card } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@isLayered` | `boolean` | `false` | When `true`, follows Carbon's layered-tile styling instead of the chat shell's default background. |
| `@isFlush` | `boolean` | `false` | When `true`, removes the default padding, useful when the card is used as a container for content that needs to be flush against its edges. |

## Blocks

- `<:header>`: Upstream `header` slot.
- `<:media>`: Upstream `media` slot.
- `<:body>`: Upstream `body` slot.
- `<:footer>`: Upstream `footer` slot — typically a `<CardFooter>`.
- `<:decorator>`: Upstream `decorator` slot.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import style from 'ember-style-modifier';
import { Card } from 'carbon-components-ember/ai-chat';

import type { CardSignature } from 'carbon-components-ember/components/ai-chat/card';
import type {
  CardFooterAction,
  CardFooterSignature,
} from 'carbon-components-ember/components/ai-chat/card-footer';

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

<template>
  <div {{style (maxWidthStyle "sm")}}>
    <Card @isLayered={{false}} @isFlush={{true}}>
      <:body><CardContent /></:body>
    </Card>
  </div>
</template>
```

### With Actions

```gts
// As in an example above: StoryArgs, CardContent.

import style from 'ember-style-modifier';
import { Card, CardFooter } from 'carbon-components-ember/ai-chat';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';
import Launch from 'carbon-components-ember/components/icons/launch';

import type { CardSignature } from 'carbon-components-ember/components/ai-chat/card';
import type {
  CardFooterAction,
  CardFooterSignature,
} from 'carbon-components-ember/components/ai-chat/card-footer';

const payload = { test: 'value' };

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

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

const maxWidthStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const footerActionsFor = (preset: StoryArgs['footerActions']) =>
  preset ? CARD_FOOTER_PRESETS[preset] : undefined;

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div {{style (maxWidthStyle "sm")}}>
    <Card @isLayered={{false}} @isFlush={{true}}>
      <:body><CardContent /></:body>
      <:footer>
        <CardFooter
          @size="lg"
          @actions={{footerActionsFor "primary danger buttons"}}
          @onAction={{onAction}}
        />
      </:footer>
    </Card>
  </div>
</template>
```

### With Image

```gts
// As in an example above: CARD_FOOTER_PRESETS, StoryArgs, CardContent.

import style from 'ember-style-modifier';
import { Card, CardFooter } from 'carbon-components-ember/ai-chat';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';
import Launch from 'carbon-components-ember/components/icons/launch';

import type { CardSignature } from 'carbon-components-ember/components/ai-chat/card';
import type {
  CardFooterAction,
  CardFooterSignature,
} from 'carbon-components-ember/components/ai-chat/card-footer';

const payload = { test: 'value' };

const PLACEHOLDER_IMAGE = `data:image/svg+xml,${encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 9"><rect width="16" height="9" fill="#8d8d8d"/></svg>',
)}`;

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

const maxWidthStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const footerActionsFor = (preset: StoryArgs['footerActions']) =>
  preset ? CARD_FOOTER_PRESETS[preset] : undefined;

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div {{style (maxWidthStyle "sm")}}>
    <Card @isLayered={{false}} @isFlush={{true}}>
      <:media>
        <div class="ai-chat-card-story__media" data-rounded="top">
          <img
            src={{PLACEHOLDER_IMAGE}}
            alt="Card"
            class="ai-chat-card-story__image"
          />
        </div>
      </:media>
      <:body><CardContent /></:body>
      <:footer>
        <CardFooter
          @size="lg"
          @actions={{footerActionsFor "primary danger buttons"}}
          @onAction={{onAction}}
        />
      </:footer>
    </Card>
  </div>
</template>
```

### Only Image

```gts
// As in an example above: StoryArgs.

import style from 'ember-style-modifier';
import { Card } from 'carbon-components-ember/ai-chat';

import type { CardSignature } from 'carbon-components-ember/components/ai-chat/card';
import type {
  CardFooterAction,
  CardFooterSignature,
} from 'carbon-components-ember/components/ai-chat/card-footer';

const PLACEHOLDER_IMAGE = `data:image/svg+xml,${encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 9"><rect width="16" height="9" fill="#8d8d8d"/></svg>',
)}`;

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

const maxWidthStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

<template>
  <div {{style (maxWidthStyle "sm")}}>
    <Card @isLayered={{false}} @isFlush={{true}}>
      <:media>
        <div class="ai-chat-card-story__media" data-rounded>
          <img
            src={{PLACEHOLDER_IMAGE}}
            alt="Card"
            class="ai-chat-card-story__image"
          />
        </div>
      </:media>
    </Card>
  </div>
</template>
```

### With Audio

```gts
// As in an example above: StoryArgs.

import style from 'ember-style-modifier';
import { Card } from 'carbon-components-ember/ai-chat';

import type { CardSignature } from 'carbon-components-ember/components/ai-chat/card';
import type {
  CardFooterAction,
  CardFooterSignature,
} from 'carbon-components-ember/components/ai-chat/card-footer';

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

const maxWidthStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

<template>
  <div {{style (maxWidthStyle "sm")}}>
    <Card @isLayered={{false}} @isFlush={{true}}>
      <:media>
        <div class="ai-chat-card-story__media" data-rounded="top">
          <iframe
            title="audio example"
            allow="autoplay"
            src={{"https://w.soundcloud.com/player/?url=https://soundcloud.com/kelab-gklm/baby-shark-do-do-do&visual=true&buying=false&liking=false&download=false&sharing=false&show_comments=false&show_playcount=false&callback=true"}}
            class="ai-chat-card-story__embed"
          ></iframe>
        </div>
      </:media>
      <:body>
        <div class="ai-chat-card-story__padded">
          <h4 class="ai-chat-card-story__media-heading">An audio clip from
            SoundCloud</h4>
          <p class="ai-chat-card-story__media-text">
            This description and the title above are optional.
          </p>
        </div>
      </:body>
    </Card>
  </div>
</template>
```

### Only Video

```gts
// As in an example above: StoryArgs.

import style from 'ember-style-modifier';
import { Card } from 'carbon-components-ember/ai-chat';

import type { CardSignature } from 'carbon-components-ember/components/ai-chat/card';
import type {
  CardFooterAction,
  CardFooterSignature,
} from 'carbon-components-ember/components/ai-chat/card-footer';

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

const maxWidthStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

<template>
  <div {{style (maxWidthStyle "md")}}>
    <Card @isLayered={{false}} @isFlush={{true}}>
      <:media>
        <div class="ai-chat-card-story__media" data-rounded>
          <iframe
            src="https://www.youtube.com/embed/QuW4_bRHbUk?si=oSsaxYKCvO_gEuzN"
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
</template>
```

### Card Footer

`CardFooter` on its own. Its own page has every preset and its other states.

```gts
// As in an example above: CARD_FOOTER_PRESETS, StoryArgs.

import style from 'ember-style-modifier';
import { CardFooter } from 'carbon-components-ember/ai-chat';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';
import Launch from 'carbon-components-ember/components/icons/launch';

import type { CardSignature } from 'carbon-components-ember/components/ai-chat/card';
import type {
  CardFooterAction,
  CardFooterSignature,
} from 'carbon-components-ember/components/ai-chat/card-footer';

const payload = { test: 'value' };

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

const maxWidthStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const footerActionsFor = (preset: StoryArgs['footerActions']) =>
  preset ? CARD_FOOTER_PRESETS[preset] : undefined;

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div {{style (maxWidthStyle "sm")}}>
    <CardFooter
      @size="lg"
      @actions={{footerActionsFor "primary danger buttons"}}
      @onAction={{onAction}}
    />
  </div>
</template>
```

### Variants

The default card, a layered card (`@isLayered`, Carbon's layered-tile styling instead of the chat shell's default background) and a flush card (`@isFlush`, no default padding, useful when the body needs to reach the card's edges).

```gts
import { Card } from 'carbon-components-ember/ai-chat';

<template>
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
</template>
```
