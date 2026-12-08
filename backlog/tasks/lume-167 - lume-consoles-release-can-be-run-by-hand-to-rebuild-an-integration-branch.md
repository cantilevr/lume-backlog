---
id: LUME-167
title: lume-console's release can be run by hand to rebuild an integration branch
status: In Progress
assignee: []
created_date: '2026-12-08T20:35:18Z'
updated_date: '2026-12-08T20:40:00Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
ordinal: 142000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Each code repo's release workflow (`.github/workflows/release.yml`) versions and builds only when a pull request merges into an integration branch. When an integration branch rebases onto `main` (doc-6, Tasks with no milestone: the running milestone rebases after a branch lands), nothing rebuilds it, so its latest release was built from the code before the rebase and landing would deploy it. On 2026-12-08 `chore/parallel-tests` was rebuilt only because a fix pull request happened to merge into it after the rebase. The workflow gains a manual run, given an integration branch, that versions and builds its head exactly as a merge would, recording the version where a merge records it.

Built from: lume-console .github/workflows/release.yml; lume-backlog doc-6, Versions and Tasks with no milestone

Integration branch: chore/rebuild-after-rebase
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Running the release workflow by hand on an integration branch versions, builds and records its head as a merge into it would
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
lume-console's release (`.github/workflows/release.yml`) only tags: on a pull request merged into an integration branch it computes the next version with `scripts/version.sh` (a patch on every merge, doc-6 Versions) and creates the GitHub release `v<version>` on the merge commit. There is no image and nothing recorded in lume-infra; Cloudflare Pages builds the branch itself.

- Add a `workflow_dispatch` trigger with a required `branch` input, the integration branch to release.
- The same `release` job runs for it: checks out the branch's head instead of the merge commit, computes the version the same way, and creates `v<version>` on that head, with notes naming the branch and that it was run by hand.
- A manual run given `main` fails before doing anything, as the merge path never releases `main`.
- Update `docs/conventions.md`, where it describes `release.yml`.
- Check with actionlint and the repo's CI. The criterion can only be checked for real once this is merged, after the next rebase: the PR describes that check.
<!-- SECTION:PLAN:END -->
