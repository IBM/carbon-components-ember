# Workspace shell/Footer

The footer section of a `WorkspaceShell`: a row of action buttons that reorders (ghost/tertiary actions lead, primary trails) and stacks vertically once the shell narrows below 671px.

```js
import { WorkspaceShellFooter } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@actions` | `WorkspaceShellFooterAction[]` |  | The footer's buttons, ordered by `kind`. Each has a `label` and optionally an `id`, `kind`, `icon`, `disabled` and `payload`. |
| `@onClick` | `(action: WorkspaceShellFooterAction) => void` |  | Called with the action when its button is clicked. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import {
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellFooter,
} from 'carbon-components-ember/ai-chat';

import type {
  WorkspaceShellFooterAction,
  WorkspaceShellFooterSignature,
} from 'carbon-components-ember/components/ai-chat/workspace-shell-footer';

const payload = { test: 'value' };

const FOOTER_ACTION_LIST = {
  'Two buttons': [
    { id: 'secondary', label: 'Secondary', kind: 'secondary', payload },
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
  ],
  'Three buttons with one ghost': [
    { id: 'secondary', label: 'Secondary', kind: 'secondary', payload },
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
    { id: 'ghost', label: 'Ghost', kind: 'ghost', payload },
  ],
  'With disabled button': [
    {
      id: 'secondary',
      label: 'Secondary',
      kind: 'secondary',
      disabled: true,
      payload,
    },
    {
      id: 'primary',
      label: 'Primary',
      kind: 'primary',
      disabled: true,
      payload,
    },
  ],
  'Danger actions': [
    { id: 'secondary', label: 'Cancel', kind: 'secondary', payload },
    { id: 'danger', label: 'Delete', kind: 'danger', payload },
  ],
} satisfies Record<string, WorkspaceShellFooterAction[]>;

const BODY_TEXT =
  'This is sample content to demonstrate the footer positioning. The footer will be pushed to the bottom of the workspace shell. Shrink the workspace width below 671px to see the footer buttons stack vertically with primary actions appearing first.';

type ActionPreset = keyof typeof FOOTER_ACTION_LIST;

type StoryArgs = WorkspaceShellFooterSignature['Args'] & {
  actionPreset?: ActionPreset;
};

const actionsFor = (args: StoryArgs) =>
  args.actions ??
  (args.actionPreset ? FOOTER_ACTION_LIST[args.actionPreset] : undefined);

const args: StoryArgs = {
  onClick: (...values: unknown[]) => console.log('onClick', ...values),
  actionPreset: 'Two buttons',
};
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const actions = actionsFor(args);

<template>
  <div class="ai-chat-workspace-shell-footer-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-footer-story__shell">
      <:body>
        <WorkspaceShellBody>
          <p>{{BODY_TEXT}}</p>
        </WorkspaceShellBody>
      </:body>
      <:footer>
        <WorkspaceShellFooter @actions={{actions}} @onClick={{onClick}} />
      </:footer>
    </WorkspaceShell>
  </div>
</template>
```

### Three Buttons

```gts
// As in an example above: FOOTER_ACTION_LIST.

import {
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellFooter,
} from 'carbon-components-ember/ai-chat';

import type {
  WorkspaceShellFooterAction,
  WorkspaceShellFooterSignature,
} from 'carbon-components-ember/components/ai-chat/workspace-shell-footer';

const payload = { test: 'value' };

const BODY_TEXT =
  'This is sample content to demonstrate the footer positioning. The footer will be pushed to the bottom of the workspace shell. Shrink the workspace width below 671px to see the footer buttons stack vertically with primary actions appearing first.';

type ActionPreset = keyof typeof FOOTER_ACTION_LIST;

type StoryArgs = WorkspaceShellFooterSignature['Args'] & {
  actionPreset?: ActionPreset;
};

const actionsFor = (args: StoryArgs) =>
  args.actions ??
  (args.actionPreset ? FOOTER_ACTION_LIST[args.actionPreset] : undefined);

const args: StoryArgs = {
  onClick: (...values: unknown[]) => console.log('onClick', ...values),
  actionPreset: 'Three buttons with one ghost',
};
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const actions = actionsFor(args);

<template>
  <div class="ai-chat-workspace-shell-footer-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-footer-story__shell">
      <:body>
        <WorkspaceShellBody>
          <p>{{BODY_TEXT}}</p>
        </WorkspaceShellBody>
      </:body>
      <:footer>
        <WorkspaceShellFooter @actions={{actions}} @onClick={{onClick}} />
      </:footer>
    </WorkspaceShell>
  </div>
</template>
```

### With Disabled

```gts
// As in an example above: FOOTER_ACTION_LIST.

import {
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellFooter,
} from 'carbon-components-ember/ai-chat';

import type {
  WorkspaceShellFooterAction,
  WorkspaceShellFooterSignature,
} from 'carbon-components-ember/components/ai-chat/workspace-shell-footer';

const payload = { test: 'value' };

const BODY_TEXT =
  'This is sample content to demonstrate the footer positioning. The footer will be pushed to the bottom of the workspace shell. Shrink the workspace width below 671px to see the footer buttons stack vertically with primary actions appearing first.';

type ActionPreset = keyof typeof FOOTER_ACTION_LIST;

type StoryArgs = WorkspaceShellFooterSignature['Args'] & {
  actionPreset?: ActionPreset;
};

const actionsFor = (args: StoryArgs) =>
  args.actions ??
  (args.actionPreset ? FOOTER_ACTION_LIST[args.actionPreset] : undefined);

const args: StoryArgs = {
  onClick: (...values: unknown[]) => console.log('onClick', ...values),
  actionPreset: 'With disabled button',
};
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const actions = actionsFor(args);

<template>
  <div class="ai-chat-workspace-shell-footer-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-footer-story__shell">
      <:body>
        <WorkspaceShellBody>
          <p>{{BODY_TEXT}}</p>
        </WorkspaceShellBody>
      </:body>
      <:footer>
        <WorkspaceShellFooter @actions={{actions}} @onClick={{onClick}} />
      </:footer>
    </WorkspaceShell>
  </div>
</template>
```

### Danger Actions

```gts
// As in an example above: FOOTER_ACTION_LIST.

import {
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellFooter,
} from 'carbon-components-ember/ai-chat';

import type {
  WorkspaceShellFooterAction,
  WorkspaceShellFooterSignature,
} from 'carbon-components-ember/components/ai-chat/workspace-shell-footer';

const payload = { test: 'value' };

const BODY_TEXT =
  'This is sample content to demonstrate the footer positioning. The footer will be pushed to the bottom of the workspace shell. Shrink the workspace width below 671px to see the footer buttons stack vertically with primary actions appearing first.';

type ActionPreset = keyof typeof FOOTER_ACTION_LIST;

type StoryArgs = WorkspaceShellFooterSignature['Args'] & {
  actionPreset?: ActionPreset;
};

const actionsFor = (args: StoryArgs) =>
  args.actions ??
  (args.actionPreset ? FOOTER_ACTION_LIST[args.actionPreset] : undefined);

const args: StoryArgs = {
  onClick: (...values: unknown[]) => console.log('onClick', ...values),
  actionPreset: 'Danger actions',
};
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const actions = actionsFor(args);

<template>
  <div class="ai-chat-workspace-shell-footer-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-footer-story__shell">
      <:body>
        <WorkspaceShellBody>
          <p>{{BODY_TEXT}}</p>
        </WorkspaceShellBody>
      </:body>
      <:footer>
        <WorkspaceShellFooter @actions={{actions}} @onClick={{onClick}} />
      </:footer>
    </WorkspaceShell>
  </div>
</template>
```

### Standalone

```gts
import { trackedObject } from '@ember/reactive/collections';
import { WorkspaceShellFooter } from 'carbon-components-ember/ai-chat';

import type { WorkspaceShellFooterAction } from 'carbon-components-ember/components/ai-chat/workspace-shell-footer';

const args = {
  actions: [
    { label: 'Cancel', kind: 'ghost' },
    { label: 'Confirm', kind: 'primary' },
  ],
};
const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const state = trackedObject({ last: '(none yet)' });

const handleAction = (footerAction: WorkspaceShellFooterAction) => {
  state.last = footerAction.label;
  onClick?.(footerAction);
};

<template>
  <div class="ai-chat-workspace-shell-footer-story__preview">
    <WorkspaceShellFooter @actions={{args.actions}} @onClick={{handleAction}} />
  </div>
  <p>last action: <output>{{state.last}}</output></p>
</template>
```
