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

- `GITHUB_TOKEN` (or `GH_TOKEN`) - GitHub token. Reading works without one until GitHub's rate limit stops it; creating, commenting on and closing issues needs it.
- `GITHUB_REPOSITORY` - the repository to file issues in, `IBM/carbon-components-ember`. GitHub Actions sets it. Without it, no issue is created, commented on or closed.
- `CREATE_ISSUES` - Set to 'true' to automatically create issues (default: false; also requires the target source's `createIssues: true`)
- `EMBER_STORYBOOK_INDEX` - the Storybook `index.json` to compare stories from, instead of main's
- `TARGET_REPO_PATH` - the checkout to check, instead of the one the script is in

**CLI flags:**

- `--source <id>` - scope the run to a single source: the main fetch/compare/report/issue-creation pipeline, as well as `--mark-synced` (default source for that flag: `react`); valid ids are the `id` fields in `SOURCES`. Omit it to run every configured source.
- `--mark-synced Name1,Name2` / `--exclude Name --reason "..."` / `--include Name` / `--list-exclusions` - unchanged, see below (exclusions are a single flat list shared across sources, since upstream naming conventions don't currently collide - PascalCase React directories vs. kebab-case carbon-ai-chat ones)

### story-parity.mjs

Compares our Storybook with [Carbon React's](https://react.carbondesignsystem.com/), story by story. A React story counts as matched when we have a story of the same name on the page with the same title, ignoring case, spaces and punctuation. `SKIPPED` lists the ones we leave out, with the reason: deprecated pages, React's visual-snapshot stories, and what has no meaning in Ember or waits for Carbon v12. What's reported missing is still to do.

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

React's guidance is the sections of its MDX pages, except those that show a story, which the story's description covers, those named after a prop, which its argument's covers, and those of a few words. The file keeps each one's heading and a fingerprint of its text. Our page needs a section with that heading in its guide (`*.guide.md`), and `--update-react` lists the sections whose text changed, since that's when our guides can fall behind.

```bash
node scripts/docs-parity.mjs                                  # against main's deployed Storybook
node scripts/docs-parity.mjs --ember http://localhost:6006    # a running Storybook
node scripts/docs-parity.mjs --check --ember carbon-components-ember/storybook-static
node scripts/docs-parity.mjs --update --ember http://localhost:6006   # list the gaps as known
node scripts/docs-parity.mjs --update-react                   # after upgrading @carbon/react
```

Every Storybook build (`docs.yml`) runs `--check`, which fails on gaps that `docs-parity-known-gaps.json` doesn't list, on listed ones that are fixed, on links in a page's description or guide to files of this repository that don't exist, and on guides that name an argument or link to a story we don't have. On main and tags, a failure doesn't stop the deploy. A gap we mean to keep goes in the script's `ACCEPTED`, with the reason, and the check fails once it's no longer one.

`pnpm --filter scripts test` runs the tests of all three.

### fix-parity-issue.sh

Has Claude Code work on a parity issue unattended, up to the pull request.

```bash
./scripts/fix-parity-issue.sh 123   # this issue
./scripts/fix-parity-issue.sh       # whatever needs work
```

It runs `claude --dangerously-skip-permissions` in your checkout, where it switches branches, commits, pushes, and writes to issues and pull requests as you. So it only picks issues and reads comments written by you or the `github-actions` bot. An issue whose number you pass can be anyone's; it warns when it's neither's.

It needs `claude`, [`gh`](https://cli.github.com/) (signed in), `jq`, `shuf` (`brew install coreutils` on macOS) and Node.js, and installs Playwright if it's missing.

On a `fix-issue-<number>` branch, it always finishes that issue first. Without an issue number, it reviews an open `parity-check` pull request labeled `review`, else picks a random open `parity-check` issue. With five `parity-check` pull requests open, it starts nothing new.

For an issue, it:

1. creates or checks out `fix-issue-<number>`;
2. takes screenshots of the component's stories in Carbon React's Storybook;
3. starts the agent with the issue, the screenshots and [the prompt template](../.github/workflows/templates/agent-prompt.md);
4. has the diff reviewed, up to five times, and fixes what each review finds;
5. checks that the work is committed, pushed and in a pull request, and finishes what isn't;
6. goes back to `main`, or stays on the branch for the next run if something is left.

Its files (screenshots, context, reviews) go in `scripts/tmp/`.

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

3. **Fix it**, following the [implement-component](../.claude/skills/implement-component/SKILL.md) steps, or have `./scripts/fix-parity-issue.sh <issue_number>` do it.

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
# Also comment on and close the linked issue, with GITHUB_TOKEN set:
GITHUB_REPOSITORY=IBM/carbon-components-ember node parity-check.mjs --exclude ComponentName --reason "why this doesn't apply to Ember" --issue 123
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

### Debugging fix-parity-issue.sh

`bash -x scripts/fix-parity-issue.sh <issue_number>` prints each command it runs.

## Related Documentation

- [AGENTS.md](../AGENTS.md) - the codebase's conventions
- [CONTRIBUTING.md](../CONTRIBUTING.md) - setup and the workflow
- [implement-component](../.claude/skills/implement-component/SKILL.md) - the steps for adding or aligning a component
