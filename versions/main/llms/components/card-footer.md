# Card/Card Footer

`CardFooter` renders a row of action buttons for a
`Card`'s `<:footer>` block, driven entirely by an `@actions` array
rather than yielded content. When every action's `label` is empty, it
switches to a row of icon-only ghost buttons instead of labeled buttons —
matching upstream's own derivation. Each action's `kind` maps onto this
addon's `Button` component (`'primary'`, `'secondary'`, `'tertiary'`,
`'ghost'`, or `'danger'`); `@onAction` is called with the clicked action
whenever a button is pressed.

```js
import { CardFooter } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@actions` | `CardFooterAction[]` |  | The footer's buttons. Icon-only when none has a `label`; more than two stack vertically. |
| `@onAction` | `(action: CardFooterAction) => void` |  | Called with the action when its button is clicked, after the action's own `onClick`. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs" \| "xl" \| "2xl"` | `'lg'` | The buttons' size. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Card Footer

```gts
import style from 'ember-style-modifier';
import { CardFooter } from 'carbon-components-ember/ai-chat';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';
import Download from 'carbon-components-ember/components/icons/download';
import Launch from 'carbon-components-ember/components/icons/launch';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import View from 'carbon-components-ember/components/icons/view';

import type {
  CardFooterAction,
  CardFooterSignature,
} from 'carbon-components-ember/components/ai-chat/card-footer';

const payload = { test: 'value' };

const PRESETS: Record<string, CardFooterAction[] | undefined> = {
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

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

type StoryArgs = CardFooterSignature['Args'] & {
  /** Story-only: preset `@actions`. */
  footerActions?: string;
  /** Story-only: max width of the story wrapper. */
  maxWidth?: keyof typeof MAX_WIDTHS;
  /** Story-only: sets `--cds-aichat-border-radius: 8px` on the footer. */
  borderRadius?: boolean;
};

const wrapperStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const presetFor = (name: string | undefined) =>
  name ? PRESETS[name] : undefined;

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div {{style (wrapperStyle "sm")}}>
    <CardFooter
      @size="lg"
      @actions={{presetFor "primary danger buttons"}}
      @onAction={{onAction}}
    />
  </div>
</template>
```

### Icon Buttons

```gts
// As in an example above: PRESETS, StoryArgs.

import style from 'ember-style-modifier';
import { CardFooter } from 'carbon-components-ember/ai-chat';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';
import Download from 'carbon-components-ember/components/icons/download';
import Launch from 'carbon-components-ember/components/icons/launch';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import View from 'carbon-components-ember/components/icons/view';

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

const wrapperStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const presetFor = (name: string | undefined) =>
  name ? PRESETS[name] : undefined;

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div {{style (wrapperStyle "sm")}}>
    <CardFooter
      @size="lg"
      @actions={{presetFor "2 ghost icon buttons"}}
      @onAction={{onAction}}
    />
  </div>
</template>
```

### Disabled Action

```gts
// As in an example above: PRESETS, StoryArgs.

import style from 'ember-style-modifier';
import { CardFooter } from 'carbon-components-ember/ai-chat';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';
import Download from 'carbon-components-ember/components/icons/download';
import Launch from 'carbon-components-ember/components/icons/launch';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import View from 'carbon-components-ember/components/icons/view';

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

const wrapperStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const presetFor = (name: string | undefined) =>
  name ? PRESETS[name] : undefined;

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div {{style (wrapperStyle "sm")}}>
    <CardFooter
      @size="lg"
      @actions={{presetFor "1 ghost button with disabled state"}}
      @onAction={{onAction}}
    />
  </div>
</template>
```

### Viewing Action

```gts
// As in an example above: PRESETS, StoryArgs.

import style from 'ember-style-modifier';
import { CardFooter } from 'carbon-components-ember/ai-chat';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';
import Download from 'carbon-components-ember/components/icons/download';
import Launch from 'carbon-components-ember/components/icons/launch';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import View from 'carbon-components-ember/components/icons/view';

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

const wrapperStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});

const presetFor = (name: string | undefined) =>
  name ? PRESETS[name] : undefined;

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div {{style (wrapperStyle "sm")}}>
    <CardFooter
      @size="lg"
      @actions={{presetFor "1 ghost button with viewing state"}}
      @onAction={{onAction}}
    />
  </div>
</template>
```

### In A Card

Labeled actions and icon-only actions (no `label`; each icon button is wrapped in a `Tooltip` using `tooltipText`) inside a `Card`, reporting the last action.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Card, CardFooter } from 'carbon-components-ember/ai-chat';
import Edit from 'carbon-components-ember/components/icons/edit';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

import type { CardFooterAction } from 'carbon-components-ember/components/ai-chat/card-footer';

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

const state = trackedObject({ last: '(none yet)' });

const handleAction = (action: CardFooterAction) => {
  state.last = action.label || action.id;
  onAction?.(action);
};

const labeledActions: CardFooterAction[] = [
  { id: 'accept', label: 'Accept', kind: 'primary' },
  { id: 'reject', label: 'Reject', kind: 'secondary' },
];
const iconActions: CardFooterAction[] = [
  { id: 'edit', label: '', icon: Edit, tooltipText: 'Edit' },
  {
    id: 'delete',
    label: '',
    icon: TrashCan,
    tooltipText: 'Delete',
    kind: 'danger',
  },
];

<template>
  <div class="ai-chat-card-footer-story__row">
    <Card @isFlush={{true}} class="ai-chat-card-footer-story__card">
      <:body>
        <div class="ai-chat-card-footer-story__body">
          <h5>Confirm action</h5>
          Do you want to proceed?
        </div>
      </:body>
      <:footer>
        <CardFooter @actions={{labeledActions}} @onAction={{handleAction}} />
      </:footer>
    </Card>
    <Card @isFlush={{true}} class="ai-chat-card-footer-story__card">
      <:body>
        <div class="ai-chat-card-footer-story__body">
          <h5>Icon actions</h5>
          Actions with no label render as icon-only buttons.
        </div>
      </:body>
      <:footer>
        <CardFooter @actions={{iconActions}} @onAction={{handleAction}} />
      </:footer>
    </Card>
  </div>
  <p>last action: <output>{{state.last}}</output></p>
</template>
```
