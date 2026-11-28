---
id: LUME-23
title: Record each version in lume-infra
status: In Review
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-28T09:54:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-22
type: chore
project: lume-api
ordinal: 23000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-6 Until staging exists; lume-infra docs/README.md The GitHub App
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge into the integration branch commits its version to lume-infra's `environments/production/lume-api/values.yaml` on the same integration branch, as `lume-bot`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Add a `record` job to `.github/workflows/release.yml`, after `release` (`needs: release`), so a failed commit to `lume-infra` can be re-run on its own without rebuilding the image:

1. The `release` job exposes the version it computed as a job output.
2. `record` makes a `lume-bot` token with `actions/create-github-app-token`, scoped to `lume-infra` with contents write.
3. It checks out `lume-infra` at the integration branch this pull request merged into (`github.base_ref`). If `lume-infra` has no such branch yet, it creates it from `main` and pushes it, as the task skill says for an integration branch that doesn't exist in a repo.
4. It sets `image.tag` in `environments/production/lume-api/values.yaml` to the version, with `sed`, and checks the result with `yq`.
5. If nothing changed (a re-run), it stops. Otherwise it commits as `lume-bot[bot]`, `LUME-<n>: record lume-api <version>`, taking `LUME-<n>` from the pull request's title, and pushes; a push that loses a race fetches, re-applies and retries, as `lume-backlog`'s task-status workflow does.

Verified by this pull request's own merge: the release workflow runs from the merge commit, so merging it should put a `lume-bot` commit on `lume-infra`'s `foundation/sign-in` with the new version.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `yq -i` drops the blank line between `image` and `config` in `values.yaml`, so the tag is set with `sed`, limited to the `image` block, and `yq` only checks that `image.tag` is now the version. Tried against the current `values.yaml` with GNU sed: only the tag line changes.
- The token is scoped to `lume-infra` alone, with contents write only.
- The `release` concurrency group covers the whole workflow, so two merges never record at once; the retry is for a push to `lume-infra`'s branch from elsewhere (a person, landing).
- actionlint passes on the workflows.
<!-- SECTION:NOTES:END -->
