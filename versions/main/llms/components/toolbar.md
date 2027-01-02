# Toolbar

`Toolbar` renders a horizontal action bar: a navigation area, a title, and a row of icon-button actions. Setting `@overflow` collapses actions that don't fit the available width into an overflow menu; actions marked `fixed` never overflow. An action with `href`, or `route` (plus `models` and `query`) for one of the app's routes, is a link.

The `navigation`, `title`, `fixedActions` and `decorator` named blocks mirror upstream's slots of the same names.

```js
import { Toolbar } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@actions` | `ToolbarAction[]` |  | The toolbar's actions. An action marked fixed stays visible when `@overflow` collapses the others. |
| `@overflow` | `boolean` | `false` | Enables responsive overflow: actions that don't fit the available width collapse into an overflow menu. When `false` (the default), all actions render inline in their given order, with no measurement and no overflow menu. |
| `@titleText` | `string` |  | The title's text, shown before `@nameText`. |
| `@nameText` | `string` |  | The name shown after `@titleText`. |

## Blocks

- `<:navigation>`: The toolbar's leading navigation area.
- `<:title>`: Overrides the default title (built from `@titleText`/`@nameText`).
- `<:fixedActions>`: Actions that always stay visible, rendered after the overflow menu.
- `<:decorator>`: An AI label, before the actions.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Toolbar } from 'carbon-components-ember/ai-chat';
import { AILabel, Button } from 'carbon-components-ember/components';
import Close from 'carbon-components-ember/components/icons/close';
import Download from 'carbon-components-ember/components/icons/download';
import Home from 'carbon-components-ember/components/icons/home';
import Launch from 'carbon-components-ember/components/icons/launch';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import Share from 'carbon-components-ember/components/icons/share';
import Version from 'carbon-components-ember/components/icons/version';
import { PoweredByWatsonx } from '../fixtures/ai-chat.gts';

import type {
  ToolbarAction,
  ToolbarSignature,
} from 'carbon-components-ember/components/ai-chat/toolbar';

type StoryArgs = ToolbarSignature['Args'] & {
  /** Story-only: which predefined action list to render. */
  actionList: 'Advanced list' | 'Basic list' | 'Close only' | 'None';
  /** Story-only: content of the `title` block (upstream `title` slot). */
  titleSlot: 'default' | 'with truncation' | 'none';
  /** Story-only: content of the `navigation` block. */
  navigation: 'home' | 'back' | 'custom 1' | 'custom 2' | 'none';
  /** Story-only: content of the `fixedActions` block. */
  fixedActions: 'custom 1' | 'none';
  /** Story-only: renders an AI label in the `decorator` block. */
  aiLabel: boolean;
  /** Story-only: sets `--cds-aichat-border-radius: 8px` on the toolbar. */
  borderRadius: boolean;
  /** Story-only: called with an action's text when it is clicked. */
  onActionClick: (text: string) => void;
};

function actionLists(
  onClick: (text: string) => void,
): Record<StoryArgs['actionList'], ToolbarAction[]> {
  const make = (
    text: string,
    icon: ToolbarAction['icon'],
    extra: Partial<ToolbarAction> = {},
  ): ToolbarAction => ({
    text,
    icon,
    size: 'md',
    onClick: () => onClick(text),
    ...extra,
  });

  return {
    'Advanced list': [
      make('Version', Version),
      make('Download', Download),
      make('Share', Share),
      make('Launch', Launch),
      make('Maximize', Maximize),
      make('Close', Close, { fixed: true }),
    ],
    'Basic list': [
      make('Launch', Launch),
      make('Maximize', Maximize),
      make('Close', Close, { fixed: true }),
    ],
    'Close only': [make('Close', Close, { fixed: true })],
    None: [],
  };
}

const onActionClick = (...values: unknown[]) =>
  console.log('onActionClick', ...values);

const actions = actionLists(onActionClick)['Advanced list'];
const navClick = () => onActionClick('navigation');
const fixedClick = () => onActionClick('fixed');

<template>
  <Toolbar
    @actions={{actions}}
    @overflow={{true}}
    class="ai-chat-toolbar-story__bar"
  >
    <:navigation>
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription="Home"
        @tooltipPosition="bottom"
        @tooltipAlignment="start"
        @size="md"
        {{on "click" navClick}}
      >
        <Home @size={{16}} />
      </Button>
    </:navigation>
    <:title>
      <div class="ai-chat-toolbar-story__nowrap-title">
        Title
        <span class="cds--type-heading-compact-01">text</span>
      </div>
    </:title>
    <:fixedActions>
    </:fixedActions>
    <:decorator><AILabel @size="2xs" @align="bottom" as |label|>
        <label.Content><PoweredByWatsonx /></label.Content>
      </AILabel></:decorator>
  </Toolbar>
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

### With Title Text

```gts
// As in an example above: StoryArgs, actionLists.

import { Toolbar } from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';
import ArrowLeft from 'carbon-components-ember/components/icons/arrow-left';
import Close from 'carbon-components-ember/components/icons/close';
import Download from 'carbon-components-ember/components/icons/download';
import Launch from 'carbon-components-ember/components/icons/launch';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import Share from 'carbon-components-ember/components/icons/share';
import Version from 'carbon-components-ember/components/icons/version';

import type {
  ToolbarAction,
  ToolbarSignature,
} from 'carbon-components-ember/components/ai-chat/toolbar';

const onActionClick = (...values: unknown[]) =>
  console.log('onActionClick', ...values);

const actions = actionLists(onActionClick)['Basic list'];
const navClick = () => onActionClick('navigation');

<template>
  <Toolbar
    @actions={{actions}}
    @overflow={{true}}
    @titleText="Conversation"
    @nameText="with watsonx"
    class="ai-chat-toolbar-story__bar ai-chat-toolbar-story__rounded"
  >
    <:navigation>
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @iconDescription="Back"
        @tooltipPosition="bottom"
        @tooltipAlignment="start"
        @size="md"
        {{on "click" navClick}}
      >
        <ArrowLeft @size={{16}} />
      </Button>
    </:navigation>
  </Toolbar>
</template>
```

### Narrow With Overflow

```gts
import { Toolbar } from 'carbon-components-ember/ai-chat';
import Add from 'carbon-components-ember/components/icons/add';
import Renew from 'carbon-components-ember/components/icons/renew';
import Settings from 'carbon-components-ember/components/icons/settings';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

import type { ToolbarAction } from 'carbon-components-ember/components/ai-chat/toolbar';

const onActionClick = (...values: unknown[]) =>
  console.log('onActionClick', ...values);

const click = (text: string) => () => onActionClick(text);
const actions: ToolbarAction[] = [
  { text: 'Add', icon: Add, onClick: click('Add') },
  { text: 'Refresh', icon: Renew, onClick: click('Refresh'), fixed: true },
  { text: 'Settings', icon: Settings, onClick: click('Settings') },
  {
    text: 'Delete',
    icon: TrashCan,
    danger: true,
    onClick: click('Delete'),
  },
];

<template>
  <div class="ai-chat-toolbar-story__frame">
    <Toolbar
      @titleText="Conversation"
      @overflow={{true}}
      @actions={{actions}}
    />
  </div>
</template>
```

### Toggleable actions

An action with `isSelected` is a toggle. Click the star to see it selected.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Toolbar } from 'carbon-components-ember/ai-chat';
import Close from 'carbon-components-ember/components/icons/close';
import Download from 'carbon-components-ember/components/icons/download';
import Star from 'carbon-components-ember/components/icons/star';
import StarFilled from 'carbon-components-ember/components/icons/star-filled';

import type { ToolbarAction } from 'carbon-components-ember/components/ai-chat/toolbar';

const onActionClick = (...values: unknown[]) =>
  console.log('onActionClick', ...values);

const state = trackedObject({ isOn: false });
const getActions = (isOn: boolean): ToolbarAction[] => [
  {
    text: 'Favourite',
    icon: isOn ? StarFilled : Star,
    size: 'md',
    isSelected: isOn,
    onClick: () => {
      state.isOn = !state.isOn;
      onActionClick('Favourite');
    },
  },
  {
    text: 'Download',
    icon: Download,
    size: 'md',
    onClick: () => onActionClick('Download'),
  },
  {
    text: 'Close',
    fixed: true,
    icon: Close,
    size: 'md',
    onClick: () => onActionClick('Close'),
  },
];

<template>
  <Toolbar
    class="ai-chat-toolbar-story__bar"
    @overflow={{true}}
    @actions={{getActions state.isOn}}
  />
</template>
```
