---
id: LUME-21
title: Versions and images
status: In Progress
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T17:32:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-20
type: chore
project: lume-api
ordinal: 21000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-6 Versions, First versions
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A PR shows the version oasdiff computes against the openapi.json on the latest GitHub release, or 0.1.0 when there is none
- [ ] #2 The image is built from the multi-stage Dockerfile in docs/conventions.md
- [ ] #3 A merge into the integration branch tags that version, stores openapi.json on its GitHub release, and pushes an image tagged with the version and the SHA to GHCR; a push to main never releases
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-21, doc-6 (From task to production, Versions, First versions), `docs/conventions.md` (Image) and `docs/patterns/testing.md` (The contract).

Agreed with the user before starting:

- Tags and releases are named `v0.1.0`, and images are tagged `0.1.0` and the commit SHA.
- A PR shows its version in one sticky comment.
- The breaking-change gate from testing.md comes here too: an unlabelled breaking change fails the PR.

**The version**, from `scripts/version.sh`, which takes the PR's `openapi.json`, plus the latest release's tag and spec when there is one:

- With no release, the version is 0.1.0.
- Otherwise oasdiff compares the two specs:
  - a breaking change (`oasdiff breaking`, level ERR) bumps the major;
  - any other change in `oasdiff changelog` bumps the minor;
  - nothing bumps the patch.
- The script prints the version, the bump and why. The workflows decide what to do with it.

**`version.yml`**, on every pull request into a branch other than `main`, including when labels change:

- It downloads `openapi.json` from the latest GitHub release, runs the script, and writes or edits one comment: "Merging this releases lume-api v0.2.0 (minor: …)".
- A breaking change without the `breaking-change` label fails the job, and the comment says why.

**`release.yml`**, when such a pull request is merged:

- It checks out the merge commit and computes the version the same way.
- It creates the tag and GitHub release `v<version>` at that commit, with `openapi.json` attached.
- It builds the image and pushes `ghcr.io/cantilevr/lume-api:<version>` and `:<sha>`.
- Releases run one at a time, so each compares with the one before. Pull requests into `main` never release, and nothing runs on a push to `main`.

**The image:**

- A multi-stage `Dockerfile`: Gradle builds the boot jar on `eclipse-temurin:25-jdk`, and it runs on `eclipse-temurin:25-jre` as a non-root user, listening on 8080 and 8081.
- `check.yml` also builds the image on every PR without pushing it, so a broken Dockerfile fails before merge.

**Renovate** keeps the pinned oasdiff version current through a regex manager. The base images are covered by its Dockerfile manager.
<!-- SECTION:PLAN:END -->
