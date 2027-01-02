# Markdown

`Markdown` parses `@markdown` with `markdown-it` (CommonMark, plus tables, strikethrough, autolinking, GFM task lists, and `==highlight==` extended syntax) and renders it as sanitized, Carbon-styled HTML. Tables render in AI Chat's `Table`, which sorts, filters, pages and downloads them, and fenced code blocks in its `CodeSnippet`; the `table` and `codeBlock` blocks render them another way.

Unlike upstream's `cds-aichat-markdown`, rendered HTML is **always** run through DOMPurify before being injected, regardless of `@sanitizeHTML` — see the component's class doc for the full reasoning. Set `@removeHTML={{true}}` to strip raw HTML from the source entirely instead of just sanitizing it.

```js
import { Markdown } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@codeSnippetHighlight` | `boolean` | `true` | Highlights the syntax of code blocks. |
| `@codeSnippetShowLessText` | `string` | `'Show less'` | Text of the button that collapses a long code block. |
| `@codeSnippetShowMoreText` | `string` | `'Show more'` | Text of the button that expands a long code block. |
| `@codeSnippetCopyButtonTooltipContent` | `string` | `'Copy code'` | The tooltip of a code block's copy button. |
| `@codeSnippetFeedback` | `string` | `'Copied!'` | Feedback text shown after copying a code block. |
| `@codeSnippetFeedbackTimeout` | `number` | `2000` | How long that feedback stays, in milliseconds. |
| `@codeSnippetGetLineCountText` | `(info: { count: number; }) => string` |  | Formats a code block's line count. Defaults to `${count} lines`. |
| `@codeSnippetAriaLabelReadOnly` | `string` | `'Code snippet'` | Names a code block's content. |
| `@codeSnippetAriaLabelEditable` | `string` | `'Code editor'` | Accepted for parity: a code block in markdown can't be edited. |
| `@tableFilterPlaceholderText` | `string` | `'Filter table...'` | The label and placeholder of a table's filter field. |
| `@tablePreviousPageText` | `string` | `'Previous page'` | Names a table's previous page button. |
| `@tableNextPageText` | `string` | `'Next page'` | Names a table's next page button. |
| `@tableItemsPerPageText` | `string` | `'Items per page:'` | Labels a table's page size select. |
| `@tableDownloadLabelText` | `string` | `'Download table data'` | Names a table's download button. |
| `@tableLocale` | `string` |  | BCP 47 locale a table's columns sort in. Defaults to the app's (`carbon.i18n`), else `en`. |
| `@tableGetPaginationSupplementalText` | `(info: { count: number; }) => string` |  | Formats the text after a table's page select. |
| `@tableGetPaginationStatusText` | `(info: { start: number; end: number; count: number; }) => string` |  | Formats the range of rows a table shows. |
| `@markdown` | `string` |  | Direct markdown source input. Always-controlled, always-authoritative. |
| `@sanitizeHTML` | `boolean` | `false` | Not used: the rendered HTML is always sanitized. Upstream sanitizes it only when `sanitize-html` is set. |
| `@removeHTML` | `boolean` | `false` | Strip all raw HTML from the parsed markdown. |
| `@streaming` | `boolean` | `false` | Renders at most once every 100ms, for text that arrives a piece at a time. |
| `@markdownItPlugins` | `MarkdownItPlugin[]` |  | markdown-it plugins, applied after the built-in ones, each a plugin or a `[plugin, options]` tuple. Their output is sanitized as the rest is. Keep the same array between renders: a new one makes a new markdown-it instance. |
| `@customRenderers` | `MarkdownCustomRenderers` |  | Changes how links, images and task list checkboxes render, as upstream's `customRenderers`. Upstream's `table` and `codeBlock` are the blocks of the same names. `link`, `image` and `getChecked` run while the markdown renders: they mustn't change tracked state, and the markdown renders again when tracked state they read changes. |

## Blocks

- `<:table>`: Renders each table in place of `Table`, as upstream's `customRenderers.table`. It yields the table's cells, and stays rendered while the content streams. `<Default />` renders the table as it would without the block, for the ones to leave as they are.
  - yields `table` (`MarkdownRendererTableArgs`)
  - yields `Default` (component)
- `<:codeBlock>`: Renders each fenced code block in place of `CodeSnippet`, as upstream's `customRenderers.codeBlock`. It yields the code and its language. `<Default />` renders it as it would without the block.
  - yields `codeBlock` (`MarkdownRendererCodeBlockArgs`)
  - yields `Default` (component)

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Markdown } from 'carbon-components-ember/ai-chat';

const comprehensiveMarkdown = `# Markdown Rendering Demo

This component supports ==comprehensive markdown rendering== with extended features. Visit the [Carbon Design System](https://carbondesignsystem.com){{target=_blank rel=noopener}} for more information.

## Text Formatting

The component supports **bold text**, *italic text*, \`inline code\`, ~~strikethrough~~, and ==highlighted text==.

You can combine formatting: ==**bold highlight**== and ==*italic highlight*==.

> This is a blockquote with **bold text** and *emphasis*.
> It can span multiple lines and include other formatting.

## Links
URL like structures will be auto-linked like https://ibm.com or ibm.com.

Also, Markdown links are supported like [Carbon Design System](https://carbondesignsystem.com).

By default links open in a new window, you can make them open in the same window by adding \`{{target=_self}}\` to the URL [Carbon Design System](https://carbondesignsystem.com){{target=_self}}.

## Lists

Unordered lists:
- Item one
- Item two
  - Nested item
  - Another nested item
- Item three

Ordered lists:
1. First item
2. Second item
3. Third item
---

## Code Examples

### JavaScript

\`\`\`javascript
function fibonacci(n) {
  if (n <= 1) return n;
  return fibonacci(n - 1) + fibonacci(n - 2);
}

console.log(fibonacci(10)); // Output: 55
\`\`\`

### Python

\`\`\`python
class DataProcessor:
    """A comprehensive data processing class with multiple methods."""

    def __init__(self, data):
        self.data = data
        self.processed = False

    def validate_data(self):
        """Validate input data before processing."""
        if not isinstance(self.data, list):
            raise TypeError("Data must be a list")
        if len(self.data) == 0:
            raise ValueError("Data cannot be empty")
        return True

    def clean_data(self):
        """Remove None values and duplicates from data."""
        cleaned = [x for x in self.data if x is not None]
        return list(set(cleaned))

    def sort_data(self, reverse=False):
        """Sort data in ascending or descending order."""
        return sorted(self.clean_data(), reverse=reverse)

    def filter_data(self, condition):
        """Filter data based on a condition function."""
        return [x for x in self.clean_data() if condition(x)]

    def process(self):
        """Main processing pipeline."""
        self.validate_data()
        cleaned = self.clean_data()
        sorted_data = sorted(cleaned)
        self.processed = True
        return sorted_data

# Example usage
processor = DataProcessor([3, 6, 8, 10, 1, 2, 1, None, 5])
result = processor.process()
print(f"Processed data: {result}")
\`\`\`

### Inline Code

Use \`npm install\` to install dependencies and \`npm run build\` to build the project.

## Data Tables

### Sales Report 2024

| Month | Revenue | Units Sold | Growth |
|-------|---------|------------|--------|
| January | $127,000 | 4,832 | +12% |
| February | $143,000 | 5,123 | +15% |
| March | $156,000 | 5,477 | +18% |
| April | $168,000 | 5,892 | +21% |
| May | $175,000 | 6,234 | +23% |
| June | $182,000 | 6,543 | +25% |
| July | $191,000 | 6,821 | +28% |
| August | $198,000 | 7,012 | +30% |
| September | $205,000 | 7,234 | +32% |
| October | $213,000 | 7,456 | +34% |
| November | $221,000 | 7,689 | +36% |
| December | $235,000 | 7,923 | +38% |
| **Total** | **$2,214,000** | **79,236** | **+25%** |

## Custom attributes

Attributes supported: (\`target\`, \`rel\`, \`class\`, \`id\`)

### Header with custom id{{id=extended-links}}

[Open in current tab](https://carbondesignsystem.com){{target=_self}}`;

<template>
  <Markdown
    @markdown={{comprehensiveMarkdown}}
    @streaming={{false}}
    @sanitizeHTML={{false}}
    @removeHTML={{false}}
    @codeSnippetHighlight={{true}}
    @codeSnippetCopyButtonTooltipContent="Copy code"
    @codeSnippetShowMoreText="Show more"
    @codeSnippetShowLessText="Show less"
    @tableFilterPlaceholderText="Filter table..."
    @tablePreviousPageText="Previous page"
    @tableNextPageText="Next page"
    @tableItemsPerPageText="Items per page:"
    @tableLocale="en"
  />
</template>
```

### Streaming

```gts
// As in an example above: comprehensiveMarkdown.

import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { Markdown } from 'carbon-components-ember/ai-chat';
import { Button } from 'carbon-components-ember/components';

function streamingDemo(source: string) {
  const chunks = source.match(/(?:\S*\s+){1,3}|\S+$/g) ?? [];
  const state = trackedObject({ content: '', restarts: 0 });

  const restart = () => {
    state.content = '';
    state.restarts++;
  };

  const stream = modifier<{
    Element: HTMLElement;
    Args: { Positional: [number] };
  }>((_element, [restarts]) => {
    // Destructuring it is what restarts the stream on a restart.
    void restarts;
    let index = 0;
    const interval = setInterval(() => {
      const chunk = chunks[index++];

      if (chunk === undefined) {
        clearInterval(interval);

        return;
      }

      state.content += chunk;
    }, 50);

    return () => clearInterval(interval);
  });

  return { state, restart, stream };
}

const { state, restart, stream } = streamingDemo(comprehensiveMarkdown);

<template>
  <div {{stream state.restarts}}>
    <div class="ai-chat-markdown-story__controls">
      <Button @kind="tertiary" @size="sm" {{on "click" restart}}>
        Restart Streaming
      </Button>
    </div>
    <Markdown
      @streaming={{true}}
      @markdown={{state.content}}
      @removeHTML={{false}}
      @codeSnippetHighlight={{true}}
    />
  </div>
</template>
```

### With HTML Sanitization

Dangerous HTML like `<script>` tags and `onclick` attributes is removed while safe HTML is preserved. In this port that happens whether or not `@sanitizeHTML` is set.

```gts
import { Markdown } from 'carbon-components-ember/ai-chat';

const htmlSanitizationMarkdown = `# HTML Content Handling

This component can handle HTML content in different ways:

## With Sanitization

When \`sanitize-html\` is enabled, potentially dangerous HTML is removed:

<p>This paragraph has <mark>highlighted</mark> and <kbd>keyboard</kbd> text (safe).</p>

<script>alert('This would be removed')</script>

Without sanitization, this link runs javascript via onclick to show an alert window.

<a href="https://example.com" onclick="alert('dangerous')">This link is safe, but onclick is removed</a>

## Emphasis with HTML

You can use <strong>strong tags</strong> and <em>emphasis tags</em> alongside **markdown bold** and *markdown italic*.

## Mixed Content

Regular markdown works fine:
- List item with <code>HTML code tag</code>
- List item with \`markdown code\`

<blockquote>HTML blockquote</blockquote>

> Markdown blockquote`;

<template>
  <Markdown
    @markdown={{htmlSanitizationMarkdown}}
    @streaming={{false}}
    @sanitizeHTML={{true}}
    @removeHTML={{false}}
    @codeSnippetHighlight={{true}}
    @codeSnippetCopyButtonTooltipContent="Copy code"
    @codeSnippetShowMoreText="Show more"
    @codeSnippetShowLessText="Show less"
    @tableFilterPlaceholderText="Filter table..."
    @tablePreviousPageText="Previous page"
    @tableNextPageText="Next page"
    @tableItemsPerPageText="Items per page:"
    @tableLocale="en"
  />
</template>
```

### Unsafe HTML Without Sanitize Flag

```gts
import { Markdown } from 'carbon-components-ember/ai-chat';

<template>
  <Markdown
    @markdown='<img src="x" onerror="alert(1)" alt="Broken image">

[Click me](javascript:alert(1))

<script>alert(1)</script>'
    @streaming={{false}}
    @sanitizeHTML={{false}}
    @removeHTML={{false}}
    @codeSnippetHighlight={{true}}
    @codeSnippetCopyButtonTooltipContent="Copy code"
    @codeSnippetShowMoreText="Show more"
    @codeSnippetShowLessText="Show less"
    @tableFilterPlaceholderText="Filter table..."
    @tablePreviousPageText="Previous page"
    @tableNextPageText="Next page"
    @tableItemsPerPageText="Items per page:"
    @tableLocale="en"
  />
</template>
```

### With HTML Removal

With `@removeHTML` all raw HTML is left unparsed (shown as text), leaving only markdown.

```gts
// As in an example above: htmlSanitizationMarkdown.

import { Markdown } from 'carbon-components-ember/ai-chat';

<template>
  <Markdown
    @markdown={{htmlSanitizationMarkdown}}
    @streaming={{false}}
    @sanitizeHTML={{false}}
    @removeHTML={{true}}
    @codeSnippetHighlight={{true}}
    @codeSnippetCopyButtonTooltipContent="Copy code"
    @codeSnippetShowMoreText="Show more"
    @codeSnippetShowLessText="Show less"
    @tableFilterPlaceholderText="Filter table..."
    @tablePreviousPageText="Previous page"
    @tableNextPageText="Next page"
    @tableItemsPerPageText="Items per page:"
    @tableLocale="en"
  />
</template>
```

### Overview

```gts
import { Markdown } from 'carbon-components-ember/ai-chat';

// docs-app's demo source.
const docsSample = `# Markdown demo

Renders **CommonMark** with a few extensions: ==highlighted text==, GFM
task lists, and tables.

- [x] Parses markdown-it syntax
- [ ] Renders an interactive checklist (read-only in this port)

| Feature | Status |
| --- | --- |
| Tables | ✅ |
| Task lists | ✅ |
| Fenced code | ✅ |

\`\`\`js
const greet = (name) => \`Hello, \${name}!\`;
\`\`\`

Raw HTML in the source (e.g. \`<script>alert(1)</script>\`) is always
sanitized before rendering, even without \`@sanitizeHTML\`.
`;

<template>
  <Markdown
    @markdown={{docsSample}}
    @streaming={{false}}
    @sanitizeHTML={{false}}
    @removeHTML={{false}}
    @codeSnippetHighlight={{true}}
    @codeSnippetCopyButtonTooltipContent="Copy code"
    @codeSnippetShowMoreText="Show more"
    @codeSnippetShowLessText="Show less"
    @tableFilterPlaceholderText="Filter table..."
    @tablePreviousPageText="Previous page"
    @tableNextPageText="Next page"
    @tableItemsPerPageText="Items per page:"
    @tableLocale="en"
  />
</template>
```

### With Markdown It Plugin

Pass `@markdownItPlugins` to add markdown-it rules, here KaTeX for math. Their output is sanitized like the rest, and the page's CSS reaches it.

```gts
import markdownItKatexModule from '@vscode/markdown-it-katex';
import { Markdown } from 'carbon-components-ember/ai-chat';

import type { MarkdownItPlugin } from 'carbon-components-ember/components/ai-chat/markdown';

// `@vscode/markdown-it-katex` is CommonJS without `__esModule`, so Vite's
// interop hands over its exports object rather than the plugin.
const markdownItKatex =
  (markdownItKatexModule as { default?: typeof markdownItKatexModule })
    .default ?? markdownItKatexModule;

const katexMarkdown = `Plugins can introduce new token types. This story uses [\`@vscode/markdown-it-katex\`](https://www.npmjs.com/package/@vscode/markdown-it-katex) to render LaTeX math.

Inline math like $E = mc^2$ appears inside a paragraph. Block math gets its own line:

$$\\int_0^\\infty e^{-x^2}\\,dx = \\frac{\\sqrt{\\pi}}{2}$$

Plugin output is sanitized like the rest of the markdown, and the page's CSS reaches it.`;

// MathML alone: KaTeX's HTML output styles itself with style attributes.
const KATEX_PLUGINS: MarkdownItPlugin[] = [
  [markdownItKatex, { output: 'mathml' }],
];

<template>
  <Markdown @markdown={{katexMarkdown}} @markdownItPlugins={{KATEX_PLUGINS}} />
</template>
```

### With Table Override

The `table` block renders each table in place of the default one. It yields the header and body cells, and stays rendered while the rest of the content streams in.

```gts
// As in an example above: streamingDemo.

import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { Markdown } from 'carbon-components-ember/ai-chat';
import {
  Button,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from 'carbon-components-ember/components';

const tableOverrideMarkdown = `Below is a markdown table. The story renders it in the \`table\` block, with Carbon's table parts in place of the default rendering.

| Service | Status | Region |
| --- | --- | --- |
| API | Healthy | us-east-1 |
| Worker | Degraded | us-east-1 |
| Database | Healthy | us-west-2 |

A paragraph after the table demonstrates the override staying mounted while normal content streams in.`;

const { state, restart, stream } = streamingDemo(tableOverrideMarkdown ?? '');

<template>
  <div {{stream state.restarts}}>
    <div class="ai-chat-markdown-story__controls">
      <Button @kind="tertiary" @size="sm" {{on "click" restart}}>
        Restart Streaming
      </Button>
    </div>
    <Markdown @streaming={{true}} @markdown={{state.content}}>
      <:table as |table|>
        <Table>
          <TableHead>
            <TableRow>
              {{#each table.headers as |cell|}}
                <TableHeader>{{cell.text}}</TableHeader>
              {{/each}}
            </TableRow>
          </TableHead>
          <TableBody>
            {{#each table.rows as |row|}}
              <TableRow>
                {{#each row as |cell|}}
                  <TableCell>{{cell.text}}</TableCell>
                {{/each}}
              </TableRow>
            {{/each}}
          </TableBody>
        </Table>
      </:table>
    </Markdown>
  </div>
</template>
```

### With Link Override

A `link` renderer in `@customRenderers` changes each link's `href`, `target`, `rel` and attributes, and can listen for its clicks. The link and its content still render, and links still open in a new tab unless it says otherwise.

```gts
import { Markdown } from 'carbon-components-ember/ai-chat';

import type {
  MarkdownCustomRenderers,
  MarkdownRendererLinkResult,
} from 'carbon-components-ember/components/ai-chat/markdown';

const linkOverrideMarkdown = `Explore the [Carbon Design System](https://carbondesignsystem.com) for design guidance, reusable components, and accessibility best practices, or visit the [Carbon AI Chat documentation](https://chat.carbondesignsystem.com/tag/latest/docs/documents/Overview.html) for APIs, examples, and customization guides.`;

// Reads the args as it renders, so the links follow the controls.
const customRenderers: MarkdownCustomRenderers = {
  link: ({ href }) => {
    const result: MarkdownRendererLinkResult = { target: '_blank' };

    return result;
  },
};

<template>
  <Markdown
    @markdown={{linkOverrideMarkdown}}
    @customRenderers={{customRenderers}}
  />
</template>
```
