---
id: LUME-382
title: 'lume-api: images are named by their commit'
status: To Do
assignee: []
created_date: '2026-12-26T14:56:30Z'
labels:
  - lume-api
dependencies:
  - LUME-381
type: chore
ordinal: 303000
workflow_history:
  - at: '2026-12-26T14:56:30Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
New:
- A merge publishes the image tagged with the commit's full SHA, points `latest` at it, and records the SHA in lume-infra's branch of the same name, made from its `main` if missing, as today. The SHA is written quoted, so YAML never reads it as a number. Whatever was recorded, a number included, is replaced.
- The build pushes only the SHA tag. Then, if the commit is still the head of its integration branch, `latest` is pointed at that image (`docker buildx imagetools create`), and the SHA is recorded, with the same check just before. Otherwise the run says so and succeeds, changing neither.
- An image already published under the commit is not built again; the run goes on with its other steps. So a rebuild or re-run is always safe, and needs no "already released" refusal.

Goes away: `version.yml`, `scripts/version.sh`, `.github/actions/version`, `.github/actions/oasdiff` and its rule in `renovate.json`; the `major` input; GitHub releases and their files; the `org.opencontainers.image.version` label. The `breaking-change` label is deleted in LUME-394.

Until this branch lands, rebuild with `gh workflow run release.yml --ref chore/commit-hash-versions -f branch=chore/commit-hash-versions`.
With the user's approval, already given, Claude removes `version`, and nothing else, from the ruleset's required checks just before this pull request merges, and compares the ruleset before and after.

Integration branch: chore/commit-hash-versions

Docs to update: lume-api `docs/patterns/testing.md` (CI), `docs/patterns/requests.md` ("A change only adds; review keeps it, not CI"), `docs/conventions.md`.
The pull request's own "Docs to update" says none: LUME-393 changes lume-backlog's documents.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge publishes the image under its commit and `latest`, and records the commit in lume-infra
- [ ] #2 Re-running an older release, also after a rebase, changes neither the recorded commit nor `latest`
- [ ] #3 A pull request that changes the contract needs no label
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
