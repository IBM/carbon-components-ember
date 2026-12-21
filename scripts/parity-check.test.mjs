import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  changedSourceFiles,
  componentsToInvestigate,
  exportedFolders,
  isSourceFile,
  markSynced,
  pinnedVersion,
  syncBaseline,
} from './parity-check.mjs';

test('reads the exact version a catalog pins', () => {
  const workspace = `catalogs:
  carbon:
    '@carbon/react': 1.119.0
    '@carbon/react-utils': 2.0.0
    '@carbon/styles': ^1.118.0
allowBuilds:
  '@carbon/react': false
`;

  assert.equal(pinnedVersion(workspace, '@carbon/react'), '1.119.0');
  assert.equal(pinnedVersion(workspace, '@carbon/styles'), null);
  assert.equal(pinnedVersion(workspace, '@carbon/icons'), null);
});

test('counts the folders an index exports from, not commented-out ones', () => {
  const index = `export { default as Accordion, AccordionItem } from './components/Accordion';
export * from './components/ContextMenu';
export {
  FeatureFlags,
} from './components/FeatureFlags';
// export { TruncatedText } from './components/TruncatedText';
  // export * from './components/Tearsheet';
export * as preview__PageHeader from './components/PageHeaderDeprecated';
export type { ButtonProps } from './components/Button/Button';
`;

  assert.deepEqual([...exportedFolders(index)].sort(), [
    'Accordion',
    'Button',
    'ContextMenu',
    'FeatureFlags',
    'PageHeaderDeprecated',
  ]);
});

test('tells source files from tests, stories and docs', () => {
  for (const file of [
    'Button/Button.tsx',
    'Button/index.ts',
    'DataTable/tools/sorting.js',
    'Slider/Slider.Skeleton.tsx',
  ]) {
    assert.ok(isSourceFile(file), file);
  }
  for (const file of [
    'Button/Button-test.js',
    'Button/__tests__/Button-test.js',
    'Button/__snapshots__/Button-test.js.snap',
    'Button/Button.stories.js',
    'Button/Button.featureflag.stories.js',
    'DataTable/stories/DataTable-basic.stories.js',
    'Button/docs/overview.mdx',
    'Button/Button.mdx',
    'Button/button-story.scss',
    'Button/migrate-to-7.x.md',
    'Button/__story__/fluid-button-set-args.js',
    'Card/_story-assets/data.js',
    'ListBox/test-helpers.ts',
    'ActionSet/ActionSet.stories.internal.js',
  ]) {
    assert.ok(!isSourceFile(file), file);
  }
});

test('counts stylesheets only when asked to', () => {
  assert.ok(!isSourceFile('card/src/card.scss'));
  assert.ok(isSourceFile('card/src/card.scss', { styles: true }));
  assert.ok(!isSourceFile('card/src/card.stories.scss', { styles: true }));
  assert.ok(!isSourceFile('Accordion/story.scss', { styles: true }));
});

test('starts a component with no sync record from the last checked release', () => {
  assert.equal(syncBaseline('synced', 'checked', 'pinned'), 'synced');
  assert.equal(syncBaseline(undefined, 'checked', 'pinned'), 'checked');
  assert.equal(syncBaseline('N/A', 'checked', 'pinned'), 'checked');
  assert.equal(syncBaseline(undefined, undefined, 'pinned'), 'pinned');
});

test('investigates a new component only while it is missing', () => {
  // FeatureFlags is new because its exclusion was dropped when we built it.
  const comparison = {
    missing: ['Coachmark', 'Tearsheet'],
    newComponents: ['Coachmark', 'FeatureFlags'],
  };

  assert.deepEqual(componentsToInvestigate(comparison, false), ['Coachmark']);
  assert.deepEqual(componentsToInvestigate(comparison, true), [
    'Coachmark',
    'Tearsheet',
  ]);
});

test('marks components synced and takes them off the outdated list', () => {
  const sourceData = {
    lastCheckedVersion: '1.123.0',
    components: {
      upstream: ['Button', 'Modal'],
      outdated: ['Button', 'Modal'],
    },
    componentMetadata: {
      Button: { lastSyncedCommit: 'old', changedFiles: ['Button/Button.tsx'] },
    },
  };

  assert.deepEqual(markSynced(sourceData, ['Button', 'Tag'], 'new'), {
    lastCheckedVersion: '1.123.0',
    components: { upstream: ['Button', 'Modal'], outdated: ['Modal'] },
    componentMetadata: {
      Button: { lastSyncedCommit: 'new', changedFiles: [] },
      Tag: { lastSyncedCommit: 'new', changedFiles: [] },
    },
  });
  assert.deepEqual(markSynced({}, ['Button'], 'new'), {
    componentMetadata: {
      Button: { lastSyncedCommit: 'new', changedFiles: [] },
    },
  });
});

test('lists changed source files by component', () => {
  const before = [
    { path: 'Button/Button.tsx', sha: 'a' },
    { path: 'Button/__tests__/Button-test.js', sha: 'b' },
    { path: 'Link/Link.tsx', sha: 'c' },
    { path: 'Tag/Tag.tsx', sha: 'd' },
    { path: 'Tag/Tag.stories.js', sha: 'e' },
  ];
  const after = [
    { path: 'Button/Button.tsx', sha: 'a2' },
    { path: 'Button/__tests__/Button-test.tsx', sha: 'b' },
    { path: 'Link/Link.tsx', sha: 'c' },
    { path: 'Link/LinkIcon.tsx', sha: 'f' },
    { path: 'Tag/Tag.stories.js', sha: 'e2' },
  ];

  assert.deepEqual(changedSourceFiles(before, after), {
    Button: ['Button/Button.tsx'],
    Link: ['Link/LinkIcon.tsx'],
    Tag: ['Tag/Tag.tsx'],
  });
});
