---
id: LUME-166
title: lume-cli's release can be run by hand to rebuild an integration branch
status: In Review
assignee: []
created_date: '2026-12-08T20:35:15Z'
updated_date: '2026-12-08T20:43:00Z'
labels:
  - cli
dependencies: []
type: chore
project: lume-cli
ordinal: 141000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Each code repo's release workflow (`.github/workflows/release.yml`) versions and builds only when a pull request merges into an integration branch. When an integration branch rebases onto `main` (doc-6, Tasks with no milestone: the running milestone rebases after a branch lands), nothing rebuilds it, so its latest release was built from the code before the rebase and landing would deploy it. On 2026-12-08 `chore/parallel-tests` was rebuilt only because a fix pull request happened to merge into it after the rebase. The workflow gains a manual run, given an integration branch, that versions and builds its head exactly as a merge would, recording the version where a merge records it.

Built from: lume-cli .github/workflows/release.yml; lume-backlog doc-6, Versions and Tasks with no milestone

Integration branch: chore/rebuild-after-rebase
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Running the release workflow by hand on an integration branch versions, builds and publishes its head as a merge into it would
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `release.yml` gains a `workflow_dispatch` trigger with a required `branch` input (the integration branch to rebuild) and a boolean `major` input (false by default). A run on `main` fails before doing anything, as nothing reaching `main` releases.
- The one `release` job serves both triggers. It checks out the merge commit for a merge, or the branch's head for a manual run, and records that commit as the one it tags. Everything after (`./.github/actions/version`, the publish, the GitHub release with `oclif.manifest.json` and `package.json`) is the same, so a manual run versions, builds, publishes and tags exactly as a merge would, in the same `release` concurrency group.
- The version: `.github/actions/version` compares the checked-out code with the repo's latest GitHub release, as the merge path counts it (the larger of the command manifest's bump and the admin client upgrade's, at least a patch). A manual run that computes a major fails before publishing anything unless `major` is set, naming the version and the reason.
- The release notes of a manual run read `Rebuild of <branch> at <short sha> (<bump>)`, the convention shared with lume-api, lume-console and lume-tokens.
- `docs/conventions.md`, CI: the `release` row says it also runs by hand, and a paragraph says when and how.
- Checked with actionlint and the repo's `check`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The manual-run bump and the major confirmation were agreed with the user for all four repos: the bump is computed as a merge computes it, and a computed major needs the `major` input.
- `workflow_dispatch` is offered only once the workflow is on `main`, so a manual run is possible only after `chore/rebuild-after-rebase` lands.
- Checked locally: `actionlint`; `pnpm build && pnpm check` (format, lint, types, 124 tests). The version a manual run would compute on this branch, worked out read-only with `scripts/version.ts` against the latest release's files: 0.4.3, patch. Nothing was run that tags or publishes.
- A manual run on a head that already has a release makes a second release of the same commit at the next patch (or more). Nothing stops that, the same as the PR-merge path.
<!-- SECTION:NOTES:END -->
