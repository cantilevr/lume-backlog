---
id: LUME-168
title: lume-tokens' release can be run by hand to rebuild an integration branch
status: In Review
assignee: []
created_date: '2026-12-08T20:35:21Z'
updated_date: '2026-12-08T20:44:00Z'
labels: []
dependencies: []
type: chore
project: lume-tokens
ordinal: 143000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Each code repo's release workflow (`.github/workflows/release.yml`) versions and builds only when a pull request merges into an integration branch. When an integration branch rebases onto `main` (doc-6, Tasks with no milestone: the running milestone rebases after a branch lands), nothing rebuilds it, so its latest release was built from the code before the rebase and landing would deploy it. On 2026-12-08 `chore/parallel-tests` was rebuilt only because a fix pull request happened to merge into it after the rebase. The workflow gains a manual run, given an integration branch, that versions and builds its head exactly as a merge would, recording the version where a merge records it.

Built from: lume-tokens .github/workflows/release.yml; lume-backlog doc-6, Versions and Tasks with no milestone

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
`.github/workflows/release.yml` gains a `workflow_dispatch` trigger, so a rebased integration branch can be rebuilt by hand (doc-6, Tasks with no milestone):

- Inputs: `branch` (required, an integration branch) and `bump` (required, a choice of `patch`, `minor` or `major`; no `no-release`, since a rebuild must tag the head).
- A first step resolves what the run releases: on a merge, the merge commit, the PR's labels, and the note `#<PR> <title> (<bump>)`; by hand, it refuses `main` or a branch that does not exist, takes the branch's head SHA, the `bump` input as the label, and the note `Rebuild of <branch> at <short sha> (<bump>)`.
- The rest of the job is the merge path unchanged, on that SHA: `scripts/version.sh` from the label and `gh release view` (the repo's latest release), install, build, set the version, publish, `gh release create` tagging the SHA.
- `docs/README.md` (Versions, Checks and releases) says a rebuild is run by hand with a bump.
- Checked with actionlint and the repo's checks; the workflow is not run, since a run publishes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The bump comes from a required `bump` input (`patch`, `minor`, `major`), agreed with the user; the release note and the latest-release lookup match the sibling repos (LUME-165 to LUME-167).
- The job's first step, `Target`, resolves the commit, the label and the note for either trigger; every later step is the merge path's, reading them from it. The PR path's behaviour is unchanged.
- The branch's head is read with `gh api repos/<repo>/git/ref/heads/<branch>`, which refuses a branch that does not exist; `main` is refused by name.
- The manual run shares the `release` concurrency group, so it queues behind a merge's release.
- Checked: actionlint; `pnpm format:check`, `lint`, `typecheck`, `build`; the `Target` step's script run locally with a stub `gh` for a branch, `main`, a missing branch and a merge. The workflow was not run: a run publishes.
<!-- SECTION:NOTES:END -->
