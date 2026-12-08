---
id: LUME-167
title: lume-console's release can be run by hand to rebuild an integration branch
status: To Do
assignee: []
created_date: '2026-12-08T20:35:18Z'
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
