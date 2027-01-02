# Workspace shell

`WorkspaceShell` is the outer AI Chat "workspace" surface: a vertical stack of an optional toolbar, notification area, header, scrollable body and footer. See also `WorkspaceShellHeader`, `WorkspaceShellBody` and `WorkspaceShellFooter`.

The `header` block yields a `WorkspaceShellHeader` pre-bound with `@collapsible` - use it instead of importing `WorkspaceShellHeader` directly to get `@autoCollapsibleHeader`'s automatic behavior.

```js
import { WorkspaceShell } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@autoCollapsibleHeader` | `boolean` | `false` | Enables automatic header collapsible behavior: the header yielded to the `header` block becomes collapsible whenever the body would otherwise have less room than the header itself takes up. |

## Blocks

- `<:toolbar>`
- `<:notification>`
- `<:header>`: Yields a `WorkspaceShellHeader` pre-bound with `@collapsible` driven by `@autoCollapsibleHeader` - use this instead of importing `WorkspaceShellHeader` directly to get the automatic behavior (same `WithBoundArgs` pattern `Layer` uses for its own ambient context).
  - yields `WorkspaceShellHeader` (component)
- `<:body>`
- `<:footer>`

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import {
  Toolbar,
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellFooter,
} from 'carbon-components-ember/ai-chat';
import {
  AILabel,
  Button,
  InlineNotification,
  Tag,
} from 'carbon-components-ember/components';
import Close from 'carbon-components-ember/components/icons/close';
import Download from 'carbon-components-ember/components/icons/download';
import Edit from 'carbon-components-ember/components/icons/edit';
import Launch from 'carbon-components-ember/components/icons/launch';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import Share from 'carbon-components-ember/components/icons/share';
import Version from 'carbon-components-ember/components/icons/version';

import type { ToolbarAction } from 'carbon-components-ember/components/ai-chat/toolbar';
import type { WorkspaceShellFooterAction } from 'carbon-components-ember/components/ai-chat/workspace-shell-footer';

type ToolbarPreset = 'Advanced list' | 'Basic list' | 'Close only' | 'None';

const TOOLBAR_ACTION_LISTS: Record<ToolbarPreset, ToolbarAction[]> = {
  'Advanced list': [
    { text: 'Version', icon: Version, size: 'md' },
    { text: 'Download', icon: Download, size: 'md' },
    { text: 'Share', icon: Share, size: 'md' },
    { text: 'Launch', icon: Launch, size: 'md' },
    { text: 'Maximize', icon: Maximize, size: 'md' },
    { text: 'Close', fixed: true, icon: Close, size: 'md' },
  ],
  'Basic list': [
    { text: 'Launch', icon: Launch, size: 'md' },
    { text: 'Maximize', icon: Maximize, size: 'md' },
    { text: 'Close', fixed: true, icon: Close, size: 'md' },
  ],
  'Close only': [{ text: 'Close', fixed: true, icon: Close, size: 'md' }],
  None: [],
};

const payload = { test: 'value' };

const FOOTER_ACTION_LIST = {
  None: undefined,
  'One button': [{ id: 'primary', label: 'Primary', kind: 'primary', payload }],
  'A danger button': [
    { id: 'danger', label: 'Danger', kind: 'danger', payload },
  ],
  'A ghost button': [{ id: 'ghost', label: 'Ghost', kind: 'ghost', payload }],
  'Two buttons': [
    { id: 'secondary', label: 'Secondary', kind: 'secondary', payload },
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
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
  'Two buttons with one ghost': [
    { id: 'ghost', label: 'Ghost', kind: 'ghost', payload },
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
  ],
  'Three buttons': [
    { id: 'secondary', label: 'Secondary', kind: 'secondary', payload },
    { id: 'tertiary', label: 'Tertiary', kind: 'tertiary', payload },
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
  ],
  'Three buttons with one ghost': [
    { id: 'secondary', label: 'Secondary', kind: 'secondary', payload },
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
    { id: 'ghost', label: 'Ghost', kind: 'ghost', payload },
  ],
  'Three buttons with one danger': [
    { id: 'ghost', label: 'Ghost', kind: 'ghost', payload },
    { id: 'secondary', label: 'Secondary', kind: 'secondary', payload },
    { id: 'danger', label: 'Danger', kind: 'danger', payload },
  ],
} satisfies Record<string, WorkspaceShellFooterAction[] | undefined>;

const onFooterAction = (...values: unknown[]) =>
  console.log('onFooterAction', ...values);
const onToolbarAction = (...values: unknown[]) =>
  console.log('onToolbarAction', ...values);

const toolbarActions = TOOLBAR_ACTION_LISTS['Advanced list'].map((action) => ({
  ...action,
  onClick: () => onToolbarAction(action.text),
}));
const footerActions = FOOTER_ACTION_LIST['Three buttons with one ghost'];

<template>
  <div class="ai-chat-workspace-shell-story__host">
    <WorkspaceShell
      @autoCollapsibleHeader={{false}}
      class="ai-chat-workspace-shell-story__shell"
    >
      <:toolbar>
        <Toolbar
          @titleText="Title"
          @overflow={{true}}
          @actions={{toolbarActions}}
        >
          <:decorator>
            <AILabel @size="2xs" as |label|>
              <label.Content>
                <p class="cds--type-body-compact-01">
                  Lorem ipsum dolor sit amet, di os consectetur adipiscing elit,
                  sed do eiusmod tempor incididunt ut fsil labore et dolore
                  magna aliqua.
                </p>
              </label.Content>
            </AILabel>
          </:decorator>
        </Toolbar>
      </:toolbar>
      <:notification>
        <InlineNotification
          @kind="warning"
          @lowContrast={{true}}
          @hideCloseButton={{true}}
          @title="Title"
          @subtitle="Message"
        />
      </:notification>
      <:header as |Header|>
        <Header @titleText="Title" @subTitleText="Sub title">
          <:headerDescription>
            <div>
              Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
              eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut
              enim ad minim veniam, quis nostrud exercitation ullamco.
            </div>
            <div>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
            </div>
          </:headerDescription>
          <:headerAction>
            <Button @kind="tertiary" @renderIcon={{Edit}}>
              Edit Plan
            </Button>
          </:headerAction>
        </Header>
      </:header>
      <:body>
        <WorkspaceShellBody>
          Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
          eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad
          minim veniam, quis nostrud exercitation ullamco.
        </WorkspaceShellBody>
      </:body>
      <:footer>
        {{#if footerActions}}
          <WorkspaceShellFooter
            @actions={{footerActions}}
            @onClick={{onFooterAction}}
          />
        {{/if}}
      </:footer>
    </WorkspaceShell>
  </div>
</template>
```

### Auto Collapsible Header

With `@autoCollapsibleHeader`, the header yielded to the `header` block collapses into a `<details>` whenever the body would otherwise have less room than the header itself. Upstream's `autoCollapsibleHeader` control on its `Default` story, shown as its own variant here.

```gts
// As in an example above: TOOLBAR_ACTION_LISTS, FOOTER_ACTION_LIST.

import {
  Toolbar,
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellFooter,
} from 'carbon-components-ember/ai-chat';
import {
  AILabel,
  Button,
  InlineNotification,
  Tag,
} from 'carbon-components-ember/components';
import Close from 'carbon-components-ember/components/icons/close';
import Download from 'carbon-components-ember/components/icons/download';
import Edit from 'carbon-components-ember/components/icons/edit';
import Launch from 'carbon-components-ember/components/icons/launch';
import Maximize from 'carbon-components-ember/components/icons/maximize';
import Share from 'carbon-components-ember/components/icons/share';
import Version from 'carbon-components-ember/components/icons/version';
import { LongWorkspaceContent } from '../fixtures/ai-chat-workspace.gts';

import type { ToolbarAction } from 'carbon-components-ember/components/ai-chat/toolbar';
import type { WorkspaceShellFooterAction } from 'carbon-components-ember/components/ai-chat/workspace-shell-footer';

type ToolbarPreset = 'Advanced list' | 'Basic list' | 'Close only' | 'None';

const payload = { test: 'value' };

const onFooterAction = (...values: unknown[]) =>
  console.log('onFooterAction', ...values);
const onToolbarAction = (...values: unknown[]) =>
  console.log('onToolbarAction', ...values);

const toolbarActions = TOOLBAR_ACTION_LISTS['Advanced list'].map((action) => ({
  ...action,
  onClick: () => onToolbarAction(action.text),
}));
const footerActions = FOOTER_ACTION_LIST['Three buttons with one ghost'];

<template>
  <div class="ai-chat-workspace-shell-story__host">
    <WorkspaceShell
      @autoCollapsibleHeader={{true}}
      class="ai-chat-workspace-shell-story__shell"
    >
      <:toolbar>
        <Toolbar
          @titleText="Title"
          @overflow={{true}}
          @actions={{toolbarActions}}
        >
          <:decorator>
            <AILabel @size="2xs" as |label|>
              <label.Content>
                <p class="cds--type-body-compact-01">
                  Lorem ipsum dolor sit amet, di os consectetur adipiscing elit,
                  sed do eiusmod tempor incididunt ut fsil labore et dolore
                  magna aliqua.
                </p>
              </label.Content>
            </AILabel>
          </:decorator>
        </Toolbar>
      </:toolbar>
      <:notification>
        <InlineNotification
          @kind="warning"
          @lowContrast={{true}}
          @hideCloseButton={{true}}
          @title="Title"
          @subtitle="Message"
        />
      </:notification>
      <:header as |Header|>
        <Header @titleText="Title" @subTitleText="Sub title">
          <:headerDescription>
            <div>
              Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
              eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut
              enim ad minim veniam, quis nostrud exercitation ullamco.
            </div>
            <div>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
              <Tag @size="sm" @type="gray">Tag</Tag>
            </div>
          </:headerDescription>
          <:headerAction>
            <Button @kind="tertiary" @renderIcon={{Edit}}>
              Edit Plan
            </Button>
          </:headerAction>
        </Header>
      </:header>
      <:body>
        <WorkspaceShellBody>
          <LongWorkspaceContent />
        </WorkspaceShellBody>
      </:body>
      <:footer>
        {{#if footerActions}}
          <WorkspaceShellFooter
            @actions={{footerActions}}
            @onClick={{onFooterAction}}
          />
        {{/if}}
      </:footer>
    </WorkspaceShell>
  </div>
</template>

// app/fixtures/ai-chat-workspace.gts
import { CodeSnippet } from 'carbon-components-ember/ai-chat';
import {
  Button,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableHeader,
  TableRow,
  TableToolbar,
  TableToolbarContent,
  TableToolbarSearch,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';

export const multilineCode = `/**
 * Carbon highlight showcase: control keywords, types, literals, doc comments, and more.
 * Designers can compare against https://carbondesignsystem.com
 */
import type { PaletteDefinition } from "./tokens";
import { readFile } from "fs/promises";

/**
 * Custom decorator to exercise meta/annotation styling.
 */
function Showcase(): ClassDecorator {
  return (target) => Reflect.defineMetadata?.("showcase", true, target);
}

type Nullable<T> = T | null | undefined;

interface TokenSwatch {
  readonly name: string;
  readonly hex: string;
  emphasis?: "strong" | "emphasis" | "strikethrough";
  notes?: string;
}

enum TokenGroup {
  Keyword = "keyword",
  Variable = "variable",
  String = "string",
  Number = "number",
  Comment = "comment",
}

namespace Guides {
  export const headings = [
    "# Heading One",
    "## Heading Two",
    "### Heading Three",
    "#### Heading Four",
    "##### Heading Five",
    "###### Heading Six",
  ] as const;

  export const markdown = [
    "- Bullet item",
    "1. Ordered item",
    "---",
    "~~Strikethrough~~ remains supported.",
  ];
}

@Showcase()
export class TokenShowcase<T extends TokenSwatch> {
  static readonly version = "1.0.0";
  static readonly palette: Record<TokenGroup, string> = {
    [TokenGroup.Keyword]: "--cds-syntax-keyword",
    [TokenGroup.Variable]: "--cds-syntax-variable",
    [TokenGroup.String]: "--cds-syntax-string",
    [TokenGroup.Number]: "--cds-syntax-number",
    [TokenGroup.Comment]: "--cds-syntax-comment",
  };

  #pattern = /--cds-syntax-[a-z-]+/g;
  #cache = new Map<string, T>();
  private url = new URL("https://carbon.design/components/code-snippet");
  private pending: Nullable<Promise<void>> = null;

  constructor(private readonly theme: PaletteDefinition, private mutable = false) {
    if (mutable && theme.allowOverrides === false) {
      throw new Error("Mutable showcase requires override permission.");
    }
  }

  /* multi-line
     comment demonstrating block syntax */

  async hydrate(path: string): Promise<void> {
    const file = await readFile(path, { encoding: "utf-8" });
    const matches = file.match(this.#pattern) ?? [];
    matches.forEach((token, index) => {
      const swatch = {
        name: token,
        hex: this.theme.tokens[token] ?? "#000000",
        notes: Guides.headings[index % Guides.headings.length],
      } as T;
      this.#cache.set(token, swatch);
    });
  }

  annotate(entry: T): void {
    const local = { ...entry, local: true } as T & { local: boolean };
    this.#cache.set(entry.name, local);
  }

  resolve(name: string): Nullable<T> {
    if (!this.#cache.has(name)) {
      return null;
    }
    const result = this.#cache.get(name) ?? null;
    return result && { ...result };
  }

  renderMarkdown(): string {
    const parts = [...Guides.headings, ...Guides.markdown];
    return parts.join("\\n");
  }

  toJSON(): Record<string, unknown> {
    return {
      url: this.url.href,
      version: TokenShowcase.version,
      mutable: this.mutable,
      tokens: Array.from(this.#cache.keys()),
      palette: TokenShowcase.palette,
    };
  }

  get summary(): string {
    return "Loaded " + this.#cache.size + " tokens for " + this.theme.name +  " " + this.theme.revision;
  }
}

// trailing comment with TODO inside to exercise single-line states
`;

export const ROSTER_HEADERS = [
  { text: 'Name' },
  { text: 'Role' },
  { text: 'Location' },
  { text: 'Status' },
];

export const ROSTER_ROWS = [
  ['Jordan Smith', 'Conversation Designer', 'Austin, TX', 'Active'],
  ['Priya Patel', 'Applied Scientist', 'Bengaluru, IN', 'Active'],
  ['Lee Chen', 'Product Manager', 'Singapore', 'Paused'],
  ['Morgan Reyes', 'Researcher', 'Toronto, CA', 'Active'],
  ['Samira Khan', 'Engineer', 'San Jose, CA', 'Active'],
  ['Alex Kim', 'Designer', 'Seoul, KR', 'Inactive'],
].map((cells) => ({ cells: cells.map((text) => ({ text })) }));

export const LongWorkspaceContent: TOC<object> = <template>
  <div>
    <p>
      Lorem ipsum dolor sit amet, consectetur adipiscing elit. Curabitur et
      velit sed erat faucibus blandit non nec felis. Nulla facilisi.
      Pellentesque nec finibus lectus. Vestibulum vitae sem eget lacus aliquam
      congue vitae ut elit.
    </p>
    <br />
    <CodeSnippet
      @code={{multilineCode}}
      @language="typescript"
      @highlight={{true}}
    />
    <br />
    <p>
      Lorem ipsum dolor sit amet, consectetur adipiscing elit. Curabitur et
      velit sed erat faucibus blandit non nec felis.
    </p>
    <br />
    <TableContainer
      @title="Agent roster"
      @description="Operational view of AI chat team members."
      as |Table|
    >
      <TableToolbar>
        <TableToolbarContent>
          <TableToolbarSearch @persistent={{true}} />
          <Button>Add new</Button>
        </TableToolbarContent>
      </TableToolbar>
      <Table>
        <TableHead>
          <TableRow>
            {{#each ROSTER_HEADERS as |header|}}
              <TableHeader>{{header.text}}</TableHeader>
            {{/each}}
          </TableRow>
        </TableHead>
        <TableBody>
          {{#each ROSTER_ROWS as |row|}}
            <TableRow>
              {{#each row.cells as |cell|}}
                <TableCell>{{cell.text}}</TableCell>
              {{/each}}
            </TableRow>
          {{/each}}
        </TableBody>
      </Table>
    </TableContainer>
    <br />
    <p>
      Fusce egestas sapien id sem luctus, nec hendrerit velit elementum. In in
      justo a nunc accumsan vestibulum. Quisque ut interdum est. Proin id felis
      ac justo blandit dictum. Suspendisse in tellus a risus fermentum volutpat
      vel quis leo. Curabitur varius, libero at pulvinar suscipit, urna nisi
      volutpat felis, sed maximus diam eros non metus.
    </p>
  </div>
</template>;
```

### Order Details

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  Toolbar,
  WorkspaceShell,
  WorkspaceShellBody,
  WorkspaceShellFooter,
} from 'carbon-components-ember/ai-chat';

import type { WorkspaceShellFooterAction } from 'carbon-components-ember/components/ai-chat/workspace-shell-footer';

const onFooterAction = (...values: unknown[]) =>
  console.log('onFooterAction', ...values);

const state = trackedObject({ last: '(none yet)' });

const handleAction = (footerAction: WorkspaceShellFooterAction) => {
  state.last = footerAction.label;
  onFooterAction(footerAction);
};

<template>
  <div class="ai-chat-workspace-shell-story__preview">
    <WorkspaceShell>
      <:toolbar>
        <Toolbar @titleText="Order details" />
      </:toolbar>
      <:header as |Header|>
        <Header @titleText="Order #1234" @subTitleText="Placed 2 days ago" />
      </:header>
      <:body>
        <WorkspaceShellBody>
          <p>Workspace body content goes here.</p>
        </WorkspaceShellBody>
      </:body>
      <:footer>
        <WorkspaceShellFooter
          @actions={{array
            (hash label="Cancel" kind="ghost")
            (hash label="Confirm" kind="primary")
          }}
          @onClick={{handleAction}}
        />
      </:footer>
    </WorkspaceShell>
  </div>
  <p>last footer action: <output>{{state.last}}</output></p>
</template>
```
