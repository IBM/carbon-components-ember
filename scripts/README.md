# Scripts

This directory contains utility scripts for maintaining the carbon-components-ember project.

## Parity Check Scripts

### parity-check.mjs

Automated script that compares carbon-components-ember with one or more upstream
Carbon repositories to identify missing components. It tracks multiple **sources**
independently (see the `SOURCES` array at the top of the script):

- `react` - Carbon React (`carbon-design-system/carbon`, `packages/react/src/components`). Issue creation enabled.
- `carbon-ai-chat` - Carbon AI Chat (`carbon-design-system/carbon-ai-chat`, `packages/ai-chat-components/src/components` - the reusable Lit widget library, i.e. the actual Ember port target, not the React application internals or the web-component shell). Issue creation enabled.

**Usage:**

```bash
pnpm install                                      # from the repo root; scripts/ is a workspace package
cd scripts
pnpm check-parity                                 # all sources, report-only unless CREATE_ISSUES=true
node parity-check.mjs --source carbon-ai-chat                          # run just one source
node parity-check.mjs --source carbon-ai-chat --mark-synced Launcher   # source-scoped CLI flags
```

**Features:**

- Compares with the release `pnpm-workspace.yaml`'s catalog pins, as dom-parity and the args check do: `@carbon/react` 1.N.P (tagged v11.N.P) and `@carbon/ai-chat-components`. For Carbon React, only the folders `packages/react/src/index.ts` exports from count as components, plus any our barrel implements anyway (SidePanel); the rest are internal or wait for v12.
- Compares each source with its own barrel (`carbon-components-ember/src/components.ts` for Carbon React, `src/ai-chat.ts` for Carbon AI Chat)
- Generates one combined parity report with a section per source (PARITY_REPORT.md)
- Flags a component as outdated when its source files changed between the release it was last synced with and the pinned one. Tests, stories and docs don't count; stylesheets count for Carbon AI Chat, whose components keep their styles in `src/*.scss`.
- Tracks per-source, per-component metadata (`.parity-check-data.json`'s `sources.<id>` object). The legacy top-level `components`/`componentMetadata` fields are kept in sync with the `react` source for backward compatibility.
- Can create GitHub issues for missing and outdated components, gated by both the global `CREATE_ISSUES`/`--create-issues` flag and each source's own `createIssues` setting

**Environment Variables:**

- `GITHUB_TOKEN` - GitHub personal access token (required for API access)
- `CREATE_ISSUES` - Set to 'true' to automatically create issues (default: false; also requires the target source's `createIssues: true`)

**CLI flags:**

- `--source <id>` - scope the run to a single source: the main fetch/compare/report/issue-creation pipeline, as well as `--mark-synced` (default source for that flag: `react`); valid ids are the `id` fields in `SOURCES`. Omit it to run every configured source.
- `--mark-synced Name1,Name2` / `--exclude Name --reason "..."` / `--include Name` / `--list-exclusions` - unchanged, see below (exclusions are a single flat list shared across sources, since upstream naming conventions don't currently collide - PascalCase React directories vs. kebab-case carbon-ai-chat ones)

### story-parity.mjs

Compares our Storybook with [Carbon React's](https://react.carbondesignsystem.com/), story by story. A React story counts as matched when we have a story of the same name on the page with the same title, ignoring case, spaces and punctuation. Deprecated pages and React's visual-snapshot stories aren't tracked (`SKIPPED` lists them, with reasons). Feature Flag pages are, since `FeatureFlags` sets flags for part of the page, and so are hook pages: `ContextMenu` is `useContextMenu`.

```bash
node scripts/story-parity.mjs                                    # against main's deployed Storybook
node scripts/story-parity.mjs --title "Components/Button"        # one page
node scripts/story-parity.mjs --ember carbon-components-ember/storybook-static/index.json   # a local build
node scripts/story-parity.mjs --json                             # for other tools
```

It runs in two places:

- **Every Storybook build** (`docs.yml`): `--summary` writes how many React stories the build matches, and which it gained or lost against main's, to the job summary, and warns about any it lost.
- **The weekly parity check**: `parity-check.mjs` adds a "Stories" section to `PARITY_REPORT.md` and records the matched count and the missing stories per page under `sources.react.stories` in `.parity-check-data.json`. Set `EMBER_STORYBOOK_INDEX` to compare a local build instead of main's.

### docs-parity.mjs

Compares each page of our Storybook with Carbon React's docs page of the same title, at the `@carbon/react` version `pnpm-workspace.yaml` pins:

- **Header links**: the links under the title of React's page, in our page's component description: our source on GitHub, and Carbon's usage guidelines and accessibility pages. It finds them by URL, anywhere in the description, and any link to this repository counts as the source.
- **Stories**: a description for each story React's page shows that we have.
- **Arguments**: a description for each argument, on every page of ours.
- **Pages**: React's docs pages with no stories of their own that we have no page for.

It reads our pages from a Storybook build's `index.json` and component manifest, and React's from `docs-parity-react.json`, which `--update-react` writes from Carbon React's stories and MDX at the pinned tag; it stops if that file is another version's. A page of ours with no entry in the manifest, such as an example's, can't be checked, so that's its gap. React's pages with no MDX file have no header links or text around their stories, so they add nothing to check. It includes the IBM Products components and examples Carbon React moves for v12, which its v11 Storybook leaves out, since we build those as v12 has them. Deprecated and hook pages aren't tracked, as in story parity.

```bash
node scripts/docs-parity.mjs                                  # against main's deployed Storybook
node scripts/docs-parity.mjs --ember http://localhost:6006    # a running Storybook
node scripts/docs-parity.mjs --check --ember carbon-components-ember/storybook-static
node scripts/docs-parity.mjs --update --ember http://localhost:6006   # list the gaps as known
node scripts/docs-parity.mjs --update-react                   # after upgrading @carbon/react
```

Every Storybook build (`docs.yml`) runs `--check`, which fails on gaps that `docs-parity-known-gaps.json` doesn't list, on listed ones that are fixed, and on links in a page's description to files of this repository that don't exist. On main and tags, a failure doesn't stop the deploy.

`pnpm --filter scripts test` runs the tests of both.

### fix-parity-issue.sh

Local script to investigate and fix parity issues using agent.

**Prerequisites:**

- AI agent installed
- [GitHub CLI](https://cli.github.com/) installed (`gh` command)
- Node.js and pnpm
- Playwright (will be installed automatically if missing)

**Usage:**

```bash
./scripts/fix-parity-issue.sh <issue_number>
```

**Example:**

```bash
./scripts/fix-parity-issue.sh 123
```

**What it does:**

1. Fetches issue details from GitHub
2. Extracts component name from issue title
3. Takes screenshot of React Storybook for visual reference
4. Generates context file with investigation tasks
5. Runs agent with structured prompt
6. agent will:
   - Review React implementation
   - Compare with Ember implementation (if exists)
   - Fix discrepancies or implement missing component
   - Create PR and link to issue
   - Add 'preview' label for deployment

**Output:**

- Screenshot: `/tmp/screenshots/<ComponentName>-react.png`
- Context file: `/tmp/component-context-<issue_number>.md`
- agent will create commits and PR automatically

**Tips:**

- Review AGENTS.md for component implementation patterns
- Check .github/workflows/templates/agent-prompt.md for the structured prompt
- The script uses the same prompt template as the automated workflow
- You can modify the prompt template to customize agent's behavior

## Workflow Integration

### Weekly Parity Check (Automated)

The `parity-check-weekly.yml` workflow runs every Monday at 9:00 AM UTC:

- Runs `parity-check.mjs` with `CREATE_ISSUES=true`
- Creates GitHub issues for missing and outdated components
- Uploads parity report as artifact

### Local Development Workflow

1. **Check for missing components:**

   ```bash
   cd scripts
   pnpm check-parity
   cat ../PARITY_REPORT.md
   ```

2. **Pick an issue to work on:**

   ```bash
   gh issue list --label parity-check
   ```

3. **Fix the issue locally:**

   ```bash
   ./scripts/fix-parity-issue.sh <issue_number>
   ```

4. **Review and test:**

   ```bash
   cd carbon-components-ember
   pnpm build
   pnpm test
   ```

5. **Push and create PR:**
   - agent will handle this automatically
   - Or manually: `git push && gh pr create`

## Maintenance

### Updating Dependencies

```bash
pnpm --filter scripts update
```

### Testing Parity Check Locally

```bash
pnpm install
cd scripts
GITHUB_TOKEN=your_token node parity-check.mjs
```

### Marking Components as Synced

After updating Ember components to match React changes, mark them as synced:

```bash
cd scripts
node parity-check.mjs --mark-synced ComponentName
# Or multiple components:
node parity-check.mjs --mark-synced Button,Accordion,DataTable
```

This sets `lastSyncedCommit` to the pinned release's commit, removing them from the "outdated" list. A component with no record yet counts as synced with the pinned release.

### Excluding Components from Parity Tracking

Some React components don't make sense to implement in Ember (a React-only utility/pattern, or a component that's really just a piece of another already-implemented component). Exclude them so they stop showing up as "missing" in `.parity-check-data.json` and `PARITY_REPORT.md`:

```bash
cd scripts
node parity-check.mjs --exclude ComponentName --reason "why this doesn't apply to Ember"
# Also comment on and close the linked issue:
node parity-check.mjs --exclude ComponentName --reason "why this doesn't apply to Ember" --issue 123
```

Exclusions are stored in `.parity-check-exclusions.json` (committed to the repo) and filtered out before any comparison runs, so they never appear in the parity data file or report.

Components that are simply missing from Ember under the _same_ name but exist under a _different_ name should not be excluded - align the Ember name to match React instead.

```bash
# Undo an exclusion:
node parity-check.mjs --include ComponentName

# List current exclusions:
node parity-check.mjs --list-exclusions
```

### How Parity Tracking Works

1. **Release**: each run compares with the release `pnpm-workspace.yaml` pins, so moving the pin (a Carbon upgrade) moves the check.
2. **Components**: the source's component folders at that release, less the exclusions; for Carbon React, only those its index exports from or our barrel implements.
3. **Updates**: for each implemented component, the check compares the folder's source files (not tests, stories or docs) at the release it was last synced with and at the pinned one, from one tree listing per commit. A component with no record yet counts from the release the data was last checked against.
4. **Issues**: missing components get "Investigate" issues, outdated ones "Update" issues listing the changed files and a compare link.
5. **Metadata**: `.parity-check-data.json` stores the checked release and, per component, `lastSyncedCommit` and the changed files.

### Debugging agent Script

Add `set -x` at the top of `fix-parity-issue.sh` to see detailed execution:

```bash
#!/bin/bash
set -x  # Add this line
set -euo pipefail
```

## Related Documentation

- [AGENTS.md](../AGENTS.md) - Component implementation patterns for AI agents
- [.github/workflows/templates/agent-prompt.md](../.github/workflows/templates/agent-prompt.md) - Structured prompt template
