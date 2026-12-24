// Adds what Carbon React's docs pages have to ember-storybook's: the header
// links under the title, a table of contents beside the page, the page's guide
// after its first story, and where to report a problem.
import {
  Description as StorybookDescription,
  Heading,
  Markdown,
  Primary as StorybookPrimary,
  useOf,
} from '@storybook/addon-docs/blocks';
import { parameters } from 'ember-storybook/client/docs/config';
import { createElement as h, Fragment } from 'react';

import '#storybook/styles/docs-page.css';

import type { ComponentProps, ComponentType } from 'react';

const REPOSITORY = 'https://github.com/IBM/carbon-components-ember';

// A last paragraph of nothing but links: `[Source code](…) | [Accessibility](…)`.
const LINKS = /\n\n(\[[^\]]+\]\([^)]+\)(?: \| \[[^\]]+\]\([^)]+\))*)\s*$/;

type DocsParameters = {
  docs: { description?: { component?: string }; page: ComponentType };
  // The page's `.guide.md`, which its stories file imports with `?raw`.
  guide?: string;
};

const EmberStorybookPage = (parameters as DocsParameters).docs.page;

// Its types don't say so, and the story tests load this file, so they fail
// here instead of every docs page failing unnoticed.
if (!EmberStorybookPage) {
  throw new Error('ember-storybook no longer sets a docs page to extend.');
}

function Overview() {
  const { preparedMeta } = useOf('meta', ['meta']);
  const { docs } = preparedMeta.parameters as DocsParameters;
  const text = docs.description?.component;

  if (!text) {
    return h(StorybookDescription);
  }

  const links = LINKS.exec(text);

  return h(
    Fragment,
    null,
    links && h(Markdown, null, links[1]),
    h(Heading, null, 'Overview'),
    h(Markdown, null, links ? text.slice(0, links.index) : text),
  );
}

function Description(props: ComponentProps<typeof StorybookDescription>) {
  // Without `of` it's the page's own, else a story's.
  return props.of ? h(StorybookDescription, props) : h(Overview);
}

function Primary() {
  const { preparedMeta } = useOf('meta', ['meta']);
  const { guide } = preparedMeta.parameters as DocsParameters;

  return h(
    Fragment,
    null,
    h(StorybookPrimary),
    // Without its title, which the page already has.
    guide && h(Markdown, null, guide.replace(/^# .*\n+/, '')),
  );
}

function DocsPage() {
  const { preparedMeta } = useOf('meta', ['meta']);
  const file = String(preparedMeta.parameters.fileName).replace(/^\.\//, '');

  return h(
    Fragment,
    null,
    h(EmberStorybookPage),
    h(Heading, null, 'Feedback'),
    h(
      Markdown,
      null,
      `[Report a problem or ask a question](${REPOSITORY}/issues/new/choose), or [edit this page](${REPOSITORY}/edit/main/carbon-components-ember/${file}) on GitHub.`,
    ),
  );
}

/** For the `docs` parameter. */
export default {
  // Blocks the page renders in place of Storybook's.
  components: { Description, Primary },
  page: DocsPage,
  toc: { headingSelector: 'h2, h3', title: 'On this page' },
};
