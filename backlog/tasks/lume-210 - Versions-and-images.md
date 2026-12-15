---
id: LUME-210
title: Versions and images
status: In Review
assignee: []
created_date: '2026-12-15T00:43:28Z'
updated_date: '2026-12-15T15:09:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-209
type: chore
project: lume-cellar
ordinal: 168000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-cellar `docs/conventions.md` (Versions, Deploys) and doc-6 (Versions, Rebuilds): a patch on every merge, as Console.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every pull request shows its computed `version`, a check required by the ruleset (by you)
- [ ] #2 A merge into the integration branch tags 0.1.0, then a patch on each later merge, and pushes the arm64 image to GHCR tagged with the version and the commit SHA
- [ ] #3 A rebuild run by hand (`release.yml`) releases the integration branch's head; a push to main never releases
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From lume-cellar `docs/conventions.md` (CI and versions, Deploys, Running), doc-6 (Versions, Rebuilds), Console's `version.yml`, `release.yml` and `scripts/version.sh`, and lume-api's `release.yml` for the image.

- `scripts/version.sh`, as Console's: a patch on the latest `v*` release, 0.1.0 with none.
- `version.yml`, as Console's: on every pull request into an integration branch (never `main`), comments "Merging this releases **lume-cellar v<version>**". Its job, `version`, is the check the ruleset requires (added by you).
- `release.yml`: on a merge into an integration branch, or run by hand with `branch` (Console's checks: `<a>/<b>`, never `main`, `refs/…`, `lume-…`, `renovate/…`; a head already tagged `v…` is refused). On `ubuntu-24.04-arm`, it builds the image and pushes it to `ghcr.io/cantilevr/lume-cellar:<version>` and `:<sha>`, then creates the `v<version>` release on that commit. The image is pushed first, so a failed build leaves no tag and "Re-run failed jobs" recovers it. Nothing runs on `main`.
- `Dockerfile`, multi-stage, on `node:24-slim`: `pnpm install --frozen-lockfile` with `PACKAGES_READ_TOKEN` as a BuildKit secret (never in a layer), `pnpm build`, then the `standalone` output in a runtime stage run as a non-root user, port 3000 on every interface, and `SENTRY_RELEASE` set from the version build argument. Plus `.dockerignore`.
- Docs: `docs/conventions.md` (Deploys: the image, the Dockerfile, rebuilds as Console's, with the `gh workflow run` command), and the README (building the image locally).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: the image installs and builds inside Docker, with the token as a build secret; `SENTRY_RELEASE` is set in this task, from the version.
- The image runs as uid 1000 (`node`), which owns `/app`, since Next.js writes its image cache to `.next/cache` at run time. It's about 93 MB.
- Kubernetes sets `HOSTNAME` to the pod's name, over the image's `ENV`, and Next.js's `server.js` binds to it, so the command sets `HOSTNAME=0.0.0.0` itself (from review). Checked: run with `HOSTNAME=some-pod`, `127.0.0.1:3000/_health` answers 200 inside the container.
- Left as Console's, from review: merges into a non-`main` branch release whatever the base (a task pull request's base is always the integration branch); `release.yml`'s target step is kept identical to Console's.
- `workflow_dispatch` runs only once `release.yml` is on the default branch, so a rebuild can be run only after `main` is first fast-forwarded to `cellar/shared-catalogue`, as for Console.
<!-- SECTION:NOTES:END -->
