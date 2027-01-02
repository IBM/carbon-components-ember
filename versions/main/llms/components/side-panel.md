# SidePanel

Side panels keep users in context of a page while performing tasks like navigating, editing, viewing details, or configuring something new. This is the SidePanel of Carbon core, which `@carbon/react` v12 exports.

`@open` shows it; closing is up to you: the close button, Escape and a click on the overlay (`@includeOverlay`) call `@onRequestClose`. A panel covers the page, or with `@slideIn` pushes the page's content (`@selectorPageContent`) aside. `@actions` and `@actionToolbarButtons` describe buttons as objects, with their `attributes`, `@currentStep` and `@onNavigationBack` make a multi-step panel, and the `decorator` block takes an AI label.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/side-panel.gts) | [Usage guidelines](https://www.carbondesignsystem.com/patterns/side-panel-pattern)

```js
import { SidePanel } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@actionToolbarButtons` | `SidePanelToolbarButton[]` |  | Sets the action toolbar buttons, shown in the header under the title, each an object that describes a button, with its `attributes`. |
| `@actions` | `ActionSetAction[]` |  | The primary actions in the footer, each an object that describes a button: `label`, `kind`, `disabled`, `loading`, `onClick`, ... and the button's `attributes`. At most four, one `primary` and one `ghost`. |
| `@animateTitle` | `boolean` | `true` | Whether the title animates as the content scrolls. |
| `@closeIconDescription` | `string` | `'Close'` | Names the close button. |
| `@closeIconTooltipAlignment` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'left'` | Where the close button's tooltip opens, relative to it. |
| `@condensedActions` | `boolean` |  | Renders the condensed version, which makes the action buttons shorter. |
| `@currentStep` | `number` | `0` | The current step of a multi-step panel. From step 1 the header shows a back button, which calls `@onNavigationBack`. |
| `@hideCloseButton` | `boolean` |  | Hides the close button. |
| `@includeOverlay` | `boolean` |  | Shows an overlay over the page, which locks its scrolling. |
| `@labelText` | `string` |  | Text above the title. It needs a `@title`. |
| `@launcherButtonRef` | `HTMLElement` |  | The element to return focus to once the panel closes. Without it, focus goes back to the element it came to the panel from. |
| `@navigationBackIconDescription` | `string` | `'Back'` | Names the back button. |
| `@onNavigationBack` | `(event: MouseEvent) => void` |  | Called when the back button is pressed. |
| `@onRequestClose` | `(event: Event) => void` |  | Called to close the panel: by its close button, by Escape and, with an overlay, by a click on it. It should set `@open` to `false`. |
| `@onUnmount` | `() => void` |  | Called once the panel has closed and left the DOM, after its exit animation. Use it for any cleanup its removal needs. |
| `@open` (required) | `boolean` |  | Whether the panel is shown. |
| `@placement` | `"left" \| "right"` | `'right'` | Which side of the page the panel is on. |
| `@preventCloseOnClickOutside` | `boolean` |  | Keeps a click on the overlay from closing the panel. |
| `@resizable` | `boolean` |  | Makes the panel resizable: a handle on its edge resizes it by drag or keyboard on screens wider than 768px. Not for a slide-in panel. |
| `@selectorPageContent` | `string` |  | A CSS selector for the element holding the page's content, which a `@slideIn` panel makes room for. Required with `@slideIn`. |
| `@selectorPrimaryFocus` | `string` |  | A CSS selector for the element in the panel to focus when it opens. Without one, the first element that takes focus gets it. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs" \| "xl" \| "2xl"` | `'md'` | The panel's width. |
| `@slideIn` | `boolean` |  | Pushes the page's content aside (`@selectorPageContent`) instead of covering it. The panel then isn't modal: it doesn't trap focus or close on Escape. |
| `@subtitle` | `string` |  | The subtitle, under the title. Use the `subtitle` block for markup. |
| `@title` | `string` |  | The title. It also names the panel. |

## Blocks

- default block: The panel's content.
- `<:decorator>`: **Experimental:** an AI label, or any other decorator, shown in the header beside the close button. Yields an `AILabel` already set up for it.
  - yields `AILabel` (component)
- `<:subtitle>`: The subtitle, when it needs more than text.

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Slide over

The default panel slides over the page content from the right, or from the left with `@placement="left"`. `@includeOverlay` adds a backdrop.

```gts
import {
  Button,
  Header,
  HeaderName,
  SidePanel,
} from 'carbon-components-ember/components';
import {
  Body,
  captureLauncher,
  panelState,
  withHandlers,
} from '../fixtures/side-panel.gts';

const SUBTITLE =
  'This is some text that would talk about how you could investigate incident management within this side panel.';

const TITLE =
  'Incident management for your application, testing a very long title to see how this behaves with a longer title';

const actions = [{ label: 'Submit' }];
const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const demo = panelState(onRequestClose);

<template>
  <div class="side-panel-story__viewport">
    <Header aria-label="IBM Cloud Pak">
      <HeaderName @href="#">Cloud Pak</HeaderName>
    </Header>
    <div class="side-panel-story__story-content">

      <Button {{captureLauncher demo.state}} {{on "click" demo.toggle}}>
        {{if demo.state.open "Close panel" "Open panel"}}
      </Button>
      <SidePanel
        @open={{demo.state.open}}
        @onRequestClose={{demo.close}}
        @launcherButtonRef={{demo.state.launcher}}
        @title={{TITLE}}
        @subtitle={{SUBTITLE}}
        @size="md"
        @placement="right"
        @includeOverlay={{true}}
        @actions={{withHandlers actions onAction}}
      >
        <Body />
      </SidePanel>

    </div>
  </div>
</template>

// app/fixtures/side-panel.gts
import { trackedObject } from '@ember/reactive/collections';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import {
  DataTable,
  MultiSelect,
  TableBody,
  TableHead,
  TableRow,
  TextArea,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { SidePanelAction } from 'carbon-components-ember/components/side-panel';

// The story's actions plus a handler, so the Actions panel logs them.
export function withHandlers(
  actions: SidePanelAction[] | undefined,
  onAction: (label: string) => void,
): SidePanelAction[] {
  return (actions ?? []).map((action) => ({
    ...action,
    onClick: () => onAction(action.label),
  }));
}

// Keeps the element a panel returns focus to.
export const captureLauncher = modifier(
  (element: HTMLElement, [state]: [{ launcher: HTMLElement | null }]) => {
    state.launcher = element;
  },
);

export function panelState(
  onRequestClose?: (event: Event) => void,
  open = true,
) {
  const state = trackedObject<{
    open: boolean;
    step: number;
    launcher: HTMLElement | null;
  }>({ open, step: 0, launcher: null });

  return {
    state,
    toggle: () => {
      state.open = !state.open;
    },
    close: (event: Event) => {
      state.open = false;
      onRequestClose?.(event);
    },
    next: () => {
      state.step += 1;
    },
    back: () => {
      state.step -= 1;
    },
  };
}

const HEADERS = [
  { key: 'first', header: 'Column header' },
  { key: 'second', header: 'Column header' },
];

const ROWS = ['a', 'b', 'c', 'd', 'e', 'f'].map((id) => ({
  id,
  first: `Cell text ${id}`,
  second: `Cell text ${id}`,
}));

export const Table: TOC<object> = <template>
  <DataTable @rows={{ROWS}} @headers={{HEADERS}} as |table|>
    <table.TableContainer @title="Table" as |Table|>
      <Table>
        <TableHead>
          <TableRow>
            {{#each table.headers key="key" as |header|}}
              <table.TableHeader
                @header={{header}}
              >{{header.header}}</table.TableHeader>
            {{/each}}
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each table.rows key="id" as |row|}}
            <table.TableRow @row={{row}}>
              {{#each row.cells key="id" as |cell|}}
                <table.TableCell @cell={{cell}}>{{cell.value}}</table.TableCell>
              {{/each}}
            </table.TableRow>
          {{/each}}
        </TableBody>
      </Table>
    </table.TableContainer>
  </DataTable>
</template>;

const ITEMS = [{ id: 'all', text: 'Multiselect A' }];

const itemText = (item: { text: string }) => item.text;

// React's Notes field counts what's typed against 100 characters.
class Notes extends Component {
  @tracked value = '';

  get tooLong() {
    return this.value.length > 100;
  }

  setValue = (event: Event) => {
    this.value = (event.target as HTMLTextAreaElement).value;
  };

  <template>
    <div class="side-panel-story__text-area-container">
      <span
        class="side-panel-story__allowed-characters
          {{if this.tooLong 'side-panel-story__allowed-characters--invalid'}}"
      >{{this.value.length}}/100</span>
      <TextArea
        @labelText="Notes"
        @value={{this.value}}
        class="side-panel-story__text-area"
        {{on "input" this.setValue}}
      />
    </div>
  </template>
}

export const Body: TOC<object> = <template>
  <div class="side-panel-story__body-content">
    <h3 class="side-panel-story__body-subheading">Section</h3>
    <div class="side-panel-story__text-inputs">
      <TextInput @labelText="Input A" @id="side-panel-story-text-input-a" />
      <TextInput @labelText="Input B" @id="side-panel-story-text-input-b" />
    </div>
    <div class="side-panel-story__text-inputs">
      <TextInput @labelText="Input C" @id="side-panel-story-text-input-c" />
      <TextInput @labelText="Input D" @id="side-panel-story-text-input-d" />
    </div>
    <div class="side-panel-story__multi-select-container">
      <MultiSelect
        @titleText="Multiselect A"
        @label="Select an item"
        @items={{ITEMS}}
        @itemToString={{itemText}}
        @selectionFeedback="top-after-reopen"
      />
    </div>
    <Notes />
    <h3
      class="side-panel-story__content-subtitle side-panel-story__body-subheading"
    >Section</h3>
    <Table />
  </div>
</template>;
```

### Slide in

`@slideIn` with `@selectorPageContent`, a CSS selector for the page content, pushes that content aside instead of covering it.

```gts
// As in an example above: app/fixtures/side-panel.gts.

import {
  Button,
  Header,
  HeaderName,
  SidePanel,
} from 'carbon-components-ember/components';
import {
  Body,
  captureLauncher,
  panelState,
  withHandlers,
} from '../fixtures/side-panel.gts';

const SUBTITLE =
  'This is some text that would talk about how you could investigate incident management within this side panel.';

const TITLE =
  'Incident management for your application, testing a very long title to see how this behaves with a longer title';

const actions = [{ label: 'Submit' }];
const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const demo = panelState(onRequestClose);

<template>
  <div class="side-panel-story__viewport">
    <Header aria-label="IBM Cloud Pak">
      <HeaderName @href="#">Cloud Pak</HeaderName>
    </Header>
    <div class="side-panel-story__story-content">

      <div id="side-panel-story-page">
        <Button {{captureLauncher demo.state}} {{on "click" demo.toggle}}>
          {{if demo.state.open "Close panel" "Open panel"}}
        </Button>
      </div>
      <SidePanel
        @open={{demo.state.open}}
        @onRequestClose={{demo.close}}
        @launcherButtonRef={{demo.state.launcher}}
        @title={{TITLE}}
        @subtitle={{SUBTITLE}}
        @labelText="Incident management"
        @size="md"
        @placement="right"
        @slideIn={{true}}
        @selectorPageContent="#side-panel-story-page"
        @actions={{withHandlers actions onAction}}
      >
        <Body />
      </SidePanel>

    </div>
  </div>
</template>
```

### With action toolbar

`@actionToolbarButtons` renders a row of icon buttons in the header, below the title. Each is an object with its `label`, `icon` and `onClick`.

```gts
// As in an example above: panelState, Table, Notes, Body.

import {
  Button,
  Header,
  HeaderName,
  SidePanel,
} from 'carbon-components-ember/components';
import {
  Body,
  captureLauncher,
  panelState,
  toolbarWithHandlers,
  withHandlers,
} from '../fixtures/side-panel.gts';

const SUBTITLE =
  'This is some text that would talk about how you could investigate incident management within this side panel.';

const TITLE =
  'Incident management for your application, testing a very long title to see how this behaves with a longer title';

const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const actions = [{ label: 'Submit' }];
const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const demo = panelState(onRequestClose);

<template>
  <div class="side-panel-story__viewport">
    <Header aria-label="IBM Cloud Pak">
      <HeaderName @href="#">Cloud Pak</HeaderName>
    </Header>
    <div class="side-panel-story__story-content">

      <Button {{captureLauncher demo.state}} {{on "click" demo.toggle}}>
        {{if demo.state.open "Close panel" "Open panel"}}
      </Button>
      <SidePanel
        @open={{demo.state.open}}
        @onRequestClose={{demo.close}}
        @launcherButtonRef={{demo.state.launcher}}
        @title={{TITLE}}
        @subtitle={{SUBTITLE}}
        @size="md"
        @placement="right"
        @actionToolbarButtons={{toolbarWithHandlers onAction}}
        @actions={{withHandlers actions onAction}}
      >
        <Body />
      </SidePanel>

    </div>
  </div>
</template>

// app/fixtures/side-panel.gts
import { trackedObject } from '@ember/reactive/collections';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import {
  DataTable,
  MultiSelect,
  TableBody,
  TableHead,
  TableRow,
  TextArea,
  TextInput,
} from 'carbon-components-ember/components';
import Copy from 'carbon-components-ember/components/icons/copy';
import Settings from 'carbon-components-ember/components/icons/settings';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

import type { TOC } from '@ember/component/template-only';
import type {
  SidePanelAction,
  SidePanelToolbarButton,
} from 'carbon-components-ember/components/side-panel';

export const TOOLBAR_BUTTONS: SidePanelToolbarButton[] = [
  { label: 'Copy', leading: true, renderIcon: Copy, kind: 'primary' },
  { label: 'Settings', renderIcon: Settings, hasIconOnly: true },
  { label: 'Delete', renderIcon: TrashCan, hasIconOnly: true },
];

// The story's actions plus a handler, so the Actions panel logs them.
export function withHandlers(
  actions: SidePanelAction[] | undefined,
  onAction: (label: string) => void,
): SidePanelAction[] {
  return (actions ?? []).map((action) => ({
    ...action,
    onClick: () => onAction(action.label),
  }));
}

export function toolbarWithHandlers(
  onAction: (label: string) => void,
): SidePanelToolbarButton[] {
  return TOOLBAR_BUTTONS.map((button) => ({
    ...button,
    onClick: () => onAction(button.label),
  }));
}

// Keeps the element a panel returns focus to.
export const captureLauncher = modifier(
  (element: HTMLElement, [state]: [{ launcher: HTMLElement | null }]) => {
    state.launcher = element;
  },
);

const HEADERS = [
  { key: 'first', header: 'Column header' },
  { key: 'second', header: 'Column header' },
];

const ROWS = ['a', 'b', 'c', 'd', 'e', 'f'].map((id) => ({
  id,
  first: `Cell text ${id}`,
  second: `Cell text ${id}`,
}));

const ITEMS = [{ id: 'all', text: 'Multiselect A' }];

const itemText = (item: { text: string }) => item.text;
```

### Multi-step panel

`@currentStep` makes a multi-step panel. Past the first step the header shows a back button, which calls `@onNavigationBack`.

```gts
// As in an example above: panelState, Table.

import {
  Button,
  Header,
  HeaderName,
  SidePanel,
} from 'carbon-components-ember/components';
import {
  Step,
  captureLauncher,
  panelState,
  withHandlers,
} from '../fixtures/side-panel.gts';

const SUBTITLE =
  'This is some text that would talk about how you could investigate incident management within this side panel.';

const TITLE =
  'Incident management for your application, testing a very long title to see how this behaves with a longer title';

const actions = [{ label: 'Submit' }];
const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const demo = panelState(onRequestClose);

<template>
  <div class="side-panel-story__viewport">
    <Header aria-label="IBM Cloud Pak">
      <HeaderName @href="#">Cloud Pak</HeaderName>
    </Header>
    <div class="side-panel-story__story-content">

      <Button {{captureLauncher demo.state}} {{on "click" demo.toggle}}>
        {{if demo.state.open "Close panel" "Open panel"}}
      </Button>
      <SidePanel
        @open={{demo.state.open}}
        @onRequestClose={{demo.close}}
        @launcherButtonRef={{demo.state.launcher}}
        @currentStep={{demo.state.step}}
        @onNavigationBack={{demo.back}}
        @title={{TITLE}}
        @subtitle={{SUBTITLE}}
        @size="md"
        @placement="right"
        @includeOverlay={{true}}
        @actions={{withHandlers actions onAction}}
      >
        <Step @step={{demo.state.step}} @onNext={{demo.next}} />
      </SidePanel>

    </div>
  </div>
</template>

// app/fixtures/side-panel.gts
import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import {
  Button,
  DataTable,
  TableBody,
  TableHead,
  TableRow,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { SidePanelAction } from 'carbon-components-ember/components/side-panel';

// The story's actions plus a handler, so the Actions panel logs them.
export function withHandlers(
  actions: SidePanelAction[] | undefined,
  onAction: (label: string) => void,
): SidePanelAction[] {
  return (actions ?? []).map((action) => ({
    ...action,
    onClick: () => onAction(action.label),
  }));
}

// Keeps the element a panel returns focus to.
export const captureLauncher = modifier(
  (element: HTMLElement, [state]: [{ launcher: HTMLElement | null }]) => {
    state.launcher = element;
  },
);

const HEADERS = [
  { key: 'first', header: 'Column header' },
  { key: 'second', header: 'Column header' },
];

const ROWS = ['a', 'b', 'c', 'd', 'e', 'f'].map((id) => ({
  id,
  first: `Cell text ${id}`,
  second: `Cell text ${id}`,
}));

export const Step: TOC<{
  Args: { step: number; onNext: () => void };
}> = <template>
  <div class="side-panel-story__body-content">
    {{#if @step}}
      <h3
        class="side-panel-story__content-subtitle side-panel-story__body-subheading"
      >Detail view</h3>
      <Table />
    {{else}}
      <h3
        class="side-panel-story__content-subtitle side-panel-story__body-subheading"
      >Main view</h3>
      <Table />
      <Button @kind="tertiary" {{on "click" @onNext}}>View all</Button>
    {{/if}}
  </div>
</template>;
```

### With AI Label

The `decorator` block yields `AILabel`, which marks the panel's content as AI-generated.

```gts
// As in an example above: panelState, Table, Notes, Body.

import {
  Button,
  Header,
  HeaderName,
  SidePanel,
} from 'carbon-components-ember/components';
import { AIExplanation } from '../fixtures/ai-label.gts';
import {
  Body,
  captureLauncher,
  panelState,
  withHandlers,
} from '../fixtures/side-panel.gts';

const SUBTITLE =
  'This is some text that would talk about how you could investigate incident management within this side panel.';

const TITLE =
  'Incident management for your application, testing a very long title to see how this behaves with a longer title';

const actions = [{ label: 'Submit' }];
const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const demo = panelState(onRequestClose);

<template>
  <div class="side-panel-story__viewport">
    <Header aria-label="IBM Cloud Pak">
      <HeaderName @href="#">Cloud Pak</HeaderName>
    </Header>
    <div class="side-panel-story__story-content">

      <Button {{captureLauncher demo.state}} {{on "click" demo.toggle}}>
        {{if demo.state.open "Close panel" "Open panel"}}
      </Button>
      <SidePanel
        @open={{demo.state.open}}
        @onRequestClose={{demo.close}}
        @launcherButtonRef={{demo.state.launcher}}
        @title={{TITLE}}
        @subtitle={{SUBTITLE}}
        @size="md"
        @placement="right"
        @includeOverlay={{true}}
        @actions={{withHandlers actions onAction}}
      >
        <:decorator as |AILabel|>
          <AILabel @align="bottom" as |label|>
            <label.Content><AIExplanation /></label.Content>
          </AILabel>
        </:decorator>
        <:default><Body /></:default>
      </SidePanel>

    </div>
  </div>
</template>

// app/fixtures/side-panel.gts
import { trackedObject } from '@ember/reactive/collections';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import {
  DataTable,
  MultiSelect,
  TableBody,
  TableHead,
  TableRow,
  TextArea,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { SidePanelAction } from 'carbon-components-ember/components/side-panel';

// The story's actions plus a handler, so the Actions panel logs them.
export function withHandlers(
  actions: SidePanelAction[] | undefined,
  onAction: (label: string) => void,
): SidePanelAction[] {
  return (actions ?? []).map((action) => ({
    ...action,
    onClick: () => onAction(action.label),
  }));
}

// Keeps the element a panel returns focus to.
export const captureLauncher = modifier(
  (element: HTMLElement, [state]: [{ launcher: HTMLElement | null }]) => {
    state.launcher = element;
  },
);

const HEADERS = [
  { key: 'first', header: 'Column header' },
  { key: 'second', header: 'Column header' },
];

const ROWS = ['a', 'b', 'c', 'd', 'e', 'f'].map((id) => ({
  id,
  first: `Cell text ${id}`,
  second: `Cell text ${id}`,
}));

const ITEMS = [{ id: 'all', text: 'Multiselect A' }];

const itemText = (item: { text: string }) => item.text;

// app/fixtures/ai-label.gts
import type { TOC } from '@ember/component/template-only';

export const AIExplanation: TOC<object> = <template>
  <div class="ai-label-explanation">
    <p class="secondary">AI Explained</p>
    <p class="heading">84%</p>
    <p class="secondary bold">Confidence score</p>
    <p class="secondary">
      Lorem ipsum dolor sit amet, di os consectetur adipiscing elit, sed do
      eiusmod tempor incididunt ut fsil labore et dolore magna aliqua.
    </p>
    <hr />
    <p class="secondary">Model type</p>
    <p class="bold">Foundation model</p>
  </div>
</template>;
```

### Specify element to have initial focus

```gts
// As in an example above: panelState, Table, Notes, Body.

import {
  Button,
  Header,
  HeaderName,
  SidePanel,
} from 'carbon-components-ember/components';
import {
  Body,
  captureLauncher,
  panelState,
  withHandlers,
} from '../fixtures/side-panel.gts';

const SUBTITLE =
  'This is some text that would talk about how you could investigate incident management within this side panel.';

const TITLE =
  'Incident management for your application, testing a very long title to see how this behaves with a longer title';

const actions = [{ label: 'Submit' }];
const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const demo = panelState(onRequestClose);

<template>
  <div class="side-panel-story__viewport">
    <Header aria-label="IBM Cloud Pak">
      <HeaderName @href="#">Cloud Pak</HeaderName>
    </Header>
    <div class="side-panel-story__story-content">

      <Button {{captureLauncher demo.state}} {{on "click" demo.toggle}}>
        {{if demo.state.open "Close panel" "Open panel"}}
      </Button>
      <SidePanel
        @open={{demo.state.open}}
        @onRequestClose={{demo.close}}
        @launcherButtonRef={{demo.state.launcher}}
        @title={{TITLE}}
        @subtitle={{SUBTITLE}}
        @size="md"
        @placement="right"
        @selectorPrimaryFocus="#side-panel-story-text-input-a"
        @actions={{withHandlers actions onAction}}
      >
        <Body />
      </SidePanel>

    </div>
  </div>
</template>

// app/fixtures/side-panel.gts
import { trackedObject } from '@ember/reactive/collections';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import {
  DataTable,
  MultiSelect,
  TableBody,
  TableHead,
  TableRow,
  TextArea,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { SidePanelAction } from 'carbon-components-ember/components/side-panel';

// The story's actions plus a handler, so the Actions panel logs them.
export function withHandlers(
  actions: SidePanelAction[] | undefined,
  onAction: (label: string) => void,
): SidePanelAction[] {
  return (actions ?? []).map((action) => ({
    ...action,
    onClick: () => onAction(action.label),
  }));
}

// Keeps the element a panel returns focus to.
export const captureLauncher = modifier(
  (element: HTMLElement, [state]: [{ launcher: HTMLElement | null }]) => {
    state.launcher = element;
  },
);

const HEADERS = [
  { key: 'first', header: 'Column header' },
  { key: 'second', header: 'Column header' },
];

const ROWS = ['a', 'b', 'c', 'd', 'e', 'f'].map((id) => ({
  id,
  first: `Cell text ${id}`,
  second: `Cell text ${id}`,
}));

const ITEMS = [{ id: 'all', text: 'Multiselect A' }];

const itemText = (item: { text: string }) => item.text;
```

### With static title

```gts
// As in an example above: panelState, Table, Notes, Body.

import {
  Button,
  Header,
  HeaderName,
  SidePanel,
} from 'carbon-components-ember/components';
import {
  Body,
  captureLauncher,
  panelState,
  withHandlers,
} from '../fixtures/side-panel.gts';

const SUBTITLE =
  'This is some text that would talk about how you could investigate incident management within this side panel.';

const TITLE =
  'Incident management for your application, testing a very long title to see how this behaves with a longer title';

const actions = [{ label: 'Submit' }];
const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const demo = panelState(onRequestClose);

<template>
  <div class="side-panel-story__viewport">
    <Header aria-label="IBM Cloud Pak">
      <HeaderName @href="#">Cloud Pak</HeaderName>
    </Header>
    <div class="side-panel-story__story-content">

      <Button {{captureLauncher demo.state}} {{on "click" demo.toggle}}>
        {{if demo.state.open "Close panel" "Open panel"}}
      </Button>
      <SidePanel
        @open={{demo.state.open}}
        @onRequestClose={{demo.close}}
        @launcherButtonRef={{demo.state.launcher}}
        @title={{TITLE}}
        @subtitle={{SUBTITLE}}
        @size="md"
        @placement="right"
        @animateTitle={{false}}
        @includeOverlay={{true}}
        @actions={{withHandlers actions onAction}}
      >
        <Body />
      </SidePanel>

    </div>
  </div>
</template>

// app/fixtures/side-panel.gts
import { trackedObject } from '@ember/reactive/collections';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import {
  DataTable,
  MultiSelect,
  TableBody,
  TableHead,
  TableRow,
  TextArea,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { SidePanelAction } from 'carbon-components-ember/components/side-panel';

// The story's actions plus a handler, so the Actions panel logs them.
export function withHandlers(
  actions: SidePanelAction[] | undefined,
  onAction: (label: string) => void,
): SidePanelAction[] {
  return (actions ?? []).map((action) => ({
    ...action,
    onClick: () => onAction(action.label),
  }));
}

// Keeps the element a panel returns focus to.
export const captureLauncher = modifier(
  (element: HTMLElement, [state]: [{ launcher: HTMLElement | null }]) => {
    state.launcher = element;
  },
);

const HEADERS = [
  { key: 'first', header: 'Column header' },
  { key: 'second', header: 'Column header' },
];

const ROWS = ['a', 'b', 'c', 'd', 'e', 'f'].map((id) => ({
  id,
  first: `Cell text ${id}`,
  second: `Cell text ${id}`,
}));

const ITEMS = [{ id: 'all', text: 'Multiselect A' }];

const itemText = (item: { text: string }) => item.text;
```

### Without title

```gts
// As in an example above: panelState, Table, Notes, Body.

import {
  Button,
  Header,
  HeaderName,
  SidePanel,
} from 'carbon-components-ember/components';
import {
  Body,
  captureLauncher,
  panelState,
  withHandlers,
} from '../fixtures/side-panel.gts';

const actions = [{ label: 'Submit' }];
const onAction = (...values: unknown[]) => console.log('onAction', ...values);
const onRequestClose = (...values: unknown[]) =>
  console.log('onRequestClose', ...values);

const demo = panelState(onRequestClose);

<template>
  <div class="side-panel-story__viewport">
    <Header aria-label="IBM Cloud Pak">
      <HeaderName @href="#">Cloud Pak</HeaderName>
    </Header>
    <div class="side-panel-story__story-content">

      <Button {{captureLauncher demo.state}} {{on "click" demo.toggle}}>
        {{if demo.state.open "Close panel" "Open panel"}}
      </Button>
      <SidePanel
        @open={{demo.state.open}}
        @onRequestClose={{demo.close}}
        @launcherButtonRef={{demo.state.launcher}}
        @size="md"
        @placement="right"
        @includeOverlay={{true}}
        @actions={{withHandlers actions onAction}}
        aria-label="SidePanel without title"
      >
        <Body />
      </SidePanel>

    </div>
  </div>
</template>

// app/fixtures/side-panel.gts
import { trackedObject } from '@ember/reactive/collections';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import {
  DataTable,
  MultiSelect,
  TableBody,
  TableHead,
  TableRow,
  TextArea,
  TextInput,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type { SidePanelAction } from 'carbon-components-ember/components/side-panel';

// The story's actions plus a handler, so the Actions panel logs them.
export function withHandlers(
  actions: SidePanelAction[] | undefined,
  onAction: (label: string) => void,
): SidePanelAction[] {
  return (actions ?? []).map((action) => ({
    ...action,
    onClick: () => onAction(action.label),
  }));
}

// Keeps the element a panel returns focus to.
export const captureLauncher = modifier(
  (element: HTMLElement, [state]: [{ launcher: HTMLElement | null }]) => {
    state.launcher = element;
  },
);

const HEADERS = [
  { key: 'first', header: 'Column header' },
  { key: 'second', header: 'Column header' },
];

const ROWS = ['a', 'b', 'c', 'd', 'e', 'f'].map((id) => ({
  id,
  first: `Cell text ${id}`,
  second: `Cell text ${id}`,
}));

const ITEMS = [{ id: 'all', text: 'Multiselect A' }];

const itemText = (item: { text: string }) => item.text;
```
