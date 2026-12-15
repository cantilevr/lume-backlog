---
id: LUME-215
title: Record each version in lume-infra
status: In Progress
assignee: []
created_date: '2026-12-15T00:43:41Z'
updated_date: '2026-12-15T15:54:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-212
type: chore
project: lume-cellar
ordinal: 173000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from doc-6 (Until staging exists) and lume-api's release workflow, which does the same for lume-api.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge into the integration branch, or a rebuild, commits its version to lume-infra's lume-cellar values on lume-infra's branch of the same name, as lume-bot
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from doc-6 (Until staging exists) and lume-api's `release.yml`, whose `record` job does the same for lume-api.

- `scripts/record-version.sh`, as lume-api's: commits `image.tag` in lume-infra's `environments/production/lume-cellar/values.yaml` on lume-infra's branch of the same name, creating that branch from `main` if it has none, under the task named in the title (`LUME-<n>: record lume-cellar <version>`), retrying the push if the branch moved.
- `release.yml`: the `release` job also outputs the version, the commit, the branch and the title (the pull request's title on a merge, the head commit's subject on a rebuild); a new `record` job, after it, takes a lume-bot token for lume-infra, commits as lume-bot and runs the script. A failed image build records nothing.
- `docs/conventions.md`, Deploys: the record step, and "nothing is written back to the repo" kept true of lume-cellar itself.
<!-- SECTION:PLAN:END -->
