# Card/Preview Card

`CardSteps` renders a vertical list of steps — e.g. an
agent's reasoning or progress trail — for use inside a `Card`'s
`<:body>` block. Each step's `kind` is one of `IconIndicator`'s kinds
(`'failed'`, `'caution-major'`, `'caution-minor'`, `'undefined'`,
`'succeeded'`, `'normal'`, `'in-progress'`, `'incomplete'`,
`'not-started'`, `'pending'`, `'unknown'`, `'informative'`);
`'in-progress'` renders a spinner instead of an icon. A step with no
`kind` renders only its `label`.

The other stories here mirror upstream's preview-card compositions of
`Card`, `CardFooter`, `Toolbar` and `CardSteps`.

```js
import { CardSteps } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@steps` | `CardStep[]` |  | The steps to list, each with a `title` and optionally a `description`, a status `kind` and a status `label`. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Small

```gts
import style from 'ember-style-modifier';
import { Card, CardFooter } from 'carbon-components-ember/ai-chat';
import { AILabel } from 'carbon-components-ember/components';
import Download from 'carbon-components-ember/components/icons/download';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import View from 'carbon-components-ember/components/icons/view';
import { PoweredByWatsonx } from '../fixtures/ai-chat.gts';

import type { CardFooterAction } from 'carbon-components-ember/components/ai-chat/card-footer';
import type { CardStepsSignature } from 'carbon-components-ember/components/ai-chat/card-steps';
import type { IconIndicatorKind } from 'carbon-components-ember/components/icon-indicator';

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

const payload = { test: 'value' };

const PREVIEW_FOOTER_PRESETS: Record<string, CardFooterAction[] | undefined> = {
  '2 ghost icon buttons': [
    {
      id: 'ghost 1',
      label: '',
      kind: 'ghost',
      tooltipText: 'Download',
      icon: Download,
      payload,
    },
    {
      id: 'ghost 2',
      label: '',
      kind: 'ghost',
      tooltipText: 'Maximize',
      icon: Maximize,
      payload,
    },
  ],
  '1 ghost button with icon': [
    {
      id: 'docs',
      label: 'View details',
      kind: 'ghost',
      icon: Maximize,
      payload,
    },
  ],
  '1 ghost button with disabled state': [
    {
      id: 'docs',
      label: 'View details',
      kind: 'ghost',
      icon: Maximize,
      disabled: true,
      payload,
    },
  ],
  '1 ghost button with viewing state': [
    {
      id: 'docs',
      label: 'Viewing',
      kind: 'ghost',
      icon: View,
      isViewing: true,
      payload,
    },
  ],
  none: undefined,
};

type StoryArgs = CardStepsSignature['Args'] & {
  /** Story-only: `Card`'s `@isLayered`. */
  isLayered?: boolean;
  /** Story-only: `Card`'s `@isFlush`. */
  isFlush?: boolean;
  /** Story-only: max width of the story wrapper. */
  maxWidth?: keyof typeof MAX_WIDTHS;
  /** Story-only: preset footer actions. */
  footerActions?: string;
  /** Story-only: renders an AI label in the card's or toolbar's `decorator` block. */
  aiLabel?: boolean;
  /** Story-only: called with the clicked footer action. */
  onAction?: (action: CardFooterAction) => void;
  /** Story-only: called with the clicked toolbar action's text. */
  onToolbarAction?: (text: string) => void;
  /** Story-only (`CardSteps`): number of steps rendered. */
  numberOfSteps?: number;
  /** Story-only (`CardSteps`): label of each step. */
  label?: string;
  /** Story-only (`CardSteps`): kind of each step (`none` for no indicator). */
  kind?: IconIndicatorKind | 'none';
  /** Story-only (`CardSteps`): title of each step. */
  title?: string;
  /** Story-only (`CardSteps`): description of each step. */
  description?: string;
};

const wrapperStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const footerFor = (name: string | undefined) =>
  name ? PREVIEW_FOOTER_PRESETS[name] : undefined;

const PreviewHeading = <template>
  <h4 class="ai-chat-card-steps-story__heading">Document title</h4>
  <p class="ai-chat-card-steps-story__text">Subtitle</p>
</template>;

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div {{style (wrapperStyle "sm")}}>
    <Card @isLayered={{false}} @isFlush={{true}}>
      <:body>
        <div class="ai-chat-card-steps-story__padded"><PreviewHeading /></div>
      </:body>
      <:footer>
        <CardFooter
          @size="md"
          @actions={{footerFor "2 ghost icon buttons"}}
          @onAction={{onAction}}
        />
      </:footer>
      <:decorator><AILabel @size="mini" @align="bottom-end" as |label|>
          <label.Content><PoweredByWatsonx /></label.Content>
        </AILabel></:decorator>
    </Card>
  </div>
</template>

// app/fixtures/ai-chat.gts
import type { TOC } from '@ember/component/template-only';

// What Carbon AI Chat's stories show in an AI label.
export const PoweredByWatsonx: TOC<object> = <template>
  <div>
    <h4>Powered by IBM watsonx</h4>
    <div>IBM watsonx is powered by the latest AI models to intelligently process
      conversations and provide help whenever and wherever you may need it.</div>
  </div>
</template>;
```

### Default

```gts
// As in an example above: PREVIEW_FOOTER_PRESETS, StoryArgs, app/fixtures/ai-chat.gts.

import style from 'ember-style-modifier';
import { Card, CardFooter } from 'carbon-components-ember/ai-chat';
import { AILabel } from 'carbon-components-ember/components';
import Download from 'carbon-components-ember/components/icons/download';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import View from 'carbon-components-ember/components/icons/view';
import { PoweredByWatsonx } from '../fixtures/ai-chat.gts';

import type { CardFooterAction } from 'carbon-components-ember/components/ai-chat/card-footer';
import type { CardStepsSignature } from 'carbon-components-ember/components/ai-chat/card-steps';
import type { IconIndicatorKind } from 'carbon-components-ember/components/icon-indicator';

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

const payload = { test: 'value' };

const wrapperStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const footerFor = (name: string | undefined) =>
  name ? PREVIEW_FOOTER_PRESETS[name] : undefined;

const PreviewHeading = <template>
  <h4 class="ai-chat-card-steps-story__heading">Document title</h4>
  <p class="ai-chat-card-steps-story__text">Subtitle</p>
</template>;

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div {{style (wrapperStyle "lg")}}>
    <Card @isLayered={{false}} @isFlush={{true}}>
      <:header>
        <div class="ai-chat-card-steps-story__header">
          <PreviewHeading />
          <p class="ai-chat-card-steps-story__text">Subtitle</p>
        </div>
      </:header>
      <:body><div class="ai-chat-card-steps-story__placeholder"></div></:body>
      <:footer>
        <CardFooter
          @size="md"
          @actions={{footerFor "1 ghost button with icon"}}
          @onAction={{onAction}}
        />
      </:footer>
      <:decorator><AILabel @size="mini" @align="bottom-end" as |label|>
          <label.Content><PoweredByWatsonx /></label.Content>
        </AILabel></:decorator>
    </Card>
  </div>
</template>
```

### With Toolbar

```gts
// As in an example above: PREVIEW_FOOTER_PRESETS, StoryArgs, app/fixtures/ai-chat.gts.

import style from 'ember-style-modifier';
import { Card, CardFooter, Toolbar } from 'carbon-components-ember/ai-chat';
import { AILabel } from 'carbon-components-ember/components';
import Download from 'carbon-components-ember/components/icons/download';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import Share from 'carbon-components-ember/components/icons/share';
import Version from 'carbon-components-ember/components/icons/version';
import View from 'carbon-components-ember/components/icons/view';
import { PoweredByWatsonx } from '../fixtures/ai-chat.gts';

import type { CardFooterAction } from 'carbon-components-ember/components/ai-chat/card-footer';
import type { CardStepsSignature } from 'carbon-components-ember/components/ai-chat/card-steps';
import type { ToolbarAction } from 'carbon-components-ember/components/ai-chat/toolbar';
import type { IconIndicatorKind } from 'carbon-components-ember/components/icon-indicator';

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

const payload = { test: 'value' };

const wrapperStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const footerFor = (name: string | undefined) =>
  name ? PREVIEW_FOOTER_PRESETS[name] : undefined;

const toolbarActionsFor = (
  onClick: StoryArgs['onToolbarAction'],
): ToolbarAction[] =>
  [
    { text: 'Version', icon: Version },
    { text: 'Download', icon: Download },
    { text: 'Share', icon: Share },
    { text: 'Maximize', icon: Maximize },
  ].map((action) => ({
    ...action,
    size: 'md' as const,
    onClick: () => onClick?.(action.text),
  }));

const onToolbarAction = (...values: unknown[]) =>
  console.log('onToolbarAction', ...values);
const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div {{style (wrapperStyle "lg")}}>
    <Card @isLayered={{false}} @isFlush={{true}}>
      <:header>
        <Toolbar
          class="ai-chat-card-steps-story__toolbar"
          @overflow={{true}}
          @actions={{toolbarActionsFor onToolbarAction}}
        >
          <:title>
            <h4 class="ai-chat-card-steps-story__heading-line">Resource
              consumption</h4>
          </:title>
          <:decorator><AILabel @size="2xs" @align="bottom" as |label|>
              <label.Content><PoweredByWatsonx /></label.Content>
            </AILabel></:decorator>
        </Toolbar>
      </:header>
      <:body><div class="ai-chat-card-steps-story__placeholder"></div></:body>
      <:footer>
        <CardFooter
          @size="md"
          @actions={{footerFor "none"}}
          @onAction={{onAction}}
        />
      </:footer>
    </Card>
  </div>
</template>
```

### With Steps

```gts
// As in an example above: PREVIEW_FOOTER_PRESETS, StoryArgs, app/fixtures/ai-chat.gts.

import { registerDestructor } from '@ember/destroyable';
import { trackedObject } from '@ember/reactive/collections';
import Component from '@glimmer/component';
import style from 'ember-style-modifier';
import {
  Card,
  CardFooter,
  CardSteps,
  Toolbar,
} from 'carbon-components-ember/ai-chat';
import { AILabel } from 'carbon-components-ember/components';
import Download from 'carbon-components-ember/components/icons/download';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import View from 'carbon-components-ember/components/icons/view';
import { PoweredByWatsonx } from '../fixtures/ai-chat.gts';

import type Owner from '@ember/owner';
import type { CardFooterAction } from 'carbon-components-ember/components/ai-chat/card-footer';
import type {
  CardStep,
  CardStepsSignature,
} from 'carbon-components-ember/components/ai-chat/card-steps';
import type { IconIndicatorKind } from 'carbon-components-ember/components/icon-indicator';

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

const payload = { test: 'value' };

const wrapperStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const footerFor = (name: string | undefined) =>
  name ? PREVIEW_FOOTER_PRESETS[name] : undefined;

const STEP_TIMES = [3000, 1000, 500, 4000, 2000];

class ProgressingSteps extends Component<{
  Blocks: { default: [steps: CardStep[], status: string] };
}> {
  state = trackedObject<{ steps: CardStep[]; status: string }>({
    status: 'running',
    steps: [
      'Estimate inventory needs in all locations',
      'Identify locations with excess inventory',
      'Prepare multiple rebalancing scenarios',
      'Rank rebalancing scenarios for speed and cost',
      'Prepare recommendations',
    ].map((title, index) => ({
      label: `Step ${index + 1}`,
      title,
      kind: index === 0 ? 'in-progress' : 'not-started',
      description: index === 0 ? 'In progress...' : 'Not started',
    })),
  });

  timer?: ReturnType<typeof setTimeout>;

  constructor(owner: Owner, args: object) {
    super(owner, args);
    this.schedule(0);
    registerDestructor(this, () => clearTimeout(this.timer));
  }

  schedule(current: number) {
    this.timer = setTimeout(() => this.proceed(current), STEP_TIMES[current]);
  }

  proceed(current: number) {
    const steps = [...this.state.steps];

    steps[current] = {
      ...steps[current]!,
      kind: 'succeeded',
      description: 'Completed successfully',
    };
    const next = current + 1;

    if (steps[next]) {
      steps[next] = {
        ...steps[next],
        kind: 'in-progress',
        description: 'In progress...',
      };
      this.schedule(next);
    } else {
      this.state.status = 'completed';
    }

    this.state.steps = steps;
  }

  <template>{{yield this.state.steps this.state.status}}</template>
}

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div {{style (wrapperStyle "lg")}}>
    <ProgressingSteps as |steps status|>
      <Card @isLayered={{false}} @isFlush={{true}}>
        <:header>
          <Toolbar class="ai-chat-card-steps-story__toolbar">
            <:title>
              <div class="ai-chat-card-steps-story__title">
                <h4 class="ai-chat-card-steps-story__heading-flush">Optimising
                  excess inventory</h4>
                <p class="ai-chat-card-steps-story__text">
                  Status:
                  {{status}}
                </p>
              </div>
            </:title>
            <:decorator><AILabel @size="mini" @align="bottom" as |label|>
                <label.Content><PoweredByWatsonx /></label.Content>
              </AILabel></:decorator>
          </Toolbar>
        </:header>
        <:body>
          <CardSteps @steps={{steps}} />
        </:body>
        <:footer>
          <CardFooter
            @size="md"
            @actions={{footerFor "1 ghost button with icon"}}
            @onAction={{onAction}}
          />
        </:footer>
      </Card>
    </ProgressingSteps>
  </div>
</template>
```

### Card Steps

```gts
// As in an example above: StoryArgs.

import style from 'ember-style-modifier';
import { CardSteps } from 'carbon-components-ember/ai-chat';

import type { CardFooterAction } from 'carbon-components-ember/components/ai-chat/card-footer';
import type {
  CardStep,
  CardStepsSignature,
} from 'carbon-components-ember/components/ai-chat/card-steps';
import type { IconIndicatorKind } from 'carbon-components-ember/components/icon-indicator';

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

const wrapperStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const stepsFor = (args: StoryArgs): CardStep[] =>
  Array.from({ length: args.numberOfSteps ?? 1 }, () => ({
    label: args.label,
    kind: args.kind === 'none' ? undefined : args.kind,
    title: args.title ?? '',
    description: args.description,
  }));

const args: StoryArgs = {
  isLayered: false,
  isFlush: true,
  maxWidth: 'lg',
  footerActions: '2 ghost icon buttons',
  aiLabel: true,
  onAction: (...values: unknown[]) => console.log('onAction', ...values),
  onToolbarAction: (...values: unknown[]) =>
    console.log('onToolbarAction', ...values),
  numberOfSteps: 1,
  label: 'Step 1',
  kind: 'in-progress',
  title: 'Estimate inventory needs in all locations',
  description: 'In progress...',
};

<template>
  <div {{style (wrapperStyle "lg")}}>
    <CardSteps @steps={{stepsFor args}} />
  </div>
</template>
```

### Agent Progress

`CardSteps` inside a `Card`'s `<:body>` block, mixing kinds, an in-progress spinner and a step with no indicator.

```gts
import { Card, CardSteps } from 'carbon-components-ember/ai-chat';

const steps = [
  { title: 'Understanding request', kind: 'succeeded' },
  {
    title: 'Searching knowledge base',
    description: 'Checking 12 sources',
    kind: 'in-progress',
    label: 'Running',
  },
  { title: 'Drafting response', kind: 'not-started' },
  { title: 'Plain step with no indicator' },
];

<template>
  <Card class="ai-chat-card-steps-story__card">
    <:header><h5>Agent progress</h5></:header>
    <:body>
      <CardSteps @steps={{steps}} />
    </:body>
  </Card>
</template>
```
