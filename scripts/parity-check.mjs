#!/usr/bin/env node

/**
 * Carbon Components Parity Check Script
 *
 * For each upstream source (see SOURCES below), at the release
 * pnpm-workspace.yaml pins:
 * 1. Lists the upstream components and compares them with our barrel
 * 2. Finds the components whose source changed since their last sync
 * 3. Compares the Storybook stories (Carbon React only)
 * 4. Creates GitHub issues for what's missing or outdated (when enabled)
 */

import { Octokit } from '@octokit/rest';
import fs from 'fs/promises';
import path from 'path';
import { fileURLToPath, pathToFileURL } from 'url';

import {
  compareStories,
  EMBER_INDEX_URL,
  loadIndex,
  REACT_INDEX_URL,
  storyReport,
} from './story-parity.mjs';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Support running from a different repo (standalone mode)
const TARGET_REPO_PATH =
  process.env.TARGET_REPO_PATH || path.resolve(__dirname, '..');
const ROOT_DIR = TARGET_REPO_PATH;

const PARITY_DATA_FILE = path.join(ROOT_DIR, '.parity-check-data.json');
const EXCLUSIONS_FILE = path.join(ROOT_DIR, '.parity-check-exclusions.json');
const GITHUB_LABEL = 'parity-check';

/**
 * Upstream sources this script tracks parity against. Each source is
 * diffed independently: its own component list, its own commit/version
 * tracking, its own report section and (optionally) its own GitHub issues.
 *
 * `id` is the key used for `.parity-check-data.json`'s `sources` object,
 * for the `--source` CLI flag, and as a component-name namespace, so it
 * must be stable once a source has run at least once.
 *
 * `createIssues` is a per-source kill switch on top of the global
 * CREATE_ISSUES/--create-issues flag - both must allow issue creation for
 * a given source to actually file issues. `carbon-ai-chat` started with
 * this off while there wasn't a single Ember component under that
 * namespace (every upstream component would've shown up as "missing" and
 * a live run would've immediately opened ~20 issues); now that `Launcher`
 * and `ChatShell` have landed (see AGENTS.md's "Porting Carbon AI Chat"
 * section) it's on, and the next live run will open issues for the
 * remaining ~18 still-unported components.
 */
const SOURCES = [
  {
    id: 'react',
    label: 'Carbon React',
    owner: 'carbon-design-system',
    repo: 'carbon',
    componentsPath: 'packages/react/src/components',
    excludeDirs: [],
    // The check compares with the release pnpm-workspace.yaml's catalog
    // pins, as dom-parity and the args check do. @carbon/react 1.N.P is
    // tagged v11.N.P.
    pinnedPackage: '@carbon/react',
    releaseTag: (version) => `v11.${version.split('.').slice(1).join('.')}`,
    // Only the folders this file exports from are released components; the
    // rest are internal, or wait for v12 (IBM Products' components). A folder
    // our barrel implements anyway, such as SidePanel, is still tracked.
    exportsFile: 'packages/react/src/index.ts',
    // The barrel whose exports count as this source's Ember components.
    barrel: 'carbon-components-ember/src/components.ts',
    storybookIndexUrl: REACT_INDEX_URL,
    storybookBaseUrl: 'https://react.carbondesignsystem.com/',
    issueTitlePrefix: '[Parity Check]',
    createIssues: true,
    // The Ember side of this addon is a 1:1 mirror of this source (it's
    // the original, and the only one with any implemented components so
    // far), so "components exported from Ember but not in this source"
    // is a meaningful signal.
    trackExtra: true,
    // React's upstream directory names are already PascalCase and match
    // the Ember export names 1:1, except a directory of several components,
    // tracked through one of them.
    nameToEmberExport: (name) =>
      ({
        Notification: 'ToastNotification',
        StructuredList: 'StructuredListWrapper',
        UIShell: 'Header',
      })[name] ?? name,
  },
  {
    id: 'carbon-ai-chat',
    label: 'Carbon AI Chat',
    owner: 'carbon-design-system',
    repo: 'carbon-ai-chat',
    // The reusable, framework-agnostic Lit widget library - the actual
    // Ember port target. Deliberately NOT packages/ai-chat/src/chat/**,
    // which is the React application's own internal component tree (state
    // machine, views) rather than a reusable component surface, and NOT
    // the web-component shell, which mounts React into shadow DOM rather
    // than providing a framework-native implementation to port.
    componentsPath: 'packages/ai-chat-components/src/components',
    // Not a component - a shared-code folder alongside the real widgets.
    excludeDirs: ['shared'],
    // The repo's releases are the React shell's; this package has its own tags.
    pinnedPackage: '@carbon/ai-chat-components',
    releaseTag: (version) => `@carbon/ai-chat-components@${version}`,
    // Its components' styles live in their src/*.scss, which our port
    // follows by hand, so a change to them counts.
    styles: true,
    // AI Chat has its own barrel, like upstream's separate package, so its
    // export names can match upstream's without colliding with React's.
    barrel: 'carbon-components-ember/src/ai-chat.ts',
    storybookIndexUrl: null,
    storybookBaseUrl: null,
    issueTitlePrefix: '[Parity Check][AI Chat]',
    // On since `Launcher` and `ChatShell` landed (AGENTS.md's "Porting
    // Carbon AI Chat"), so the missing components are worth issues.
    createIssues: true,
    // Off: the ai-chat barrel also exports the parts upstream keeps inside
    // its components' folders (e.g. `ChatHistoryPanelItem`), which would
    // all show up as extra.
    trackExtra: false,
    // Upstream directory names are kebab-case (e.g. "chat-shell"); the
    // ai-chat barrel exports them in PascalCase (e.g. "ChatShell"), except
    // a directory of several components, tracked through one of them.
    nameToEmberExport: (name) =>
      ({ 'conversational-search': 'ConversationalSearchShell' })[name] ??
      kebabToPascalCase(name),
  },
];

function getSource(id) {
  const source = SOURCES.find((s) => s.id === id);
  if (!source) {
    throw new Error(
      `Unknown parity source "${id}". Known sources: ${SOURCES.map((s) => s.id).join(', ')}`,
    );
  }
  return source;
}

/**
 * Convert a kebab-case upstream directory name (e.g. "chat-shell") to the
 * PascalCase named export it should correspond to on the Ember side (e.g.
 * "ChatShell").
 */
function kebabToPascalCase(name) {
  return name
    .split('-')
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join('');
}

// Initialize Octokit
const octokit = new Octokit({
  auth: process.env.GITHUB_TOKEN || process.env.GH_TOKEN,
});
// GitHub deprecates creating issues on the default API version, 2022-11-28.
octokit.hook.before('request', (options) => {
  options.headers['x-github-api-version'] = '2026-03-10';
});

/**
 * The exact version pnpm-workspace.yaml's catalogs pin `pkg` to.
 */
export function pinnedVersion(workspaceYaml, pkg) {
  const name = pkg.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  return (
    workspaceYaml.match(
      new RegExp(`^\\s+'${name}':\\s*(\\d+\\.\\d+\\.\\d+)\\s*$`, 'm'),
    )?.[1] ?? null
  );
}

/**
 * The component folders an index module exports from, leaving out the
 * exports it has commented out.
 */
export function exportedFolders(indexSource) {
  const folders = new Set();
  for (const line of indexSource.split('\n')) {
    if (/^\s*\/\//.test(line)) continue;
    for (const [, folder] of line.matchAll(/from '\.\/components\/(\w+)/g)) {
      folders.add(folder);
    }
  }
  return folders;
}

/**
 * Whether a file in a component's folder is part of what the component
 * renders or does, rather than its tests, stories, docs or story styles.
 * Stylesheets count only with `styles`.
 */
export function isSourceFile(file, { styles = false } = {}) {
  return (
    (styles ? /\.([jt]sx?|scss)$/ : /\.[jt]sx?$/).test(file) &&
    !/(^|\/)(__tests__|__snapshots__|__stories__|__story__|_story-assets|stories|docs|examples)\//.test(
      file,
    ) &&
    !/[-.](test|spec|stories|story|figma|e2e)(\.internal)?\.([jt]sx?|scss)$/.test(
      file,
    ) &&
    !/(^|\/)(test-helpers\.[jt]sx?|story\.scss)$/.test(file)
  );
}

/**
 * The commit a component was last synced with. One with no record yet, or
 * one from before syncs were recorded ('N/A'), counts from the release the
 * data was last checked against, so changes since then aren't skipped when
 * the pin has moved.
 */
export function syncBaseline(stored, lastCheckedSHA, releaseSHA) {
  return stored && stored !== 'N/A' ? stored : (lastCheckedSHA ?? releaseSHA);
}

/**
 * The components to file an "Investigate" issue for: the missing ones when
 * the release changed, otherwise the missing ones new since the last check.
 * One whose exclusion we drop on building it is new too, but not missing.
 */
export function componentsToInvestigate(comparison, versionChanged) {
  return versionChanged
    ? comparison.missing
    : comparison.newComponents.filter((c) => comparison.missing.includes(c));
}

/**
 * A source's data with `names` synced with the release at `sha`: their
 * upstream changes are recorded as ported, and they're off the last check's
 * outdated list.
 */
export function markSynced(sourceData, names, sha) {
  const componentMetadata = { ...sourceData.componentMetadata };

  for (const name of names) {
    componentMetadata[name] = {
      ...componentMetadata[name],
      lastSyncedCommit: sha,
      changedFiles: [],
    };
  }

  const outdated = sourceData.components?.outdated?.filter(
    (name) => !names.includes(name),
  );

  return {
    ...sourceData,
    componentMetadata,
    ...(outdated && { components: { ...sourceData.components, outdated } }),
  };
}

/**
 * The source files that differ between two listings of a components
 * folder (`{ path, sha }` blobs, paths relative to the folder), by
 * component.
 */
export function changedSourceFiles(before, after, options) {
  const index = (files) =>
    new Map(
      files
        .filter((f) => isSourceFile(f.path, options))
        .map((f) => [f.path, f.sha]),
    );
  const old = index(before);
  const current = index(after);
  const changed = {};
  for (const file of new Set([...old.keys(), ...current.keys()])) {
    if (old.get(file) === current.get(file)) continue;
    (changed[file.split('/')[0]] ??= []).push(file);
  }
  return changed;
}

/**
 * The release dom-parity and the args check compare with: the version
 * pnpm-workspace.yaml's catalog pins the source's package to.
 */
async function fetchPinnedRelease(source) {
  const workspace = await fs.readFile(
    path.join(ROOT_DIR, 'pnpm-workspace.yaml'),
    'utf-8',
  );
  const version = pinnedVersion(workspace, source.pinnedPackage);
  if (!version) {
    throw new Error(
      `pnpm-workspace.yaml pins no exact version of ${source.pinnedPackage}`,
    );
  }
  const tag = source.releaseTag(version);
  const repo = { owner: source.owner, repo: source.repo };
  const { data: ref } = await octokit.git.getRef({
    ...repo,
    ref: `tags/${tag}`,
  });
  let sha = ref.object.sha;
  // An annotated tag points at a tag object, which points at the commit.
  if (ref.object.type === 'tag') {
    const { data } = await octokit.git.getTag({ ...repo, tag_sha: sha });
    sha = data.object.sha;
  }
  return { ...(await fetchCommit(source, sha)), tag, version };
}

const commits = new Map();

/**
 * A commit's SHA, date and subject.
 */
function fetchCommit(source, sha) {
  const key = `${source.id}:${sha}`;
  if (!commits.has(key)) {
    commits.set(
      key,
      octokit.git
        .getCommit({ owner: source.owner, repo: source.repo, commit_sha: sha })
        .then(({ data }) => ({
          sha,
          date: data.committer.date,
          message: data.message.split('\n')[0],
        })),
    );
  }
  return commits.get(key);
}

const trees = new Map();

/**
 * Every file under the source's components folder at a commit, as
 * `{ path, sha }` with paths relative to the folder.
 */
function fetchComponentFiles(source, sha) {
  const key = `${source.id}:${sha}`;
  if (!trees.has(key)) {
    trees.set(
      key,
      octokit.git
        .getTree({
          owner: source.owner,
          repo: source.repo,
          tree_sha: `${sha}:${source.componentsPath}`,
          recursive: 'true',
        })
        .then(({ data }) => {
          if (data.truncated) {
            throw new Error(
              `GitHub truncated ${source.componentsPath} at ${sha}, so changes can't be compared`,
            );
          }
          return data.tree
            .filter((entry) => entry.type === 'blob')
            .map((entry) => ({ path: entry.path, sha: entry.sha }));
        }),
    );
  }
  return trees.get(key);
}

/**
 * The source files of `component` that changed between the release it was
 * last synced with and the pinned one. A sync recorded after the pinned
 * release counts as up to date.
 */
async function fetchComponentChanges(source, component, syncedSHA, release) {
  if (syncedSHA === release.sha) return [];
  const synced = await fetchCommit(source, syncedSHA);
  if (synced.date >= release.date) return [];
  const changed = changedSourceFiles(
    await fetchComponentFiles(source, syncedSHA),
    await fetchComponentFiles(source, release.sha),
    { styles: source.styles },
  );
  return changed[component] ?? [];
}

/**
 * A source's component folders at a release. For a source with an
 * `exportsFile`, only the folders it exports from count, and those our
 * barrel implements anyway.
 */
async function fetchUpstreamComponents(source, release, emberComponents) {
  const repo = { owner: source.owner, repo: source.repo, ref: release.tag };
  const { data } = await octokit.repos.getContent({
    ...repo,
    path: source.componentsPath,
  });
  let folders = data
    .filter(
      (item) => item.type === 'dir' && !source.excludeDirs?.includes(item.name),
    )
    .map((item) => item.name);

  if (source.exportsFile) {
    const { data: index } = await octokit.repos.getContent({
      ...repo,
      path: source.exportsFile,
      mediaType: { format: 'raw' },
    });
    const exported = exportedFolders(index);
    folders = folders.filter(
      (folder) =>
        exported.has(folder) ||
        emberComponents.includes(source.nameToEmberExport(folder)),
    );
  }

  return folders.sort();
}

/**
 * Get a source's Ember components from its barrel (`source.barrel`).
 */
async function getEmberComponents(source) {
  try {
    const indexPath = path.join(ROOT_DIR, source.barrel);
    const content = await fs.readFile(indexPath, 'utf-8');

    // Match export statements
    // Components can export named helpers next to their default (e.g.
    // `export { default as Icon, registerIcon }`), so don't require `}` right
    // after the name.
    const exportRegex = /export\s*\{\s*default\s+as\s+(\w+)\s*[,}]/g;
    const components = [];
    let match;

    while ((match = exportRegex.exec(content)) !== null) {
      components.push(match[1]);
    }

    return components.sort();
  } catch (error) {
    console.error('Error reading Ember components:', error.message);
    return [];
  }
}

/**
 * Load previous parity check data. Old (pre-multi-source) files only have
 * the top-level `lastCheckedVersion`/`components`/`componentMetadata`
 * shape, keyed implicitly to what is now the `react` source. This script
 * keeps writing those top-level fields on every save (mirroring `react`)
 * so nothing reading the legacy shape needs to change - but on the way
 * *in*, an old file has no `sources.react` yet, and without migrating it
 * here `runSource('react', ...)` would see `previousSourceData = {}`,
 * treat every run as a first run (re-fetching "Never" as the last
 * checked version), and both re-file "Investigate" issues for components
 * whose issues were already closed and wipe every component's
 * `lastSyncedCommit` back to 'N/A'. Synthesize `sources.react` from the
 * legacy fields once, the first time this runs against an old file.
 */
async function loadParityData() {
  try {
    const content = await fs.readFile(PARITY_DATA_FILE, 'utf-8');
    const data = JSON.parse(content);
    if (!data.sources) data.sources = {};
    if (!data.sources.react && data.lastCheckedVersion) {
      data.sources.react = {
        lastCheckedVersion: data.lastCheckedVersion,
        lastCheckedCommitSHA: data.lastCheckedCommitSHA,
        lastCheckedCommitDate: data.lastCheckedCommitDate,
        lastCheckDate: data.lastCheckDate,
        // Legacy shape stored the upstream component list as
        // `components.react`; the new shape calls it `components.upstream`.
        components: { ...data.components, upstream: data.components?.react },
        componentMetadata: data.componentMetadata ?? {},
      };
    }
    return data;
  } catch {
    return {
      lastCheckedVersion: null,
      lastCheckDate: null,
      components: {},
      componentMetadata: {},
      sources: {},
    };
  }
}

/**
 * Save parity check data
 */
async function saveParityData(data) {
  await fs.writeFile(PARITY_DATA_FILE, `${JSON.stringify(data, null, 2)}\n`);
}

/**
 * Load component exclusions (upstream components intentionally not
 * tracked for parity). Shared across all sources: upstream naming
 * conventions don't currently overlap (PascalCase React component
 * directories vs. kebab-case carbon-ai-chat ones), so a single flat map
 * keyed by component name is sufficient without a source prefix.
 */
async function loadExclusions() {
  try {
    const content = await fs.readFile(EXCLUSIONS_FILE, 'utf-8');
    return JSON.parse(content);
  } catch {
    return {};
  }
}

/**
 * Save component exclusions
 */
async function saveExclusions(exclusions) {
  await fs.writeFile(
    EXCLUSIONS_FILE,
    `${JSON.stringify(exclusions, null, 2)}\n`,
  );
}

/**
 * Exclude a component from parity tracking (e.g. it doesn't make sense in an
 * Ember context, or it's actually part of another already-implemented component).
 * Excluded components are dropped before comparison, so they never show up in
 * .parity-check-data.json or PARITY_REPORT.md. If an issue number is given, the
 * corresponding parity-check issue is commented on and closed.
 */
async function excludeComponent(componentName, reason, issueNumber) {
  if (!reason) {
    console.error('Error: --reason is required when excluding a component');
    process.exit(1);
  }

  const exclusions = await loadExclusions();
  exclusions[componentName] = {
    reason,
    excludedAt: new Date().toISOString(),
    issue: issueNumber || null,
  };
  await saveExclusions(exclusions);
  console.log(`Excluded ${componentName} from parity tracking: ${reason}`);

  if (issueNumber) {
    const [owner, repo] = process.env.GITHUB_REPOSITORY?.split('/') || ['', ''];
    if (owner && repo) {
      try {
        await octokit.issues.createComment({
          owner,
          repo,
          issue_number: Number(issueNumber),
          body: `Excluded \`${componentName}\` from parity tracking.\n\n**Reason**: ${reason}\n\nIt will no longer appear in \`.parity-check-data.json\` or \`PARITY_REPORT.md\`.`,
        });
        await octokit.issues.update({
          owner,
          repo,
          issue_number: Number(issueNumber),
          state: 'closed',
          labels: [GITHUB_LABEL, 'wontfix'],
        });
        console.log(`Closed issue #${issueNumber} with exclusion reason.`);
      } catch (error) {
        console.error(`Error updating issue #${issueNumber}:`, error.message);
      }
    }
  }
}

/**
 * Remove a component exclusion, restoring it to parity tracking
 */
async function includeComponent(componentName) {
  const exclusions = await loadExclusions();
  if (!(componentName in exclusions)) {
    console.log(`${componentName} is not excluded.`);
    return;
  }
  delete exclusions[componentName];
  await saveExclusions(exclusions);
  console.log(
    `Removed exclusion for ${componentName}. It will be tracked again.`,
  );
}

/**
 * Compare component lists and identify changes for a single source
 */
async function compareComponents(
  source,
  upstreamComponents,
  emberComponents,
  previousSourceData,
  release,
) {
  const missing = upstreamComponents.filter(
    (c) => !emberComponents.includes(source.nameToEmberExport(c)),
  );
  const implemented = upstreamComponents.filter((c) =>
    emberComponents.includes(source.nameToEmberExport(c)),
  );
  // Only for sources with `trackExtra` (see each source's config).
  const extra = source.trackExtra
    ? emberComponents.filter((c) => !upstreamComponents.includes(c))
    : [];

  // Identify new components since last check
  const newComponents = [];
  if (previousSourceData.components?.upstream) {
    newComponents.push(
      ...upstreamComponents.filter(
        (c) => !previousSourceData.components.upstream.includes(c),
      ),
    );
  }

  // Implemented components whose source changed between the release they
  // were last synced with and the pinned one.
  const outdatedComponents = [];
  const componentMetadata = {};

  console.log(`\nChecking for component updates (${source.label})...`);

  for (const component of implemented) {
    const lastSyncedSHA = syncBaseline(
      previousSourceData.componentMetadata?.[component]?.lastSyncedCommit,
      previousSourceData.lastCheckedCommitSHA,
      release.sha,
    );
    const changedFiles = await fetchComponentChanges(
      source,
      component,
      lastSyncedSHA,
      release,
    );

    componentMetadata[component] = {
      lastCheckedCommit: release.sha,
      lastSyncedCommit: lastSyncedSHA,
      changedFiles,
    };

    if (changedFiles.length > 0) {
      outdatedComponents.push({
        name: component,
        lastSyncedSHA,
        changedFiles,
      });
      console.log(
        `  ⚠️  ${component}: ${changedFiles.length} source files changed since last sync`,
      );
    }
  }

  return {
    missing,
    implemented,
    extra,
    newComponents,
    outdatedComponents,
    componentMetadata,
    parity:
      upstreamComponents.length > 0
        ? Math.round((implemented.length / upstreamComponents.length) * 100)
        : 0,
  };
}

/**
 * Fetch the titles of all open issues carrying the parity-check label,
 * paginating through the full result set (listForRepo defaults to 30
 * per page, and issues are returned newest-first, so relying on a
 * single page misses older open issues and causes duplicate creation).
 */
async function fetchOpenParityIssueTitles(owner, repo) {
  const issues = await octokit.paginate(octokit.issues.listForRepo, {
    owner,
    repo,
    labels: GITHUB_LABEL,
    state: 'open',
    per_page: 100,
  });

  return new Set(issues.map((issue) => issue.title));
}

/**
 * Create GitHub issue for a missing component
 */
async function createGitHubIssue(
  source,
  componentName,
  release,
  existingTitles,
) {
  const [owner, repo] = process.env.GITHUB_REPOSITORY?.split('/') || ['', ''];

  if (!owner || !repo) {
    console.log(
      `Would create issue for: ${componentName} (no GITHUB_REPOSITORY set)`,
    );
    return null;
  }

  const title = `${source.issueTitlePrefix} Investigate ${componentName} component`;
  const storybookLine = source.storybookBaseUrl
    ? `- [ ] Check Storybook examples: ${source.storybookBaseUrl}?path=/docs/components-${componentName.toLowerCase()}--overview\n`
    : '';
  const storybookResource = source.storybookBaseUrl
    ? `- [Storybook Documentation](${source.storybookBaseUrl})\n`
    : '';
  const body = `## Component Parity Investigation

**Source**: ${source.label} (${source.owner}/${source.repo})
**Component**: ${componentName}
**Version**: ${release.tag}
**Commit**: ${release.sha.substring(0, 7)}
**Status**: Missing in Ember implementation

### Investigation Tasks

- [ ] Review upstream implementation: https://github.com/${source.owner}/${source.repo}/tree/${release.sha}/${source.componentsPath}/${componentName}
${storybookLine}- [ ] Document component API (props, events, variants)
- [ ] Assess implementation complexity
- [ ] Determine priority (High/Medium/Low)
- [ ] Create implementation plan or decide to skip

### Resources

- [Upstream Component](https://github.com/${source.owner}/${source.repo}/tree/${release.sha}/${source.componentsPath}/${componentName})
${storybookResource}- [${source.label}](https://github.com/${source.owner}/${source.repo})

---
*Auto-generated by parity-check script on ${new Date().toISOString()}*
`;

  try {
    if (existingTitles.has(title)) {
      console.log(`Issue for ${componentName} already exists, skipping...`);
      return null;
    }

    const { data: issue } = await octokit.issues.create({
      owner,
      repo,
      title,
      body,
      labels: [GITHUB_LABEL, 'enhancement'],
    });

    console.log(`Created issue #${issue.number} for ${componentName}`);
    existingTitles.add(title);
    return issue;
  } catch (error) {
    console.error(`Error creating issue for ${componentName}:`, error.message);
    return null;
  }
}

/**
 * Create GitHub issue for an outdated component
 */
async function createOutdatedComponentIssue(
  source,
  componentInfo,
  release,
  existingTitles,
) {
  const [owner, repo] = process.env.GITHUB_REPOSITORY?.split('/') || ['', ''];

  if (!owner || !repo) {
    console.log(
      `Would create issue for outdated: ${componentInfo.name} (no GITHUB_REPOSITORY set)`,
    );
    return null;
  }

  const title = `${source.issueTitlePrefix} Update ${componentInfo.name} component`;

  const folder = `${source.componentsPath}/${componentInfo.name}`;
  const filesList = componentInfo.changedFiles
    .map(
      (file) =>
        `- [\`${file}\`](https://github.com/${source.owner}/${source.repo}/blob/${release.sha}/${source.componentsPath}/${file})`,
    )
    .join('\n');

  const body = `## Component Update Required

**Source**: ${source.label} (${source.owner}/${source.repo})
**Component**: ${componentInfo.name}
**Version**: ${release.tag}
**Last Synced**: ${componentInfo.lastSyncedSHA.substring(0, 7)}
**Changes Detected**: ${componentInfo.changedFiles.length} source files changed since the last sync (tests, stories and docs don't count)

### Changed Source Files

${filesList}

[All changes since the last sync](https://github.com/${source.owner}/${source.repo}/compare/${componentInfo.lastSyncedSHA}...${release.sha})

### Investigation Tasks

- [ ] Review recent changes in upstream implementation
- [ ] Compare with current Ember implementation
- [ ] Identify new props, features, or bug fixes
- [ ] Update Ember component to match
- [ ] Update tests
- [ ] Update documentation

### Resources

- [Upstream Component](https://github.com/${source.owner}/${source.repo}/tree/${release.sha}/${folder})
- [Component Commits](https://github.com/${source.owner}/${source.repo}/commits/${release.sha}/${folder})
- [${source.label}](https://github.com/${source.owner}/${source.repo})

---
*Auto-generated by parity-check script on ${new Date().toISOString()}*
`;

  try {
    if (existingTitles.has(title)) {
      console.log(
        `Update issue for ${componentInfo.name} already exists, skipping...`,
      );
      return null;
    }

    const { data: issue } = await octokit.issues.create({
      owner,
      repo,
      title,
      body,
      labels: [GITHUB_LABEL, 'enhancement', 'needs-update'],
    });

    console.log(
      `Created update issue #${issue.number} for ${componentInfo.name}`,
    );
    existingTitles.add(title);
    return issue;
  } catch (error) {
    console.error(
      `Error creating update issue for ${componentInfo.name}:`,
      error.message,
    );
    return null;
  }
}

/**
 * Generate the parity report section for a single source
 */
function generateReportSection(source, comparison, release) {
  return `# ${source.label} Parity Report
Generated: ${new Date().toISOString()}
Upstream: ${source.owner}/${source.repo}
Version: ${release.tag} (pinned)
Commit: ${release.sha.substring(0, 7)} (${release.date})

## Summary
- Total Upstream Components: ${comparison.implemented.length + comparison.missing.length}${
    source.trackExtra
      ? `
- Total Ember Components (in this namespace): ${comparison.implemented.length + comparison.extra.length}`
      : ''
  }
- Parity: ${comparison.parity}%
- Outdated Components: ${comparison.outdatedComponents?.length || 0}
- Issue creation for this source: ${source.createIssues ? 'enabled' : 'disabled (report-only)'}

## Missing in Ember (${comparison.missing.length})
${comparison.missing.map((c) => `- [ ] ${c}`).join('\n')}

## Implemented in Both (${comparison.implemented.length})
${comparison.implemented.map((c) => `- [x] ${c}`).join('\n')}

${
  comparison.outdatedComponents && comparison.outdatedComponents.length > 0
    ? `
## Outdated Components (${comparison.outdatedComponents.length})
These components exist in Ember but have updates upstream that need to be synced:

${comparison.outdatedComponents.map((c) => `- [ ] ${c.name} (${c.changedFiles.length} source files)`).join('\n')}
`
    : ''
}

${
  source.trackExtra
    ? `
## Ember-Specific (${comparison.extra.length})
${comparison.extra.map((c) => `- ${c}`).join('\n')}
`
    : ''
}
${
  comparison.newComponents.length > 0
    ? `
## New Components Since Last Check (${comparison.newComponents.length})
${comparison.newComponents.map((c) => `- ${c}`).join('\n')}
`
    : ''
}
`;
}

/**
 * Write the combined parity report (one section per source) to disk
 */
async function generateReport(sections) {
  const report = sections.join('\n---\n\n');
  const reportPath = path.join(ROOT_DIR, 'PARITY_REPORT.md');
  await fs.writeFile(reportPath, report);
  console.log(`Report generated: PARITY_REPORT.md`);
  return report;
}

/**
 * Mark components as synced with the pinned release
 */
async function markComponentsSynced(componentNames, sourceId) {
  const source = getSource(sourceId);
  const previousData = await loadParityData();
  const release = await fetchPinnedRelease(source);
  const sourceData = markSynced(
    previousData.sources?.[source.id] || {},
    componentNames,
    release.sha,
  );
  const upstream = sourceData.components?.upstream;

  for (const componentName of componentNames) {
    if (upstream && !upstream.includes(componentName)) {
      console.log(
        `⚠️  ${componentName} isn't in the last check's ${source.label} components`,
      );
    }
  }

  previousData.sources[source.id] = sourceData;
  if (source.id === 'react') {
    // Legacy top-level mirror, see loadParityData()
    previousData.componentMetadata = sourceData.componentMetadata;
    if (sourceData.components?.outdated && previousData.components) {
      previousData.components.outdated = sourceData.components.outdated;
    }
  }
  await saveParityData(previousData);
  console.log(`✅ Marked as synced with ${release.tag}:`);
  componentNames.forEach((name) => console.log(`   - ${name}`));
}

/**
 * Get the value following a CLI flag, e.g. getArgValue('--reason')
 */
function getArgValue(flag) {
  const index = process.argv.indexOf(flag);
  return index !== -1 ? process.argv[index + 1] : undefined;
}

/**
 * Run the full fetch/compare/report/issue-creation pipeline for one source
 */
async function runSource(source, exclusions) {
  console.log(`\n\n=== ${source.label} (${source.owner}/${source.repo}) ===\n`);

  const previousData = await loadParityData();
  const previousSourceData = previousData.sources?.[source.id] || {};

  console.log(
    `Last checked version: ${previousSourceData.lastCheckedVersion || 'Never'}`,
  );
  console.log(
    `Last checked commit: ${previousSourceData.lastCheckedCommitSHA?.substring(0, 7) || 'Never'}`,
  );

  const release = await fetchPinnedRelease(source);
  console.log(
    `Pinned release: ${release.tag} (${release.sha.substring(0, 7)}, ${release.date})\n`,
  );

  const emberComponents = await getEmberComponents(source);

  console.log(`Fetching ${source.label} components from GitHub...`);
  const upstreamDirComponents = await fetchUpstreamComponents(
    source,
    release,
    emberComponents,
  );
  console.log(`Found ${upstreamDirComponents.length} components`);

  // Storybook pages aren't a component list (they include groupings such as
  // "Fluid Components"), so the stories are compared on their own.
  let stories;
  if (source.storybookIndexUrl) {
    try {
      stories = compareStories(
        await loadIndex(source.storybookIndexUrl),
        await loadIndex(process.env.EMBER_STORYBOOK_INDEX ?? EMBER_INDEX_URL),
      );
      console.log(
        `Matched ${stories.matched} of ${stories.total} Storybook stories`,
      );
    } catch (error) {
      console.error(`Error comparing Storybook stories: ${error.message}`);
    }
  }
  const mergedUpstreamComponents = [...upstreamDirComponents].sort();
  console.log(
    `Total unique ${source.label} components: ${mergedUpstreamComponents.length}`,
  );

  const excludedNames = Object.keys(exclusions);
  const allUpstreamComponents = mergedUpstreamComponents.filter(
    (c) => !excludedNames.includes(c),
  );
  if (excludedNames.length > 0) {
    console.log(
      `Excluding ${excludedNames.length} component(s) from tracking: ${excludedNames.join(', ')}`,
    );
  }

  const comparison = await compareComponents(
    source,
    allUpstreamComponents,
    emberComponents,
    {
      ...previousSourceData,
      components: { upstream: previousSourceData.components?.upstream },
    },
    release,
  );

  console.log(`\n=== ${source.label} Comparison Results ===`);
  console.log(`Parity: ${comparison.parity}%`);
  console.log(`Missing: ${comparison.missing.length}`);
  console.log(`Implemented: ${comparison.implemented.length}`);
  console.log(`Outdated: ${comparison.outdatedComponents?.length || 0}`);
  console.log(`Ember-specific: ${comparison.extra.length}`);
  console.log(`New since last check: ${comparison.newComponents.length}\n`);

  const versionChanged = previousSourceData.lastCheckedVersion !== release.tag;
  const globalCreateIssues =
    process.env.CREATE_ISSUES === 'true' ||
    process.argv.includes('--create-issues');
  const shouldCreateIssues = globalCreateIssues && source.createIssues;

  if (globalCreateIssues && !source.createIssues) {
    console.log(
      `Issue creation requested but disabled for source "${source.id}" (createIssues: false) - report-only.`,
    );
  }

  if (shouldCreateIssues) {
    console.log(`\n=== Creating GitHub Issues (${source.label}) ===`);

    const [owner, repo] = process.env.GITHUB_REPOSITORY?.split('/') || ['', ''];
    const existingTitles =
      owner && repo ? await fetchOpenParityIssueTitles(owner, repo) : new Set();

    const investigate = componentsToInvestigate(comparison, versionChanged);

    if (investigate.length > 0) {
      console.log(
        `Creating issues for ${investigate.length} missing components...`,
      );
      for (const component of investigate) {
        await createGitHubIssue(source, component, release, existingTitles);
        await new Promise((resolve) => setTimeout(resolve, 1000));
      }
    }

    if (
      comparison.outdatedComponents &&
      comparison.outdatedComponents.length > 0
    ) {
      console.log(
        `Creating issues for ${comparison.outdatedComponents.length} outdated components...`,
      );
      for (const componentInfo of comparison.outdatedComponents) {
        await createOutdatedComponentIssue(
          source,
          componentInfo,
          release,
          existingTitles,
        );
        await new Promise((resolve) => setTimeout(resolve, 1000));
      }
    }
  }

  const newSourceData = {
    lastCheckedVersion: release.tag,
    lastCheckedCommitSHA: release.sha,
    lastCheckedCommitDate: release.date,
    lastCheckDate: new Date().toISOString(),
    components: {
      upstream: allUpstreamComponents,
      ember: emberComponents,
      missing: comparison.missing,
      implemented: comparison.implemented,
      outdated: comparison.outdatedComponents?.map((c) => c.name) || [],
    },
    componentMetadata: comparison.componentMetadata || {},
    ...(stories && {
      stories: {
        matched: stories.matched,
        total: stories.total,
        missing: Object.fromEntries(
          stories.pages
            .filter((page) => page.missing.length)
            .map((page) => [page.title, page.missing]),
        ),
      },
    }),
  };

  return {
    source,
    comparison,
    newSourceData,
    reportSection:
      generateReportSection(source, comparison, release) +
      (stories ? `\n${storyReport(stories)}` : ''),
  };
}

/**
 * Main execution
 */
async function main() {
  const sourceIdArg = getArgValue('--source');
  const sourceId = sourceIdArg || 'react';

  // Check for --mark-synced flag
  const markSyncedIndex = process.argv.indexOf('--mark-synced');
  if (markSyncedIndex !== -1 && process.argv[markSyncedIndex + 1]) {
    const components = process.argv[markSyncedIndex + 1]
      .split(',')
      .map((s) => s.trim());
    await markComponentsSynced(components, sourceId);
    return;
  }

  // Check for --exclude flag: exclude a component from parity tracking
  const excludeName = getArgValue('--exclude');
  if (excludeName) {
    await excludeComponent(
      excludeName,
      getArgValue('--reason'),
      getArgValue('--issue'),
    );
    return;
  }

  // Check for --include flag: undo a previous exclusion
  const includeName = getArgValue('--include');
  if (includeName) {
    await includeComponent(includeName);
    return;
  }

  // Check for --list-exclusions flag
  if (process.argv.includes('--list-exclusions')) {
    const exclusions = await loadExclusions();
    const names = Object.keys(exclusions);
    if (names.length === 0) {
      console.log('No components are excluded.');
    } else {
      console.log('Excluded components:');
      names.forEach((name) =>
        console.log(`  - ${name}: ${exclusions[name].reason}`),
      );
    }
    return;
  }

  console.log('Starting Carbon Components Parity Check...');

  const sourcesToRun = sourceIdArg ? [getSource(sourceIdArg)] : SOURCES;

  const previousData = await loadParityData();
  const exclusions = await loadExclusions();

  const results = [];
  for (const source of sourcesToRun) {
    results.push(await runSource(source, exclusions));
  }

  await generateReport(results.map((r) => r.reportSection));

  const sources = { ...previousData.sources };
  for (const result of results) {
    sources[result.source.id] = result.newSourceData;
  }

  const reactResult = results.find((r) => r.source.id === 'react');

  const newData = {
    // Legacy top-level shape, mirroring the `react` source, kept for
    // backward compatibility with anything still reading the pre-multi-
    // source file layout (see loadParityData()).
    lastCheckedVersion:
      reactResult?.newSourceData.lastCheckedVersion ??
      previousData.lastCheckedVersion,
    lastCheckedCommitSHA:
      reactResult?.newSourceData.lastCheckedCommitSHA ??
      previousData.lastCheckedCommitSHA,
    lastCheckedCommitDate:
      reactResult?.newSourceData.lastCheckedCommitDate ??
      previousData.lastCheckedCommitDate,
    lastCheckDate: new Date().toISOString(),
    components: reactResult
      ? {
          react: reactResult.newSourceData.components.upstream,
          ember: reactResult.newSourceData.components.ember,
          missing: reactResult.newSourceData.components.missing,
          implemented: reactResult.newSourceData.components.implemented,
          outdated: reactResult.newSourceData.components.outdated,
        }
      : previousData.components,
    componentMetadata:
      reactResult?.newSourceData.componentMetadata ??
      previousData.componentMetadata,
    sources,
  };

  await saveParityData(newData);
  console.log('\nParity check data saved.');
  console.log('Done!');
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  main().catch((error) => {
    console.error('Fatal error:', error);
    process.exit(1);
  });
}
