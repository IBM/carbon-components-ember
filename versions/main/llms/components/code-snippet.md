# CodeSnippet

Code snippets are strings or small blocks of reusable code that can be copied and inserted in a code file.

Pass the code as the block. `@type` picks the variant: `single` (one line, the default), `multi` (collapsed to 15 rows, with a "Show more" button when the code is longer; the `@…NumberOfRows` arguments change the limits) or `inline` (a copy button that shows the code inline in running text). The copy button copies the code, or `@copyText`, and calls `@onClick`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/code-snippet.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/code-snippet/usage) | [Accessibility](https://www.carbondesignsystem.com/components/code-snippet/accessibility)

```js
import { CodeSnippet } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@type` | `"inline" \| "single" \| "multi"` | `'single'` | The variant: `single` (one line), `multi` or `inline`. |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'bottom'` | How the copy button's tooltip aligns with it. At the edge of a Modal, which would cut it off, use `'bottom-end'`. |
| `@autoAlign` | `boolean` |  | **Experimental**: keeps the copy button's tooltip in view. |
| `@ariaLabel` | `string` | `'Copy to clipboard'` | Labels the code's textbox, or an inline snippet's copy button. |
| `@copyButtonDescription` | `string` | `'Copy to clipboard'` | The copy button's label and tooltip, except on an inline snippet, which `@ariaLabel` labels. |
| `@copyText` | `string` |  | The text to copy, instead of the code's. |
| `@disabled` | `boolean` |  | Disables the copy and Show more buttons, and takes the code out of the tab order. |
| `@feedback` | `string` | `'Copied!'` | Shown once the code is copied. |
| `@feedbackTimeout` | `number` | `2000` | How long the feedback shows, in milliseconds. |
| `@hideCopyButton` | `boolean` |  | Leaves out the copy button. |
| `@onClick` | `(event: MouseEvent) => void` |  | Called when the copy button is clicked, after the copy. Preventing the default skips the feedback. |
| `@wrapText` | `boolean` | `false` | Wraps long lines instead of scrolling them. |
| `@maxCollapsedNumberOfRows` | `number` | `15` | The most rows a collapsed multi-line snippet shows; longer code gets a Show more button. `0` removes the limit. |
| `@maxExpandedNumberOfRows` | `number` | `0` | The most rows an expanded multi-line snippet shows; at or below `@maxCollapsedNumberOfRows`, there's no Show more. `0` is no limit. |
| `@minCollapsedNumberOfRows` | `number` | `3` | The fewest rows a collapsed multi-line snippet takes. |
| `@minExpandedNumberOfRows` | `number` | `16` | The fewest rows an expanded multi-line snippet takes. |
| `@showMoreText` | `string` | `'Show more'` | The Show more button's text while collapsed. |
| `@showLessText` | `string` | `'Show less'` | The Show more button's text while expanded. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLSpanElement | HTMLButtonElement | HTMLAnchorElement | HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Inline

`@type="inline"` marks a symbol, variable or command within running text. Clicking it copies the code.

```gts
import { CodeSnippet } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <CodeSnippet
    @type="inline"
    @align="bottom"
    @autoAlign={{false}}
    @disabled={{false}}
    @feedback="Copied!"
    @feedbackTimeout={{2000}}
    @hideCopyButton={{false}}
    @wrapText={{false}}
    @onClick={{onClick}}
  >node -v</CodeSnippet>
</template>
```

### Multiline

`@type="multi"` shows code that spans more than one line in a block. Long code collapses behind a Show more button, and `@wrapText` wraps lines that are longer than the container.

```gts
import { CodeSnippet } from 'carbon-components-ember/components';

const multilineCode = `{
  "scripts": {
    "build": "lerna run build --stream --prefix --npm-client yarn",
    "ci-check": "carbon-cli ci-check",
    "clean": "lerna run clean && lerna clean --yes && rimraf node_modules",
    "doctoc": "doctoc --title '## Table of Contents'",
    "format": "prettier --write '**/*.{js,md,scss,ts}' '!**/{build,es,lib,storybook,ts,umd}/**'",
    "format:diff": "prettier --list-different '**/*.{js,md,scss,ts}' '!**/{build,es,lib,storybook,ts,umd}/**' '!packages/components/**'",
    "lint": "eslint actions config codemods packages",
    "lint:styles": "stylelint '**/*.{css,scss}' --report-needless-disables --report-invalid-scope-disables",
    "sync": "carbon-cli sync",
    "test": "cross-env BABEL_ENV=test jest",
    "test:e2e": "cross-env BABEL_ENV=test jest --testPathPattern=e2e --testPathIgnorePatterns='examples,/packages/components/,/packages/react/'"
  },
  "resolutions": {
    "react": "~16.9.0",
    "react-dom": "~16.9.0",
    "react-is": "~16.9.0",
    "react-test-renderer": "~16.9.0"
  },
  "devDependencies": {
    "@babel/core": "^7.10.0",
    "@babel/plugin-proposal-class-properties": "^7.7.4",
    "@babel/plugin-proposal-export-default-from": "^7.7.4",
    "@babel/plugin-proposal-export-namespace-from": "^7.7.4",
    "@babel/plugin-transform-runtime": "^7.10.0",
    "@babel/preset-env": "^7.10.0",
    "@babel/preset-react": "^7.10.0",
    "@babel/runtime": "^7.10.0",
    "@commitlint/cli": "^8.3.5"
  }
}`;

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <CodeSnippet
    @type="multi"
    @align="bottom"
    @autoAlign={{false}}
    @disabled={{false}}
    @feedback="Copied!"
    @feedbackTimeout={{2000}}
    @hideCopyButton={{false}}
    @wrapText={{false}}
    @onClick={{onClick}}
  >{{multilineCode}}</CodeSnippet>
</template>
```

### Singleline

`@type="single"` shows code that fits on one line, such as a terminal command. Longer code scrolls.

```gts
import { CodeSnippet } from 'carbon-components-ember/components';

const singlelineCode =
  'yarn add carbon-components@latest carbon-components-react@latest @carbon/icons-react@latest carbon-icons@latest';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <CodeSnippet
    @type="single"
    @align="bottom"
    @autoAlign={{false}}
    @disabled={{false}}
    @feedback="Copied!"
    @feedbackTimeout={{2000}}
    @hideCopyButton={{false}}
    @wrapText={{false}}
    @onClick={{onClick}}
  >{{singlelineCode}}</CodeSnippet>
</template>
```

### Inline With Layer

The snippet takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import { CodeSnippet, Layer } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const Story = <template>
  <CodeSnippet
    @type="inline"
    @align="bottom"
    @autoAlign={{false}}
    @disabled={{false}}
    @feedback="Copied!"
    @feedbackTimeout={{2000}}
    @hideCopyButton={{false}}
    @wrapText={{false}}
    @onClick={{onClick}}
  >node -v</CodeSnippet>
</template>;

<template>
  <div class="decorators-story__padded">
    <Story />
  </div>
  <Layer @withBackground={{true}} class="decorators-story__padded">
    <Story />
    <Layer @withBackground={{true}} class="decorators-story__next-layer">
      <Story />
    </Layer>
  </Layer>
</template>
```

### Multiline With Layer

The snippet takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
// As in an example above: multilineCode.

import { CodeSnippet, Layer } from 'carbon-components-ember/components';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const Story = <template>
  <CodeSnippet
    @type="multi"
    @align="bottom"
    @autoAlign={{false}}
    @disabled={{false}}
    @feedback="Copied!"
    @feedbackTimeout={{2000}}
    @hideCopyButton={{false}}
    @wrapText={{false}}
    @onClick={{onClick}}
  >{{multilineCode}}</CodeSnippet>
</template>;

<template>
  <div class="decorators-story__padded">
    <Story />
  </div>
  <Layer @withBackground={{true}} class="decorators-story__padded">
    <Story />
    <Layer @withBackground={{true}} class="decorators-story__next-layer">
      <Story />
    </Layer>
  </Layer>
</template>
```

### Singleline With Layer

The snippet takes its background from the layer it is on, so it stays visible inside nested layers.

```gts
import { CodeSnippet, Layer } from 'carbon-components-ember/components';

const singlelineCode =
  'yarn add carbon-components@latest carbon-components-react@latest @carbon/icons-react@latest carbon-icons@latest';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

const Story = <template>
  <CodeSnippet
    @type="single"
    @align="bottom"
    @autoAlign={{false}}
    @disabled={{false}}
    @feedback="Copied!"
    @feedbackTimeout={{2000}}
    @hideCopyButton={{false}}
    @wrapText={{false}}
    @onClick={{onClick}}
  >{{singlelineCode}}</CodeSnippet>
</template>;

<template>
  <div class="decorators-story__padded">
    <Story />
  </div>
  <Layer @withBackground={{true}} class="decorators-story__padded">
    <Story />
    <Layer @withBackground={{true}} class="decorators-story__next-layer">
      <Story />
    </Layer>
  </Layer>
</template>
```

### Inline In Text

An inline snippet flows within a sentence.

```gts
import { CodeSnippet } from 'carbon-components-ember/components';

<template>
  <p>
    Some text about this code
    <CodeSnippet @type="inline">inline code</CodeSnippet>
    here
  </p>
</template>
```

### Skeleton

`CodeSnippetSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { CodeSnippetSkeleton } from 'carbon-components-ember/components';

<template><CodeSnippetSkeleton /></template>
```
