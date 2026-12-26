---
id: LUME-385
title: 'lume-cellar: images are named by their commit'
status: To Do
assignee: []
created_date: '2026-12-26T14:56:31Z'
labels:
  - lume-cellar
dependencies:
  - LUME-382
type: chore
ordinal: 306000
workflow_history:
  - at: '2026-12-26T14:56:31Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
New:
- A merge publishes the image tagged with the commit's full SHA and records it, quoted, in lume-infra's branch of the same name, made from its `main` if missing. It records only when the commit is still the head of its integration branch, and replaces whatever was there. An image already published under the commit is not built again.
- Sentry's release is the bare SHA, as lume-api's and Console's.
- The e2e tests run `ghcr.io/cantilevr/lume-api:latest`, pulled every time.

Goes away: `version.yml`, `scripts/version.sh`; the tag check and "(patch)" in `scripts/rebuild-target.sh`; the number comparison in `scripts/record-version.sh`; GitHub releases; the image's version label; the Dockerfile's `VERSION` and the README's `--build-arg`, replaced by the commit; `e2e/api-version.sh`, `LUME_API_VERSION` (`package.json`, `e2e/compose.yaml`, `check.yml`) and loading `PACKAGES_READ_TOKEN` in `e2e:up`; `.env.local.example` and what the docs say of `.env.local`, which only `e2e:up` read; `PACKAGES_READ_TOKEN` on `check.yml`'s `pnpm e2e:up` step. `docker login ghcr.io` stays, in CI and locally. The README's local `docker build` still needs `PACKAGES_READ_TOKEN`, exported.

Until this branch lands, rebuild with `gh workflow run release.yml --ref chore/commit-hash-versions -f branch=chore/commit-hash-versions`.
With the user's approval, already given, Claude removes `version`, and nothing else, from the ruleset's required checks just before this pull request merges, and compares the ruleset before and after.

Integration branch: chore/commit-hash-versions

Docs to update: lume-cellar `docs/conventions.md` (written out, no longer "as Console's"), `docs/patterns/testing.md`, `README.md`.
The pull request's own "Docs to update" says none: LUME-393 changes lume-backlog's documents.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge publishes the image under its commit and records it in lume-infra
- [ ] #2 Re-running an older release, also after a rebase, doesn't change the recorded commit
- [ ] #3 An error in Sentry shows the commit it happened on
- [ ] #4 The e2e tests run lume-api's newest image
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
