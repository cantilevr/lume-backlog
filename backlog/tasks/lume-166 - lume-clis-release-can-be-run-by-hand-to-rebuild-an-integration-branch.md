---
id: LUME-166
title: lume-cli's release can be run by hand to rebuild an integration branch
status: In Progress
assignee: []
created_date: '2026-12-08T20:35:15Z'
updated_date: '2026-12-08T20:41:00Z'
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
- `release.yml` gains a `workflow_dispatch` trigger with a required `branch` input: the integration branch to rebuild. A run on `main` fails before doing anything, as nothing reaching `main` releases.
- The one `release` job serves both triggers. It checks out the merge commit for a merge, or the branch's head for a manual run, and records that commit as the one it tags. Everything after (`./.github/actions/version`, the publish, the GitHub release with `oclif.manifest.json` and `package.json`) is unchanged, so a manual run versions, builds, publishes and tags exactly as a merge would, in the same `release` concurrency group.
- The version: `.github/actions/version` already compares the checked-out code with the latest GitHub release (the larger of the manifest's bump and the admin client's, at least a patch), so the head of a rebased branch gets the bump its code has against the latest release, with no input. A merge asks no confirmation for a major, so a manual run asks none either.
- The release notes name the branch and the commit in place of the pull request.
- `docs/conventions.md`, CI: the `release` row says it also runs by hand on an integration branch, and how.
- Checked with actionlint and the repo's `check` (build, format, lint, types, tests). The criterion can only be checked after this lands and a branch rebases: the check is described below.
<!-- SECTION:PLAN:END -->
