# Code snippet

`CodeSnippet` is a CodeMirror 6 powered code display/editor: syntax
highlighting, line folding, and a collapse/expand affordance for long
snippets. Exported from `carbon-components-ember/ai-chat`, next to Carbon's
own `CodeSnippet` in `carbon-components-ember/components`. `@code` is the sole content
source — pass a plain string (update it however you like, e.g. token by
token while streaming a response) and the editor stays in sync via a
throttled diff, not a full reset, so scroll position and selection survive.

CodeMirror itself, and each individual language grammar, is dynamically
imported the first time a snippet actually renders — a page with no
`CodeSnippet` on it never downloads any of this.

```js
import { CodeSnippet } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@code` | `string` |  | The code to display/edit. The sole content source - see the class doc. Setting the value it already has leaves what was typed in an editable one. |
| `@language` | `string` |  | Language used for syntax highlighting (an exact `@codemirror/language-data` name, or a common alias/extension - see `-code-snippet/language-utils.ts`). |
| `@editable` | `boolean` | `false` | Whether the snippet is an editable surface rather than a read-only display. |
| `@highlight` | `boolean` | `false` | Enables syntax highlighting (language detection/label-locking still runs either way). |
| `@defaultLanguage` | `string` | `'javascript'` | Fallback language used for empty editable content when nothing else resolves one. |
| `@detectLanguage` | `boolean` | `false` | Show the detected language label in the header. When `false` (the default), only an explicit `@language` renders a label. |
| `@disabled` | `boolean` | `false` | `true` to disable the editor, so its content can't be edited, and its show more button. |
| `@hideCopyButton` | `boolean` | `false` | `true` to hide the copy button. |
| `@hideHeader` | `boolean` | `false` | `true` to hide the header with the language label and toolbar. |
| `@hideLineNumbers` | `boolean` | `false` | `true` to hide the line numbers. |
| `@hideFold` | `boolean` | `false` | Hides the fold gutter, removing the ability to collapse/expand code blocks (drops the fold keymap too). |
| `@maxCollapsedNumberOfRows` | `number` | `15` | Max rows shown when collapsed. `0` (with `@maxExpandedNumberOfRows` also `0`) enables fill-container mode; `Infinity` grows with content instead of scrolling. |
| `@maxExpandedNumberOfRows` | `number` | `0` | Max rows shown when expanded (`0` = unlimited). |
| `@minCollapsedNumberOfRows` | `number` | `3` | Min rows shown when collapsed. |
| `@minExpandedNumberOfRows` | `number` | `16` | Min rows shown when expanded. |
| `@showLessText` | `string` | `'Show less'` | Text of the button that collapses the snippet. |
| `@showMoreText` | `string` | `'Show more'` | Text of the button that expands the snippet. |
| `@copyButtonTooltipContent` | `string` | `'Copy to clipboard'` | The copy button's tooltip. |
| `@feedback` | `string` | `'Copied!'` | Feedback text shown after copying. |
| `@feedbackTimeout` | `number` | `2000` | How long the feedback stays, in milliseconds. |
| `@foldCollapseLabel` | `string` | `'Collapse code block'` | Label of a fold gutter marker that collapses a block. |
| `@foldExpandLabel` | `string` | `'Expand code block'` | Label of a fold gutter marker that expands a block. |
| `@ariaLabelEditable` | `string` | `'Code editor'` | Aria-label for the editable surface. `{language}` is replaced with the detected/declared language once locked in. |
| `@ariaLabelReadOnly` | `string` | `'Code snippet'` | Aria-label for the read-only surface. `{language}` is replaced with the detected/declared language once locked in. |
| `@getLineCountText` | `(info: { count: number; }) => string` |  | Formats the line-count label. Defaults to `${count} lines`. |
| `@actions` | `ToolbarAction[]` |  | Extra toolbar actions, rendered after the copy button (unless `@hideCopyButton`). |
| `@overflow` | `boolean` | `false` | Enables responsive overflow on the toolbar - see `Toolbar`'s own `@overflow`. |
| `@onChange` | `(content: string) => void` |  | Fires with the new content on every edit. Only meaningful with `@editable={{true}}` - a read-only snippet never changes its own doc. |

## Blocks

- `<:fixedActions>`: Header actions that always stay visible, after the others.
- `<:decorator>`: An AI label, before the header's actions.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Card, CodeSnippet } from 'carbon-components-ember/ai-chat';
import { multilineCode } from '../fixtures/ai-chat-workspace.gts';

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <Card @isFlush={{true}}>
    <:body>
      <CodeSnippet
        data-rounded
        @code={{multilineCode}}
        @editable={{false}}
        @highlight={{false}}
        @disabled={{false}}
        @hideCopyButton={{false}}
        @hideLineNumbers={{false}}
        @hideFold={{false}}
        @maxCollapsedNumberOfRows={{15}}
        @showMoreText="Show more"
        @showLessText="Show less"
        @onChange={{onChange}}
      />
    </:body>
  </Card>
</template>

// app/fixtures/ai-chat-workspace.gts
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
```

### Streaming

```gts
// As in an example above: app/fixtures/ai-chat-workspace.gts.

import { registerDestructor } from '@ember/destroyable';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { Card, CodeSnippet } from 'carbon-components-ember/ai-chat';
import { multilineCode } from '../fixtures/ai-chat-workspace.gts';

import type Owner from '@ember/owner';

/** Streams `multilineCode` into `@code` one character every 20ms. */
class StreamedCode extends Component<{
  Blocks: { default: [code: string, restart: () => void] };
}> {
  @tracked code = '';
  interval?: ReturnType<typeof setInterval>;

  constructor(owner: Owner, args: object) {
    super(owner, args);
    this.restart();
    registerDestructor(this, () => clearInterval(this.interval));
  }

  restart = () => {
    clearInterval(this.interval);
    let index = 0;

    this.code = '';
    this.interval = setInterval(() => {
      if (index < multilineCode.length) {
        this.code += multilineCode[index];
        index++;
      } else {
        clearInterval(this.interval);
      }
    }, 20);
  };

  <template>{{yield this.code this.restart}}</template>
}

<template>
  <StreamedCode as |code restart|>
    <button
      type="button"
      class="cds--btn cds--btn--secondary cds--btn--sm ai-chat-code-snippet-story__restart"
      {{on "click" restart}}
    >Restart Streaming</button>
    <Card @isFlush={{true}}>
      <:body>
        <CodeSnippet
          data-rounded
          @code={{code}}
          @editable={{false}}
          @highlight={{true}}
          @disabled={{false}}
          @hideCopyButton={{false}}
        />
      </:body>
    </Card>
  </StreamedCode>
</template>
```

### With Header Slots Filled

```gts
// As in an example above: app/fixtures/ai-chat-workspace.gts.

import { Card, CodeSnippet } from 'carbon-components-ember/ai-chat';
import { AILabel, Button } from 'carbon-components-ember/components';
import Download from 'carbon-components-ember/components/icons/download';
import Share from 'carbon-components-ember/components/icons/share';
import { multilineCode } from '../fixtures/ai-chat-workspace.gts';

import type { ToolbarAction } from 'carbon-components-ember/components/ai-chat/toolbar';

const HEADER_ACTIONS: ToolbarAction[] = [
  { text: 'Download', icon: Download },
  { text: 'Share', icon: Share },
];

const onFixedAction = (...values: unknown[]) =>
  console.log('onFixedAction', ...values);

<template>
  <Card @isFlush={{true}}>
    <:body>
      <CodeSnippet
        data-rounded
        @code={{multilineCode}}
        @editable={{false}}
        @highlight={{true}}
        @disabled={{false}}
        @hideCopyButton={{false}}
        @maxCollapsedNumberOfRows={{15}}
        @actions={{HEADER_ACTIONS}}
        @overflow={{true}}
      >
        <:decorator>
          <AILabel @size="2xs" @align="bottom" as |label|>
            <label.Content>
              This code was generated by IBM watsonx AI. Review carefully before
              use.
            </label.Content>
          </AILabel>
        </:decorator>
        <:fixedActions>
          <Button @size="sm" {{on "click" onFixedAction}}>Button</Button>
        </:fixedActions>
      </CodeSnippet>
    </:body>
  </Card>
</template>
```

### Full Height Mode

```gts
import { CodeSnippet } from 'carbon-components-ember/ai-chat';

const sqlCode = `-- Order Analytics Report
-- Analyzes purchasing patterns and outstanding orders

WITH customer_orders AS (
  SELECT
    c.customer_id,
    c.customer_name,
    c.email,
    c.region,
    COUNT(DISTINCT o.order_id) as total_orders,
    SUM(o.total_amount) as total_spent,
    AVG(o.total_amount) as avg_order_value,
    MAX(o.order_date) as last_order_date
  FROM customers c
  LEFT JOIN orders o ON c.customer_id = o.customer_id
  WHERE o.order_status IN ('pending', 'processing', 'shipped')
    AND o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 90 DAY)
  GROUP BY c.customer_id, c.customer_name, c.email, c.region
),
product_performance AS (
  SELECT
    p.product_id,
    p.product_name,
    p.category,
    COUNT(DISTINCT oi.order_id) as times_ordered,
    SUM(oi.quantity) as total_quantity_sold,
    SUM(oi.quantity * oi.unit_price) as total_revenue,
    AVG(oi.unit_price) as avg_selling_price
  FROM products p
  INNER JOIN order_items oi ON p.product_id = oi.product_id
  INNER JOIN orders o ON oi.order_id = o.order_id
  WHERE o.order_status != 'cancelled'
    AND o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 90 DAY)
  GROUP BY p.product_id, p.product_name, p.category
),
inventory_status AS (
  SELECT
    i.product_id,
    i.warehouse_location,
    i.quantity_on_hand,
    i.reorder_level,
    i.reorder_quantity,
    CASE
      WHEN i.quantity_on_hand <= i.reorder_level THEN 'Low Stock'
      WHEN i.quantity_on_hand <= (i.reorder_level * 1.5) THEN 'Medium Stock'
      ELSE 'Adequate Stock'
    END as stock_status
  FROM inventory i
)

SELECT
  co.customer_name,
  co.email,
  co.region,
  co.total_orders,
  co.total_spent,
  co.avg_order_value,
  co.last_order_date,
  pp.product_name,
  pp.category,
  pp.times_ordered,
  pp.total_quantity_sold,
  pp.total_revenue,
  ist.warehouse_location,
  ist.quantity_on_hand,
  ist.stock_status
FROM customer_orders co
CROSS JOIN product_performance pp
LEFT JOIN inventory_status ist ON pp.product_id = ist.product_id
WHERE co.total_orders > 0
  AND pp.total_revenue > 1000
ORDER BY co.total_spent DESC, pp.total_revenue DESC
LIMIT 100;`;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <div class="ai-chat-code-snippet-story__full-height">
    <h3 class="ai-chat-code-snippet-story__intro">SQL Editor (Full-Height Mode)</h3>
    <p class="ai-chat-code-snippet-story__intro">
      When both max-collapsed-number-of-rows and max-expanded-number-of-rows are
      set to 0, the component fills its container's height with a scrollbar.
      Perfect for edit mode scenarios.
    </p>
    <div class="ai-chat-code-snippet-story__editor">
      <CodeSnippet
        @code={{sqlCode}}
        @language="sql"
        @editable={{true}}
        @highlight={{true}}
        @disabled={{false}}
        @hideCopyButton={{false}}
        @hideLineNumbers={{false}}
        @hideFold={{false}}
        @maxCollapsedNumberOfRows={{0}}
        @maxExpandedNumberOfRows={{0}}
        @showMoreText="Show more"
        @showLessText="Show less"
        @onChange={{onChange}}
      />
    </div>
  </div>
</template>
```

### Language Detection

The docs-app introductory demo: a highlighted JavaScript snippet.

```gts
import { CodeSnippet } from 'carbon-components-ember/ai-chat';

const SAMPLE = `function greet(name) {
  const message = \`Hello, \${name}!\`;
  console.log(message);
  return message;
}
`;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <CodeSnippet
    @code={{SAMPLE}}
    @language="javascript"
    @editable={{false}}
    @highlight={{true}}
    @disabled={{false}}
    @hideCopyButton={{false}}
    @hideLineNumbers={{false}}
    @hideFold={{false}}
    @maxCollapsedNumberOfRows={{15}}
    @showMoreText="Show more"
    @showLessText="Show less"
    @onChange={{onChange}}
  />
</template>
```

### Editable

Setting `@editable={{true}}` turns the snippet into a live editor.
`@onChange` fires with the new content on every edit, and language
detection re-runs as you type when no explicit `@language` is set.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { CodeSnippet } from 'carbon-components-ember/ai-chat';

const args = {
  onChange: (...values: unknown[]) => console.log('onChange', ...values),
};

const state = trackedObject({
  code: 'def greet(name):\n    print(f"Hello, {name}!")\n',
});

const onChange = (value: string) => {
  state.code = value;
  args.onChange?.(value);
};

<template>
  <CodeSnippet
    @code={{state.code}}
    @editable={{true}}
    @highlight={{true}}
    @detectLanguage={{true}}
    @onChange={{onChange}}
  />
</template>
```

### Collapsing Long Snippets

`@maxCollapsedNumberOfRows` (default `15`) caps the collapsed height; once
content exceeds it a "Show more"/"Show less" control appears.
`@maxCollapsedNumberOfRows={{0}}` together with `@maxExpandedNumberOfRows={{0}}`
switches to fill-container mode instead (see **Full Height Mode**), where the
snippet fills its host's height with its own scrollbar and no expand
affordance.

```gts
import { CodeSnippet } from 'carbon-components-ember/ai-chat';

const MANY_LINES = Array.from(
  { length: 40 },
  (_, i) => `line ${i + 1} = ${i};`,
).join('\n');

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <CodeSnippet
    @code={{MANY_LINES}}
    @language="javascript"
    @editable={{false}}
    @highlight={{true}}
    @disabled={{false}}
    @hideCopyButton={{false}}
    @hideLineNumbers={{false}}
    @hideFold={{false}}
    @maxCollapsedNumberOfRows={{6}}
    @showMoreText="Show more"
    @showLessText="Show less"
    @onChange={{onChange}}
  />
</template>
```

### Diff Language

The `diff` language additionally colors inserted/deleted lines.

```gts
import { CodeSnippet } from 'carbon-components-ember/ai-chat';

const DIFF = `--- a/greet.js
+++ b/greet.js
@@ -1,3 +1,3 @@
 function greet(name) {
-  console.log('Hi ' + name);
+  console.log(\`Hello, \${name}!\`);
 }
`;

const onChange = (...values: unknown[]) => console.log('onChange', ...values);

<template>
  <CodeSnippet
    @code={{DIFF}}
    @language="diff"
    @editable={{false}}
    @highlight={{true}}
    @disabled={{false}}
    @hideCopyButton={{false}}
    @hideLineNumbers={{false}}
    @hideFold={{false}}
    @maxCollapsedNumberOfRows={{15}}
    @showMoreText="Show more"
    @showLessText="Show less"
    @onChange={{onChange}}
  />
</template>
```
