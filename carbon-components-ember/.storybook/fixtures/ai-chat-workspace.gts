import Button from '../../src/components/button.gts';
import CodeSnippet from '../../src/components/ai-chat/code-snippet.gts';
import TableBody from '../../src/components/table/table-body.gts';
import TableCell from '../../src/components/table/table-cell.gts';
import TableContainer from '../../src/components/table/table-container.gts';
import TableHead from '../../src/components/table/table-head.gts';
import TableHeader from '../../src/components/table/table-header.gts';
import TableRow from '../../src/components/table/table-row.gts';
import TableToolbar from '../../src/components/table/table-toolbar.gts';
import TableToolbarContent from '../../src/components/table/table-toolbar-content.gts';
import TableToolbarSearch from '../../src/components/table/table-toolbar-search.gts';

import type { TOC } from '@ember/component/template-only';

// Upstream's code-snippet/__stories__/sample-code.js.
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

// The "long" body of upstream's workspace shell stories.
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
