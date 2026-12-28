// Lays ember-storybook's docs pages out as Carbon React's: the header links
// under the title, a table of contents beside the page, the page's guide after
// its first story, the API after the stories, and where to report a problem.
import {
  ArgTypes,
  Description as StorybookDescription,
  Heading as StorybookHeading,
  Markdown,
  Primary as StorybookPrimary,
  Stories as StorybookStories,
  Subheading as StorybookSubheading,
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

function Heading(props: ComponentProps<typeof StorybookHeading>) {
  return h(
    StorybookHeading,
    props,
    props.children === 'Signature' ? 'Component API' : props.children,
  );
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
  const { story } = useOf('story', ['story']);
  const { guide } = preparedMeta.parameters as DocsParameters;

  return h(
    Fragment,
    null,
    // Links to the first story lead here, as it isn't repeated below.
    h('div', { id: `anchor--${story.id}` }),
    h(StorybookDescription, { of: 'story' }),
    h(StorybookPrimary),
    // Without its title, which the page already has.
    guide && h(Markdown, null, guide.replace(/^# .*\n+/, '')),
    h(StorybookStories, { title: 'Stories', includePrimary: false }),
  );
}

function Stories(props: ComponentProps<typeof StorybookStories>) {
  // The page's own, after the API, have no title: Primary has shown them.
  return props.title ? h(StorybookStories, props) : null;
}

// The names of the component's own arguments. Its stories have others too, such
// as an attribute's value, but only its signature says whether one is required.
function useOwnArguments() {
  const { preparedMeta } = useOf('meta', ['meta']);

  return Object.values(preparedMeta.argTypes)
    .filter(({ type }) => type?.required !== undefined)
    .map(({ name }) => name);
}

function Subheading(props: ComponentProps<typeof StorybookSubheading>) {
  const hasArguments = useOwnArguments().length > 0;

  return props.children === 'Args' && !hasArguments
    ? null
    : h(StorybookSubheading, props);
}

// As on React's pages, without controls: the first story, which they'd change,
// is at the top of the page, and there'd only be a row for what it reads.
function ComponentArguments() {
  const include = useOwnArguments();

  return include.length > 0 ? h(ArgTypes, { include }) : null;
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
  components: {
    Controls: ComponentArguments,
    Description,
    Heading,
    Primary,
    Stories,
    Subheading,
  },
  page: DocsPage,
  toc: {
    headingSelector: 'h2, h3',
    title: 'On this page',
    // Only the current section lists its own headings, so that all sections
    // are in view.
    unsafeTocbotOptions: { collapseDepth: 2 },
  },
};
