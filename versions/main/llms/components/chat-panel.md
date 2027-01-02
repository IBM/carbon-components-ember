# Chat shell/Panels

Use `ChatPanel` for panels over the chat, in `ChatShell`'s `panels` block, with `header`, `body` and `footer` blocks. Of the open panels, the shell shows the one with the highest `@priority`, between equals the last in the page, and makes what it covers inert.

When the active panel closes or is removed, the shell restores its trigger if focus stayed within the panel. A panel covered by another keeps its trigger for later. If the trigger can't take focus, the shell focuses the first control of the remaining panel, or its dialog; with no panel left, it calls `@onPanelFocusFallback`. Panels don't trap Tab, and initial focus and Escape are the app's: skip initial focus when `@onOpenEnd` reports `isReactivation`.

[Source code](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-shell) | [Feedback](https://github.com/carbon-design-system/carbon-ai-chat/issues)

```js
import { ChatPanel } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@open` | `boolean` | `false` | Opens the panel. |
| `@priority` | `number` | `0` | Among open panels of a `ChatShell`, only the one with the highest priority shows; between equals, the last in the page. |
| `@fullWidth` | `boolean` | `false` | Spans the whole width of its container. |
| `@noScroll` | `boolean` | `false` | Leaves scrolling in the body to its content. |
| `@showChatHeader` | `boolean` | `false` | Leaves the chat shell's header showing above the panel. |
| `@showFrame` | `boolean` | `false` | Draws a frame around the content. |
| `@aiEnabled` | `boolean` | `false` | Shows the AI gradient background. |
| `@bodyNoPadding` | `boolean` | `false` | Removes the body's padding. |
| `@animationOnOpen` | `"fade-in" \| "slide-in-from-bottom" \| "slide-in-from-end" \| "slide-in-from-start"` |  | The animation that opens it. |
| `@animationOnClose` | `"fade-out" \| "slide-out-to-bottom" \| "slide-out-to-end" \| "slide-out-to-start" \| "slide-out-to-top"` |  | The animation that closes it. |
| `@inert` | `boolean` | `false` | Closes the panel while set, keeping `@open`, and makes it inert. |
| `@panelAriaLabel` | `string` | `'Panel'` | The dialog's accessible name. |
| `@panelAriaLabelledby` | `string` |  | The id of the element that names the dialog, over `@panelAriaLabel`. |
| `@onOpenStart` | `() => void` |  | Called when it starts to open. |
| `@onOpenEnd` | `(detail: { isReactivation: boolean; }) => void` |  | Called once it has opened. `isReactivation` is `true` when an open panel shows again after another covered it: skip initial focus then. |
| `@onCloseStart` | `() => void` |  | Called when it starts to close. |
| `@onCloseEnd` | `() => void` |  | Called once it has closed. |
| `@onBodyScroll` | `(detail: ChatPanelBodyScroll) => void` |  | Called as the body scrolls. |

## Blocks

- `<:header>`
- `<:body>`
- `<:footer>`

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import {
  CardFooter,
  ChatPanel,
  ChatShell,
} from 'carbon-components-ember/ai-chat';

import type { TOC } from '@ember/component/template-only';
import type { ChatShellSignature } from 'carbon-components-ember/components/ai-chat/chat-shell';

const ACTIONS = [
  { id: 'secondary', label: 'Secondary', kind: 'secondary' as const },
  { id: 'primary', label: 'Primary', kind: 'primary' as const },
];

const Shell: TOC<{
  Args: { corners?: ChatShellSignature['Args']['cornerAll'] };
  Blocks: { panels: [] };
}> = <template>
  <ChatShell
    class="ai-chat-chat-shell-panels-story__shell"
    @aiEnabled={{true}}
    @showFrame={{true}}
    @cornerAll={{@corners}}
    @showHistory={{false}}
  >
    <:header>
      <div
        class="ai-chat-chat-shell-panels-story__sample ai-chat-chat-shell-panels-story__sample--header"
      >Header</div>
    </:header>
    <:messages>
      <div
        class="ai-chat-chat-shell-panels-story__sample ai-chat-chat-shell-panels-story__sample--messages"
      >Messages</div>
    </:messages>
    <:input>
      <div
        class="ai-chat-chat-shell-panels-story__sample ai-chat-chat-shell-panels-story__sample--input"
      >Input</div>
    </:input>
    <:panels>{{yield to="panels"}}</:panels>
  </ChatShell>
</template>;

<template>
  <Shell @corners="round">
    <:panels>
      <ChatPanel
        @open={{true}}
        @priority={{0}}
        @fullWidth={{false}}
        @showChatHeader={{true}}
        @showFrame={{true}}
        @aiEnabled={{false}}
        @animationOnOpen="slide-in-from-bottom"
        @animationOnClose="slide-out-to-bottom"
        @panelAriaLabel="Configurable panel"
      >
        <:header><h4>Panel Header</h4></:header>
        <:body>
          <div class="ai-chat-chat-shell-panels-story__panel-sample">
            <p>This is a configurable panel embedded in the chat shell. Use the
              controls to adjust panel properties and see how they affect the
              display.</p>
            <p>Toggle the "open" control to see the panel's animation behavior.</p>
          </div>
        </:body>
        <:footer><CardFooter @actions={{ACTIONS}} /></:footer>
      </ChatPanel>
    </:panels>
  </Shell>
</template>
```

### Embedded

```gts
// As in an example above: Shell.

import { trackedObject } from '@ember/reactive/collections';
import {
  CardFooter,
  ChatPanel,
  ChatShell,
} from 'carbon-components-ember/ai-chat';
import { Toggle } from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { ChatShellSignature } from 'carbon-components-ember/components/ai-chat/chat-shell';

const ACTIONS = [
  { id: 'secondary', label: 'Secondary', kind: 'secondary' as const },
  { id: 'primary', label: 'Primary', kind: 'primary' as const },
];

const PANELS = [
  {
    id: 'primary-full',
    label: 'fullscreen takeover panel. (highest priority)',
  },
  { id: 'tertiary-full', label: 'fullscreen panel' },
  { id: 'tertiary', label: 'standard panel' },
  { id: 'tertiary-no-header', label: 'standard panel takeover panel' },
] as const;

type PanelId = (typeof PANELS)[number]['id'];

const open = trackedObject<Record<PanelId, boolean>>({
  'primary-full': false,
  'tertiary-full': false,
  tertiary: false,
  'tertiary-no-header': false,
});
const isOpen = (id: PanelId) => open[id];

const setOpen = (id: PanelId, value: boolean) => {
  open[id] = value;
};

<template>
  <div class="ai-chat-chat-shell-panels-story__controls">
    <p>Toggle open/closed various example panels. Only one panel will be opened
      at a time. Which panel is opened will depend first on its "priority"
      attribute, and in the case of a priority tie, on their order in the page.</p>
    {{#each PANELS key="id" as |item|}}
      <Toggle
        @id="chat-panel-{{item.id}}"
        @labelText={{item.label}}
        @toggled={{isOpen item.id}}
        @onToggle={{fn setOpen item.id}}
      />
    {{/each}}
  </div>
  <Shell @corners="round">
    <:panels>
      <ChatPanel
        @open={{open.tertiary}}
        @showChatHeader={{true}}
        @showFrame={{true}}
        @animationOnOpen="slide-in-from-bottom"
        @animationOnClose="slide-out-to-bottom"
        @panelAriaLabel="Standard panel"
      >
        <:header><h4>Standard panel</h4></:header>
        <:body>Slide in from bottom with frame while showing chat header<br />
          Lowest priority panel.</:body>
      </ChatPanel>
      <ChatPanel
        @open={{isOpen "tertiary-no-header"}}
        @animationOnOpen="slide-in-from-bottom"
        @animationOnClose="slide-out-to-bottom"
        @panelAriaLabel="Standard panel takeover panel"
      >
        <:header><h4>Standard panel takeover panel</h4></:header>
        <:body>Slide in from bottom without chat header or content frame<br />
          Lowest priority panel.</:body>
      </ChatPanel>
      <ChatPanel
        @open={{isOpen "tertiary-full"}}
        @showChatHeader={{true}}
        @showFrame={{true}}
        @fullWidth={{true}}
        @animationOnOpen="slide-in-from-bottom"
        @animationOnClose="slide-out-to-bottom"
        @panelAriaLabel="Fullscreen panel"
      >
        <:header><h4>Fullscreen panel</h4></:header>
        <:body>
          <p>Slide in from bottom full width with frame. This panel demonstrates
            all panel slots: header, body, and footer. These slots are
            compatible with all panel views.</p>
        </:body>
        <:footer><CardFooter @actions={{ACTIONS}} /></:footer>
      </ChatPanel>
      <ChatPanel
        @open={{isOpen "primary-full"}}
        @priority={{2}}
        @fullWidth={{true}}
        @panelAriaLabel="Fullscreen takeover panel"
      >
        <:header><h4>Fullscreen takeover panel. (highest priority)</h4></:header>
        <:body>No animation take over panel<br />
          Highest priority, full width</:body>
      </ChatPanel>
    </:panels>
  </Shell>
</template>
```
