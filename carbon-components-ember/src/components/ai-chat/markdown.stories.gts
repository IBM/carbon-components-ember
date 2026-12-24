import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { expect, waitFor } from 'storybook/test';

import markdownItKatexModule from '@vscode/markdown-it-katex';

import preview from '#storybook/preview.ts';
import Button from '../button.gts';
import Table from '../table/table.gts';
import TableBody from '../table/table-body.gts';
import TableCell from '../table/table-cell.gts';
import TableHead from '../table/table-head.gts';
import TableHeader from '../table/table-header.gts';
import TableRow from '../table/table-row.gts';
import Markdown from './markdown.gts';
import '#storybook/styles/ai-chat/markdown.css';

import type {
  MarkdownCustomRenderers,
  MarkdownItPlugin,
  MarkdownRendererLinkResult,
  MarkdownSignature,
} from './markdown.gts';

// Mirrors `@carbon/ai-chat-components`' `markdown.stories.js`
// (`Components/Markdown`): Default, Streaming, WithHTMLSanitization,
// WithHTMLRemoval, WithMarkdownItPlugin, WithTableOverride and
// WithLinkOverride.
//
// docs-app's demo (CommonMark + highlight, task list, table, fenced code and
// sanitized raw HTML) is the `Overview` story.
//
// Parity gaps:
// - `WithMarkdownItPlugin` has KaTeX render MathML alone, which browsers lay
//   out without KaTeX's stylesheet: its HTML output's style attributes break
//   the stories' CSP.
// - Raw HTML is always sanitized, whatever `@sanitizeHTML` says, so
//   `{{target=_self}}` in the source has no effect: DOMPurify keeps only
//   `_blank`.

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

// `WithLinkOverride`'s controls, which its `link` renderer reads.
type StoryArgs = MarkdownSignature['Args'] & {
  rewriteHref?: boolean;
  linkTarget?: string;
  linkRel?: string;
  addDataAttribute?: boolean;
  showConfirmDialog?: boolean;
  confirmUrlFilter?: string;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Markdown',
  component: Markdown,
  parameters: {
    docs: {
      description: {
        component: `\`Markdown\` parses \`@markdown\` with \`markdown-it\` (CommonMark, plus tables, strikethrough, autolinking, GFM task lists, and \`==highlight==\` extended syntax) and renders it as sanitized, Carbon-styled HTML. Tables render in AI Chat's \`Table\`, which sorts, filters, pages and downloads them, and fenced code blocks in its \`CodeSnippet\`; the \`table\` and \`codeBlock\` blocks render them another way.

Unlike upstream's \`cds-aichat-markdown\`, rendered HTML is **always** run through DOMPurify before being injected, regardless of \`@sanitizeHTML\` — see the component's class doc for the full reasoning. Set \`@removeHTML={{true}}\` to strip raw HTML from the source entirely instead of just sanitizing it.`,
      },
    },
  },
  args: {
    markdown: comprehensiveMarkdown,
    streaming: false,
    sanitizeHTML: false,
    removeHTML: false,
    codeSnippetHighlight: true,
    codeSnippetCopyButtonTooltipContent: 'Copy code',
    codeSnippetShowMoreText: 'Show more',
    codeSnippetShowLessText: 'Show less',
    tableFilterPlaceholderText: 'Filter table...',
    tablePreviousPageText: 'Previous page',
    tableNextPageText: 'Next page',
    tableItemsPerPageText: 'Items per page:',
    tableLocale: 'en',
  },
});

export const Default = meta.story();

Default.test('renders extended markdown syntax', async ({ canvas }) => {
  await expect(
    canvas.getByRole('heading', { level: 1, name: 'Markdown Rendering Demo' }),
  ).toBeVisible();
  const [firstHighlight] = canvas.getAllByText(
    'comprehensive markdown rendering',
  );

  await expect(firstHighlight?.tagName).toBe('MARK');
  await expect(canvas.getByText('strikethrough').tagName).toBe('S');
  const [carbonLink] = canvas.getAllByRole('link', {
    name: 'Carbon Design System',
  });

  await expect(carbonLink).toHaveAttribute(
    'href',
    'https://carbondesignsystem.com',
  );
  await expect(
    canvas.getByRole('link', { name: 'https://ibm.com' }),
  ).toHaveAttribute('href', 'https://ibm.com');
  await expect(canvas.getByRole('table')).toBeVisible();
  await expect(
    canvas.getByRole('searchbox', { name: 'Filter table...' }),
  ).toBeVisible();
  await expect(
    canvas.getByRole('heading', { name: 'Header with custom id' }),
  ).toHaveAttribute('id', 'extended-links');
});

// Upstream's `StreamingDemo`: appends the source three words at a time every
// 50ms, with a restart button, while `@streaming` throttles re-renders.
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

export const Streaming = meta.story({
  args: {
    markdown: '',
    streaming: true,
  },
  // Streams on a timer, so a screenshot catches it at any point.
  parameters: { screenshot: { disable: true } },
  render: (args) => {
    const { state, restart, stream } = streamingDemo(comprehensiveMarkdown);

    return <template>
      <div {{stream state.restarts}}>
        <div class="ai-chat-markdown-story__controls">
          <Button @kind="tertiary" @size="sm" {{on "click" restart}}>
            Restart Streaming
          </Button>
        </div>
        <Markdown
          @streaming={{args.streaming}}
          @markdown={{state.content}}
          @removeHTML={{args.removeHTML}}
          @codeSnippetHighlight={{args.codeSnippetHighlight}}
        />
      </div>
    </template>;
  },
});

Streaming.test('progressively renders streamed content', async ({ canvas }) => {
  await expect(
    await canvas.findByRole('heading', { name: 'Markdown Rendering Demo' }),
  ).toBeVisible();
  await expect(
    await canvas.findByRole('heading', { name: 'Text Formatting' }),
  ).toBeVisible();
});

export const WithHTMLSanitization = meta.story({
  args: {
    markdown: htmlSanitizationMarkdown,
    sanitizeHTML: true,
  },
  parameters: {
    docs: {
      description: {
        story:
          'Dangerous HTML like `<script>` tags and `onclick` attributes is removed while safe HTML is preserved. In this port that happens whether or not `@sanitizeHTML` is set.',
      },
    },
  },
});

WithHTMLSanitization.test(
  'strips dangerous HTML but keeps safe HTML',
  async ({ canvas, canvasElement }) => {
    const root = canvasElement.querySelector('.cds-aichat-markdown');

    await expect(root?.querySelector('script')).toBeNull();
    const link = canvas.getByRole('link', {
      name: 'This link is safe, but onclick is removed',
    });

    await expect(link).toHaveAttribute('href', 'https://example.com');
    await expect(link).not.toHaveAttribute('onclick');
    await expect(canvas.getByText('strong tags').tagName).toBe('STRONG');
    await expect(canvas.getByText('HTML blockquote').tagName).toBe(
      'BLOCKQUOTE',
    );
  },
);

// Sanitization is unconditional in this port, so the same unsafe source is
// sanitized even with `@sanitizeHTML={{false}}`.
export const UnsafeHTMLWithoutSanitizeFlag = meta.story({
  args: {
    markdown:
      '<img src="x" onerror="alert(1)" alt="Broken image">\n\n[Click me](javascript:alert(1))\n\n<script>alert(1)</script>',
    sanitizeHTML: false,
  },
});

UnsafeHTMLWithoutSanitizeFlag.test(
  'sanitizes even when @sanitizeHTML is false',
  async ({ canvasElement }) => {
    const root = canvasElement.querySelector('.cds-aichat-markdown');

    await expect(root?.querySelector('script')).toBeNull();
    await expect(root?.querySelector('[onerror]')).toBeNull();
    await expect(root?.querySelector('a[href^="javascript:"]')).toBeNull();
  },
);

export const WithHTMLRemoval = meta.story({
  args: {
    markdown: htmlSanitizationMarkdown,
    removeHTML: true,
  },
  parameters: {
    docs: {
      description: {
        story:
          'With `@removeHTML` all raw HTML is left unparsed (shown as text), leaving only markdown.',
      },
    },
  },
});

WithHTMLRemoval.test(
  'does not parse raw HTML',
  async ({ canvas, canvasElement }) => {
    const root = canvasElement.querySelector('.cds-aichat-markdown');

    await expect(root?.querySelector('script')).toBeNull();
    await expect(
      canvas.queryByRole('link', {
        name: 'This link is safe, but onclick is removed',
      }),
    ).toBeNull();
    await expect(root?.querySelector('strong')).toHaveTextContent(
      'markdown bold',
    );
    await expect(root).toHaveTextContent('<strong>strong tags</strong>');
  },
);

// docs-app's demo.
export const Overview = meta.story({
  args: {
    markdown: docsSample,
  },
});

Overview.test(
  'renders task lists, tables and fenced code',
  async ({ canvas, canvasElement }) => {
    const checkboxes = canvas.getAllByRole('checkbox');

    await expect(checkboxes).toHaveLength(2);
    await expect(checkboxes[0]).toBeChecked();
    await expect(checkboxes[0]).toBeDisabled();
    await expect(checkboxes[1]).not.toBeChecked();
    await expect(canvas.getByRole('table')).toBeVisible();
    await waitFor(() =>
      expect(canvasElement.querySelector('.cm-content')).toHaveTextContent(
        'const greet',
      ),
    );
    await expect(canvasElement.querySelector('script')).toBeNull();
  },
);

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

export const WithMarkdownItPlugin = meta.story({
  args: {
    markdown: katexMarkdown,
  },
  parameters: {
    docs: {
      description: {
        story:
          "Pass `@markdownItPlugins` to add markdown-it rules, here KaTeX for math. Their output is sanitized like the rest, and the page's CSS reaches it.",
      },
    },
  },
  render: (args) => <template>
    <Markdown
      @markdown={{args.markdown}}
      @markdownItPlugins={{KATEX_PLUGINS}}
    />
  </template>,
});

WithMarkdownItPlugin.test(
  'renders math with the plugin',
  async ({ canvasElement }) => {
    const root = canvasElement.querySelector('.cds-aichat-markdown');

    await expect(root?.querySelectorAll('math')).toHaveLength(2);
    await expect(root?.querySelector('math[display="block"]')).not.toBeNull();
    // The formulas' TeX source isn't shown beside them.
    await expect(root).not.toHaveTextContent('\\int');
  },
);

const tableOverrideMarkdown = `Below is a markdown table. The story renders it in the \`table\` block, with Carbon's table parts in place of the default rendering.

| Service | Status | Region |
| --- | --- | --- |
| API | Healthy | us-east-1 |
| Worker | Degraded | us-east-1 |
| Database | Healthy | us-west-2 |

A paragraph after the table demonstrates the override staying mounted while normal content streams in.`;

export const WithTableOverride = meta.story({
  args: {
    markdown: tableOverrideMarkdown,
    streaming: true,
  },
  parameters: {
    // Streams on a timer, so a screenshot catches it at any point.
    screenshot: { disable: true },
    docs: {
      description: {
        story:
          'The `table` block renders each table in place of the default one. It yields the header and body cells, and stays rendered while the rest of the content streams in.',
      },
    },
  },
  render: (args) => {
    const { state, restart, stream } = streamingDemo(args.markdown ?? '');

    return <template>
      <div {{stream state.restarts}}>
        <div class="ai-chat-markdown-story__controls">
          <Button @kind="tertiary" @size="sm" {{on "click" restart}}>
            Restart Streaming
          </Button>
        </div>
        <Markdown @streaming={{args.streaming}} @markdown={{state.content}}>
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
    </template>;
  },
});

WithTableOverride.test(
  'renders the table in the block',
  async ({ canvas, canvasElement }) => {
    await expect(
      await canvas.findByRole('cell', { name: 'us-west-2' }),
    ).toBeVisible();
    await expect(
      canvasElement.querySelector('.cds--data-table'),
    ).not.toBeNull();
    await expect(
      await canvas.findByText(/demonstrates the override staying mounted/),
    ).toBeVisible();
  },
);

const linkOverrideMarkdown = `Explore the [Carbon Design System](https://carbondesignsystem.com) for design guidance, reusable components, and accessibility best practices, or visit the [Carbon AI Chat documentation](https://chat.carbondesignsystem.com/tag/latest/docs/documents/Overview.html) for APIs, examples, and customization guides.`;

export const WithLinkOverride = meta.story({
  args: {
    markdown: linkOverrideMarkdown,
    rewriteHref: false,
    linkTarget: '_blank',
    linkRel: '',
    addDataAttribute: false,
    showConfirmDialog: false,
    confirmUrlFilter: '',
  },
  argTypes: {
    markdown: { table: { disable: true } },
    streaming: { table: { disable: true } },
    sanitizeHTML: { table: { disable: true } },
    removeHTML: { table: { disable: true } },
    rewriteHref: {
      control: 'boolean',
      description:
        'Uses the `href` override: rewrites every link destination to `/redirect?url=…`',
    },
    linkTarget: {
      control: 'select',
      options: ['_blank', '_self', '_parent', '_top'],
      description: 'Uses the `target` override: controls how the link opens',
    },
    linkRel: {
      control: 'text',
      description: 'Uses the `rel` override: leave blank to keep the default',
    },
    addDataAttribute: {
      control: 'boolean',
      description:
        'Uses the `attributes` override: merges `data-tracked="true"` onto every rendered `<a>`',
    },
    showConfirmDialog: {
      control: 'boolean',
      description:
        'Uses the `onClick` override: opens a native confirm dialog before navigation',
    },
    confirmUrlFilter: {
      control: 'text',
      description:
        'Filters which links trigger the confirmation dialog by matching their `href` (for example, `carbondesignsystem.com`). Leave blank to apply to all links.',
      if: { arg: 'showConfirmDialog', truthy: true },
    },
  },
  parameters: {
    controls: { sort: 'none' },
    docs: {
      description: {
        story:
          "A `link` renderer in `@customRenderers` changes each link's `href`, `target`, `rel` and attributes, and can listen for its clicks. The link and its content still render, and links still open in a new tab unless it says otherwise.",
      },
    },
  },
  render: (args) => {
    // Reads the args as it renders, so the links follow the controls.
    const customRenderers: MarkdownCustomRenderers = {
      link: ({ href }) => {
        const result: MarkdownRendererLinkResult = { target: args.linkTarget };

        if (args.rewriteHref) {
          result.href = `/redirect?url=${encodeURIComponent(href)}`;
        }

        if (args.linkRel) {
          result.rel = args.linkRel;
        }

        if (args.addDataAttribute) {
          result.attributes = { 'data-tracked': 'true' };
        }

        if (
          args.showConfirmDialog &&
          (!args.confirmUrlFilter || href.includes(args.confirmUrlFilter))
        ) {
          result.onClick = (event) => {
            event.preventDefault();

            if (window.confirm(`You're about to navigate to\n\n${href}`)) {
              window.open(href, args.linkTarget || '_blank');
            }
          };
        }

        return result;
      },
    };

    return <template>
      <Markdown
        @markdown={{args.markdown}}
        @customRenderers={{customRenderers}}
      />
    </template>;
  },
});

WithLinkOverride.test(
  'gives links what the link renderer returns',
  async ({ canvas }) => {
    const link = canvas.getByRole('link', { name: 'Carbon Design System' });

    await expect(link).toHaveAttribute(
      'href',
      'https://carbondesignsystem.com',
    );
    await expect(link).toHaveAttribute('target', '_blank');
    await expect(link).not.toHaveAttribute('data-tracked');
  },
);
