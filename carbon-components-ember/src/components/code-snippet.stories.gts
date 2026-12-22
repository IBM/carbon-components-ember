import { expect, fn, spyOn, waitFor } from 'storybook/test';

import { withLayer } from '#storybook/decorators.gts';
import { skipLabelInName } from '#storybook/a11y.ts';
import preview from '#storybook/preview.ts';
import CodeSnippet from './code-snippet.gts';
import CodeSnippetSkeleton from './code-snippet-skeleton.gts';
import { NewPopoverAlignments } from './popover.gts';

import type { CodeSnippetSignature } from './code-snippet.gts';

// Carbon React parity gaps (Components/CodeSnippet):
// - No `light`: deprecated in Carbon React in favour of Layer.

const singlelineCode =
  'yarn add carbon-components@latest carbon-components-react@latest @carbon/icons-react@latest carbon-icons@latest';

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

// `code` isn't one of CodeSnippet's args: it's the text yielded into the
// snippet's block. `render` is annotated so the story-only arg is part of
// the inferred args.
type StoryArgs = CodeSnippetSignature['Args'] & { code: string };

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/CodeSnippet',
  component: CodeSnippet,
  parameters: {
    docs: {
      description: {
        component:
          'Code snippets are strings or small blocks of reusable code that can be copied and inserted in a code file.\n\nPass the code as the block. `@type` picks the variant: `single` (one line, the default), `multi` (collapsed to 15 rows, with a "Show more" button when the code is longer; the `@…NumberOfRows` arguments change the limits) or `inline` (a copy button that shows the code inline in running text). The copy button copies the code, or `@copyText`, and calls `@onClick`.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/code-snippet.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/code-snippet/usage) | [Accessibility](https://www.carbondesignsystem.com/components/code-snippet/accessibility)',
      },
    },
  },
  argTypes: {
    type: {
      control: 'inline-radio',
      options: ['single', 'multi', 'inline'],
    },
    align: {
      control: 'select',
      options: NewPopoverAlignments,
    },
  },
  args: {
    type: 'single',
    code: singlelineCode,
    align: 'bottom',
    autoAlign: false,
    disabled: false,
    feedback: 'Copied!',
    feedbackTimeout: 2000,
    hideCopyButton: false,
    wrapText: false,
    onClick: fn(),
  },
  render: (args: StoryArgs) => <template>
    <CodeSnippet
      @type={{args.type}}
      @align={{args.align}}
      @autoAlign={{args.autoAlign}}
      @ariaLabel={{args.ariaLabel}}
      @copyButtonDescription={{args.copyButtonDescription}}
      @copyText={{args.copyText}}
      @disabled={{args.disabled}}
      @feedback={{args.feedback}}
      @feedbackTimeout={{args.feedbackTimeout}}
      @hideCopyButton={{args.hideCopyButton}}
      @wrapText={{args.wrapText}}
      @onClick={{args.onClick}}
      @maxCollapsedNumberOfRows={{args.maxCollapsedNumberOfRows}}
      @maxExpandedNumberOfRows={{args.maxExpandedNumberOfRows}}
      @minCollapsedNumberOfRows={{args.minCollapsedNumberOfRows}}
      @minExpandedNumberOfRows={{args.minExpandedNumberOfRows}}
      @showMoreText={{args.showMoreText}}
      @showLessText={{args.showLessText}}
    >{{args.code}}</CodeSnippet>
  </template>,
});

export const Inline = meta.story({
  // As Carbon React's: the code is the button's text, and its label names it.
  parameters: {
    docs: {
      description: {
        story:
          '`@type="inline"` marks a symbol, variable or command within running text. Clicking it copies the code.',
      },
    },
    a11y: skipLabelInName,
  },
  args: {
    type: 'inline',
    code: 'node -v',
  },
});

Inline.test(
  'copies the code and shows feedback',
  async ({ canvas, userEvent }) => {
    const button = canvas.getByRole('button', { name: 'Copy to clipboard' });

    await expect(button).toHaveTextContent('node -v');
    // Story events are synthetic, which the real Clipboard API refuses.
    const writeText = spyOn(
      navigator.clipboard,
      'writeText',
    ).mockResolvedValue();

    await userEvent.click(button);
    await waitFor(() => expect(button).toHaveAccessibleName('Copied!'));
    await expect(writeText).toHaveBeenCalledWith('node -v');
  },
);

export const Multiline = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@type="multi"` shows code that spans more than one line in a block. Long code collapses behind a Show more button, and `@wrapText` wraps lines that are longer than the container.',
      },
    },
  },
  args: {
    type: 'multi',
    code: multilineCode,
  },
});

Multiline.test('expands with Show more', async ({ canvas, userEvent }) => {
  const toggle = await canvas.findByRole('button', { name: 'Show more' });
  const snippet = toggle.closest('.cds--snippet')!;

  await expect(snippet).not.toHaveClass('cds--snippet--expand');
  await userEvent.click(toggle);
  await expect(snippet).toHaveClass('cds--snippet--expand');
  await expect(toggle).toHaveAccessibleName('Show less');
});

export const Singleline = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@type="single"` shows code that fits on one line, such as a terminal command. Longer code scrolls.',
      },
    },
  },
  args: {
    type: 'single',
    code: singlelineCode,
  },
});

Singleline.test(
  'the scrolling code is a focusable read-only textbox',
  async ({ canvas }) => {
    const textbox = canvas.getByRole('textbox', { name: 'Copy to clipboard' });

    await expect(textbox).toHaveAttribute('tabindex', '0');
    await expect(textbox).toHaveAttribute('aria-readonly', 'true');
  },
);

Singleline.test('copies the snippet', async ({ canvas, userEvent, args }) => {
  const button = canvas.getByRole('button', { name: 'Copy to clipboard' });
  // Story events are synthetic, which the real Clipboard API refuses.
  const writeText = spyOn(navigator.clipboard, 'writeText').mockResolvedValue();

  await userEvent.click(button);
  await waitFor(() => expect(button).toHaveAccessibleName('Copied!'));
  await expect(writeText).toHaveBeenCalledWith(singlelineCode);
  await expect(args.onClick).toHaveBeenCalledOnce();
});

export const InlineWithLayer = Inline.extend({
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          'The snippet takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const MultilineWithLayer = Multiline.extend({
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          'The snippet takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const SinglelineWithLayer = Singleline.extend({
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          'The snippet takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const InlineInText = meta.story({
  args: {
    type: 'inline',
    code: 'inline code',
  },
  parameters: {
    // As Carbon React's: the code is the button's text, and its label names it.
    a11y: skipLabelInName,
    docs: {
      description: {
        story: 'An inline snippet flows within a sentence.',
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <p>
      Some text about this code
      <CodeSnippet @type={{args.type}}>{{args.code}}</CodeSnippet>
      here
    </p>
  </template>,
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`CodeSnippetSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.',
      },
    },
  },
  render: () => <template><CodeSnippetSkeleton /></template>,
});
