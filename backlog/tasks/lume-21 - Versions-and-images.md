---
id: LUME-21
title: Versions and images
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T17:50:00Z'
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
- [x] #1 A PR shows the version oasdiff computes against the openapi.json on the latest GitHub release, or 0.1.0 when there is none
- [x] #2 The image is built from the multi-stage Dockerfile in docs/conventions.md
- [x] #3 A merge into the integration branch tags that version, stores openapi.json on its GitHub release, and pushes an image tagged with the version and the SHA to GHCR; a push to main never releases
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Choices agreed with the user:**
  - tags like `v0.1.0`;
  - one sticky comment;
  - the breaking-change gate in this task, comparing with the latest release rather than `main`, as LUME-21 says. testing.md changes to match.
- **One `oasdiff changelog` call decides the bump.** Its JSON has every change with a level: 3 is ERR, which is breaking, 2 is WARN and 1 is INFO. Any level 3 makes it major, any other change minor, and none a patch. `oasdiff breaking` reports a subset of the same, so it isn't run separately.
- **Before 1.0, a breaking change still bumps the major,** so `0.4.2` becomes `1.0.0`, as doc-6 says ("a breaking contract change is major").
- **The script, checked locally** with oasdiff v1.41.0 in Docker:

  | Case | Gives |
  |---|---|
  | No release | `0.1.0`, first |
  | An endpoint added | `v0.1.0` → `0.2.0`, minor |
  | An endpoint removed | `v0.3.2` → `1.0.0`, major |
  | No change | `v0.1.0` → `0.1.1`, patch |
  | A tag that isn't `vX.Y.Z` | fails |

- **Both workflows compute the version through one composite action,** `.github/actions/version`: install oasdiff, download the latest release's `openapi.json`, run the script.
- **The release builds the image before it tags and releases.** If the push fails, there's no release, and the next merge recomputes the same version. Releases share a `release` concurrency group, so each one compares with the one before. If several merges land while one runs, GitHub keeps only the newest pending run, and the middle merge isn't released on its own; the next release covers its changes.
- **What counts as an integration merge:** `release.yml` runs on any merged pull request whose base isn't `main`, the same test `task-event.sh` uses for task status. Renovate's pull requests go into `main`, so they never release.
- **The image:**
  - Its dependencies resolve in their own layer, before the sources are copied, so a code change doesn't download them again.
  - It runs as `lume`, uid 10001.
  - Locally it answered `/health` 200 `{"status":"UP"}` on 8080 and readiness on 8081, at 588 MB.
  - `check.yml` builds it on every PR without pushing; that took 2m38s here.
- **Renovate** keeps `OASDIFF_VERSION` in the composite action current with a regex manager on oasdiff's GitHub releases, and the validator passes. The base images are covered by its Dockerfile manager.
- **The `breaking-change` label** was created in lume-api.
- **Checked on this PR:**
  - The first run commented "Merging this releases **lume-api v0.1.0** (first: no earlier release)."
  - Adding and removing the label ran the job three times, and it still left one comment, edited in place.
  - The gate and a minor bump need an earlier release, so they're covered by the script's cases above, and will show on the first PR after this one.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/6
<!-- SECTION:FINAL_SUMMARY:END -->
