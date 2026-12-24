import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  argumentsTable,
  brokenLinks,
  checkGaps,
  compareDocs,
  docsReport,
  emberPages,
  flattenGaps,
  parseMdx,
  parseStories,
  reactPages,
  reactTag,
  staleReactPages,
  storyName,
} from './docs-parity.mjs';

const header = (name) => `
# ${name}

[Source code](https://github.com/carbon-design-system/carbon/tree/main/packages/react/src/components/${name})
&nbsp;|&nbsp;
[Usage guidelines](https://www.carbondesignsystem.com/components/${name.toLowerCase()}/usage)
&nbsp;|&nbsp;
[Accessibility](https://www.carbondesignsystem.com/components/${name.toLowerCase()}/accessibility)
`;

test('names stories as Storybook does, and tags releases as Carbon does', () => {
  assert.equal(storyName('_WithLayer'), 'With Layer');
  assert.equal(storyName('IconButtonWithBadge'), 'Icon Button With Badge');
  assert.equal(storyName('WithAILabel'), 'With AI Label');
  assert.equal(storyName('Error403'), 'Error 403');
  assert.equal(storyName('emptyStateIsometric'), 'Empty State Isometric');
  assert.equal(reactTag('1.123.0'), 'v11.123.0');
});

test("reads a stories file's title, stories, their names and docs page", () => {
  const stories = parseStories(`
import mdx from './Accordion.mdx';
import other from './Other.mdx';

export default {
  title: 'Components/Accordion',
  args: { title: 'Section 1' },
  parameters: { docs: { page: mdx } },
};

export const Default = () => {};
export const _WithLayer = () => {};
_WithLayer.storyName = 'With layer';
export const Unknown = () => {};
Unknown.storyName =
  'Unknown pages and items';
export const Csf3 = {
  args: { name: 'Not its name' },
  name: 'It\\'s an object',
};
export const __namedExportsOrder = ['Default', '_WithLayer'];
`);

  assert.deepEqual(stories, {
    title: 'Components/Accordion',
    stories: ['Default', '_WithLayer', 'Unknown', 'Csf3'],
    names: {
      _WithLayer: 'With layer',
      Unknown: 'Unknown pages and items',
      Csf3: "It's an object",
    },
    docsPage: './Accordion.mdx',
  });
});

test("reads an MDX page's links and the stories it shows, not code samples", () => {
  const mdx = parseMdx(`
import { Canvas, Meta } from '@storybook/addon-docs/blocks';
import * as AccordionStories from './Accordion.stories';
import { Filterable, WithLayer as Layered } from './Accordion.stories';

<Meta isTemplate />
${header('Accordion')}
<Canvas of={AccordionStories.Default} />
<Canvas
  of={AccordionStories.Controlled}
  sourceState="none"
/>
<Canvas of={Filterable} />
<Canvas of={Layered} />
<Canvas id="components-datatable-basic--default" />
<Canvas />
<Canvas>
  <Story of={AccordionStories.Skeleton} />
</Canvas>

\`\`\`jsx
<Canvas of={AccordionStories.NotShown} />
\`\`\`
`);
  const path = './Accordion.stories';

  assert.equal(mdx.title, null);
  assert.equal(mdx.of, null);
  assert.deepEqual(Object.keys(mdx.links), [
    'source',
    'usage',
    'accessibility',
  ]);
  assert.deepEqual(mdx.shown, [
    { path, story: 'Default' },
    { path, story: 'Controlled' },
    { path, story: 'Filterable' },
    { path, story: 'WithLayer' },
    { id: 'components-datatable-basic--default' },
    { primary: true },
    { path, story: 'Skeleton' },
  ]);
});

test('takes only absolute URLs as header links, not a table of contents', () => {
  const { links } = parseMdx(`
- [Overview](#overview)
- [Accessibility](#accessibility)
${header('SidePanel')}`);

  assert.equal(
    links.accessibility,
    'https://www.carbondesignsystem.com/components/sidepanel/accessibility',
  );
});

test('reads the stories module an MDX page is attached to, or its own title', () => {
  assert.equal(
    parseMdx(`import * as Stories from './DatePicker.stories';
<Meta of={Stories} />`).of,
    './DatePicker.stories',
  );
  assert.equal(
    parseMdx('<Meta title="Components/Tag/Feature Flag" name="Flag details" />')
      .title,
    'Components/Tag/Feature Flag',
  );
});

test("builds React's pages from the stories files and MDX that make them", () => {
  const pages = reactPages(
    new Map([
      [
        'components/Accordion/Accordion.stories.tsx',
        `import mdx from './Accordion.mdx';
export default { title: 'Components/Accordion', parameters: { docs: { page: mdx } } };
export const Default = () => {};
export const Controlled = () => {};
Controlled.storyName = 'Controlled by the caller';`,
      ],
      [
        'components/Accordion/Accordion.mdx',
        `import * as AccordionStories from './Accordion.stories';
<Meta isTemplate />
${header('Accordion')}
<Canvas />
<Canvas of={AccordionStories.Controlled} />
<Canvas of={AccordionStories.Default} />
<Canvas id="components-tag--with-ai-label" />`,
      ],
      [
        'components/Tag/Tag.stories.js',
        `export default { title: 'Components/Tag' };
export const WithAILabel = () => {};`,
      ],
      [
        'components/Tag/Tag.featureflag.mdx',
        `<Meta title="Components/Tag/Feature Flag" name="Flag details" />
${header('Tag')}`,
      ],
      ['components/Tag/docs/overview.mdx', '## Live demo'],
      [
        'components/DatePicker/next/DatePicker.stories.js',
        `export default { title: 'Preview/preview__DatePicker' };
export const Default = () => {};`,
      ],
      [
        'components/DatePicker/next/DatePickerV2.mdx',
        `import * as Stories from './DatePicker.stories';
<Meta of={Stories} />
<Canvas />`,
      ],
    ]),
  );

  assert.deepEqual(Object.keys(pages), [
    'Components/Accordion',
    'Components/Tag/Feature Flag',
    'Preview/preview__DatePicker',
  ]);
  assert.deepEqual(pages['Preview/preview__DatePicker'], {
    links: {},
    stories: ['Default'],
  });
  // The bare <Canvas /> is the first story; Default isn't listed twice.
  assert.deepEqual(pages['Components/Accordion'].stories, [
    'Default',
    'Controlled by the caller',
    { title: 'Components/Tag', name: 'With AI Label' },
  ]);
  assert.equal(pages['Components/Accordion'].docsOnly, undefined);
  assert.equal(pages['Components/Tag/Feature Flag'].docsOnly, true);
  assert.deepEqual(pages['Components/Tag/Feature Flag'].stories, []);
});

test('reads the table of arguments, with escaped pipes in types', () => {
  assert.deepEqual(
    argumentsTable(`## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| \`@align\` | \`"start" \\| "end"\` |  |  |
| \`@size\` | \`"sm" \\| "md"\` | \`"md"\` | The size, \`sm\` \\| \`md\`. |

## Blocks

- default block`),
    [
      { name: 'align', description: '' },
      { name: 'size', description: 'The size, `sm` \\| `md`.' },
    ],
  );
});

const index = {
  entries: {
    a: { id: 'components-accordion--default', title: 'Components/Accordion' },
    b: { id: 'components-tag--default', title: 'Components/Tag' },
    c: { id: 'components-tabs--default', title: 'Components/Tabs' },
  },
};

const manifest = (description) => ({
  components: {
    accordion: {
      id: 'components-accordion',
      description,
      stories: [
        { name: 'Default' },
        { name: 'Controlled', description: 'Kept open by the caller.' },
        { name: 'Not Shown By React' },
      ],
      apiDescription: `## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| \`@align\` | \`string\` |  |  |
| \`@size\` | \`string\` |  | The size. |`,
    },
    tag: {
      id: 'components-tag',
      description: '',
      stories: [{ name: 'With AI Label' }],
      apiDescription: '## Element\n\nNone.',
    },
    tabs: { id: 'components-tabs', description: '', stories: [] },
  },
});

const react = {
  'Components/Accordion': {
    links: {
      source: 'https://github.com/carbon-design-system/carbon/...',
      usage: 'https://www.carbondesignsystem.com/components/accordion/usage',
      accessibility:
        'https://www.carbondesignsystem.com/components/accordion/accessibility',
    },
    stories: [
      'Default',
      'Controlled',
      'Missing Here',
      { title: 'Components/Tag', name: 'With AI Label' },
    ],
  },
  'Components/Tag/Feature Flag': { links: {}, stories: [], docsOnly: true },
  'Components/ContainedList': { links: {}, stories: ['Default'] },
  'Deprecated/Old': { links: {}, stories: [], docsOnly: true },
};

test('lists the gaps on each page', () => {
  const comparison = compareDocs(react, emberPages(index, manifest('')));

  assert.deepEqual(comparison.gaps, {
    'Components/Accordion': {
      links: ['source', 'usage', 'accessibility'],
      stories: ['Default'],
      args: ['align'],
    },
    // Shown on Accordion's page, described on its own.
    'Components/Tag': { stories: ['With AI Label'] },
    'Components/Tabs': { noArguments: true },
    'Components/Tag/Feature Flag': { page: true },
  });
  // Our three pages and React's docs page we don't have.
  assert.equal(comparison.checked, 4);
  assert.equal(comparison.complete, 0);
  assert.equal(comparison.matched, 1);
  // ContainedList is story parity's; Deprecated pages aren't tracked.
  assert.equal(comparison.absent, 1);
});

test('lists accepted gaps apart, and those that are none', () => {
  const comparison = compareDocs(react, emberPages(index, manifest('')), {
    'Components/Tabs': { noArguments: 'no component' },
    'Components/Tag': { noArguments: 'it has them' },
    'Components/Tag/Feature Flag': { page: 'comes later' },
    'Components/Gone': { page: 'no page of theirs' },
  });

  assert.deepEqual(Object.keys(comparison.gaps), [
    'Components/Accordion',
    'Components/Tag',
  ]);
  assert.deepEqual(comparison.accepted, [
    {
      title: 'Components/Tabs',
      category: 'noArguments',
      reason: 'no component',
    },
    {
      title: 'Components/Tag/Feature Flag',
      category: 'page',
      reason: 'comes later',
    },
  ]);
  assert.deepEqual(comparison.stale, [
    'Components/Tag: noArguments',
    'Components/Gone: page',
  ]);
  // Our three pages, of which Tabs has no gaps left.
  assert.equal(comparison.checked, 3);
  assert.equal(comparison.complete, 1);
  assert.match(
    docsReport(comparison),
    /### Deliberate gaps \(2\)\n\n- Components\/Tabs: no component\n- Components\/Tag\/Feature Flag: comes later\n/,
  );
});

test("doesn't check a page the manifest has no entry for", () => {
  const comparison = compareDocs(
    {
      ...react,
      'Examples/EmptyState': { links: { usage: 'https://…' }, stories: [] },
    },
    emberPages(
      {
        entries: {
          ...index.entries,
          d: { id: 'examples-emptystate--docs', title: 'Examples/EmptyState' },
          e: { id: 'introduction--docs', title: 'Introduction' },
          f: {
            id: 'components-tag-feature-flag--docs',
            title: 'Components/Tag/Feature Flag',
          },
        },
      },
      manifest(''),
    ),
  );

  assert.deepEqual(comparison.gaps['Examples/EmptyState'], {
    notInManifest: true,
  });
  // An MDX page of ours is React's docs page.
  assert.equal(comparison.gaps['Components/Tag/Feature Flag'], undefined);
  // React has no Introduction.
  assert.equal(comparison.gaps.Introduction, undefined);
  assert.equal(comparison.checked, 5);
  assert.equal(comparison.complete, 1);
  assert.equal(comparison.matched, 3);
});

test('finds the header links in the description, however the URLs are written', () => {
  const { gaps } = compareDocs(
    react,
    emberPages(
      index,
      manifest(
        '[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/accordion.gts) | [Usage guidelines](http://carbondesignsystem.com/components/accordion/usage/) | [Accessibility](https://carbondesignsystem.com/components/accordion/accessibility#keyboard)\n\nAccordion.',
      ),
    ),
  );

  assert.equal(gaps['Components/Accordion'].links, undefined);
});

test("lists links to this repository's files that don't exist", () => {
  const ember = emberPages(
    index,
    manifest(
      'Accordion.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/accordion.gts#L10) | [Folder](<https://www.github.com/IBM/carbon-components-ember/tree/main/carbon-components-ember/src/components/Gone/>) | [Bad](https://github.com/IBM/carbon-components-ember/blob/main/a%zz.gts) | [Permalink](https://github.com/IBM/carbon-components-ember/blob/0391de7/old.gts) | [Issue](https://github.com/IBM/carbon-components-ember/issues/1) | [Usage guidelines](https://carbondesignsystem.com/components/accordion/usage)',
    ),
  );
  const seen = [];
  const broken = brokenLinks(ember, (file) => {
    seen.push(file);

    return file === 'carbon-components-ember/src/components/accordion.gts';
  });

  assert.deepEqual(broken, [
    {
      title: 'Components/Accordion',
      file: 'carbon-components-ember/src/components/Gone',
    },
    // Not valid percent-encoding: kept as written.
    { title: 'Components/Accordion', file: 'a%zz.gts' },
  ]);
  // Only links to main's files and folders, with their case.
  assert.deepEqual(seen, [
    'carbon-components-ember/src/components/accordion.gts',
    'carbon-components-ember/src/components/Gone',
    'a%zz.gts',
  ]);
  assert.match(
    docsReport({
      checked: 1,
      complete: 1,
      matched: 1,
      absent: 0,
      gaps: {},
      brokenLinks: broken,
    }),
    /### Links to files that don't exist \(2\)\n\n- Components\/Accordion: `carbon-components-ember\/src\/components\/Gone`/,
  );
});

test('fails on new gaps and on known ones that are fixed', () => {
  const known = {
    'Components/Accordion': { args: ['align', 'size'] },
    'Components/Tabs': { noArguments: true },
  };
  const gaps = {
    'Components/Accordion': { args: ['align'], stories: ['Default'] },
    'Components/Tabs': { noArguments: true },
  };

  assert.deepEqual(flattenGaps(gaps), [
    'Components/Accordion: args: align',
    'Components/Accordion: stories: Default',
    'Components/Tabs: noArguments',
  ]);
  assert.deepEqual(checkGaps(gaps, known), {
    added: ['Components/Accordion: stories: Default'],
    fixed: ['Components/Accordion: args: size'],
  });
});

test("stops when React's pages aren't the pinned version's", () => {
  assert.equal(staleReactPages({ version: '1.123.0' }, '1.123.0'), null);
  assert.match(
    staleReactPages({ version: '1.122.1' }, '1.123.0'),
    /1\.122\.1, but pnpm-workspace\.yaml pins 1\.123\.0: .*--update-react/,
  );
});

test('reports the gaps in Markdown', () => {
  const report = docsReport({
    checked: 4,
    complete: 1,
    matched: 3,
    absent: 2,
    gaps: {
      'Components/Accordion': {
        links: ['usage'],
        stories: ['Default'],
        args: ['align'],
      },
      'Components/Tabs': { noArguments: true },
      'Components/Tag/Feature Flag': { page: true },
      'Examples/EmptyState': { notInManifest: true },
    },
  });

  assert.equal(
    report,
    `## Docs

**1 of 4** pages have no gaps (25%). 3 of them have a Carbon React page; 2 React pages with stories have no page of ours, which this doesn't count.

### Pages with gaps (2)

| Page | Header links | Stories without a description | Arguments without a description |
| --- | --- | --- | --- |
| Components/Accordion | usage | \`Default\` | \`@align\` |
| Components/Tabs |  |  | no table of arguments |

### Pages the component manifest has no entry for, so not checked (1)

- Examples/EmptyState

### React docs pages with no page of ours (1)

- Components/Tag/Feature Flag
`,
  );
});
