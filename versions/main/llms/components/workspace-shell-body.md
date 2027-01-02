# Workspace shell/Body

The main, scrollable content area of a `WorkspaceShell`. The content automatically scrolls if it exceeds the available height.

```js
import { WorkspaceShellBody } from 'carbon-components-ember/ai-chat';
```

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import {
  WorkspaceShell,
  WorkspaceShellBody,
} from 'carbon-components-ember/ai-chat';

const SHORT_TEXT =
  'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco.';

<template>
  <div class="ai-chat-workspace-shell-body-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-body-story__shell">
      <:body>
        <WorkspaceShellBody>{{SHORT_TEXT}}</WorkspaceShellBody>
      </:body>
    </WorkspaceShell>
  </div>
</template>
```

### Long Content

```gts
import {
  WorkspaceShell,
  WorkspaceShellBody,
} from 'carbon-components-ember/ai-chat';
import { LongWorkspaceContent } from '../fixtures/ai-chat-workspace.gts';

<template>
  <div class="ai-chat-workspace-shell-body-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-body-story__shell">
      <:body>
        <WorkspaceShellBody>
          <LongWorkspaceContent />
        </WorkspaceShellBody>
      </:body>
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

### With Custom Content

```gts
import {
  WorkspaceShell,
  WorkspaceShellBody,
} from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-workspace-shell-body-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-body-story__shell">
      <:body>
        <WorkspaceShellBody>
          <div>
            <h3 class="ai-chat-workspace-shell-body-story__spaced">Custom
              Content Example</h3>
            <p class="ai-chat-workspace-shell-body-story__spaced">
              This body can contain any custom HTML or components. The content
              will automatically scroll if it exceeds the available height.
            </p>
            <div class="ai-chat-workspace-shell-body-story__grid">
              <div class="ai-chat-workspace-shell-body-story__card">
                <h4 class="ai-chat-workspace-shell-body-story__card-title">Card
                  1</h4>
                <p>Custom card content</p>
              </div>
              <div class="ai-chat-workspace-shell-body-story__card">
                <h4 class="ai-chat-workspace-shell-body-story__card-title">Card
                  2</h4>
                <p>Custom card content</p>
              </div>
              <div class="ai-chat-workspace-shell-body-story__card">
                <h4 class="ai-chat-workspace-shell-body-story__card-title">Card
                  3</h4>
                <p>Custom card content</p>
              </div>
            </div>
          </div>
        </WorkspaceShellBody>
      </:body>
    </WorkspaceShell>
  </div>
</template>
```

### Empty State

```gts
import {
  WorkspaceShell,
  WorkspaceShellBody,
} from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-workspace-shell-body-story__host">
    <WorkspaceShell class="ai-chat-workspace-shell-body-story__shell">
      <:body>
        <WorkspaceShellBody>
          <div class="ai-chat-workspace-shell-body-story__empty-state">
            <h3 class="ai-chat-workspace-shell-body-story__spaced">No content
              available</h3>
            <p class="ai-chat-workspace-shell-body-story__empty-text">
              This workspace is empty. Add content to get started.
            </p>
          </div>
        </WorkspaceShellBody>
      </:body>
    </WorkspaceShell>
  </div>
</template>
```

### Standalone

```gts
import { WorkspaceShellBody } from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-workspace-shell-body-story__preview">
    <WorkspaceShellBody>
      <p>Workspace body content goes here.</p>
    </WorkspaceShellBody>
  </div>
</template>
```
