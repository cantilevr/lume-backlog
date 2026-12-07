---
id: LUME-96
title: Images for arm64 only
status: Done
assignee: []
created_date: '2026-12-06T14:14:58Z'
updated_date: '2026-12-07T01:26:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-94
  - LUME-95
type: chore
project: lume-api
ordinal: 82000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. With DigitalOcean gone (LUME-94) and Console's end-to-end tests on arm64, nothing runs lume-api's amd64 image, so releases stop building it and the Dockerfile no longer needs its build stage pinned to the build platform.

Its pull request's Docs to update: lume-api docs/conventions.md, Image.

Built from: lume-api's Dockerfile and release workflow
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every released lume-api image holds only linux/arm64
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Nothing runs lume-api's amd64 image any more (DigitalOcean is gone, LUME-94; Console's end-to-end tests run on arm64, LUME-95), so releases build linux/arm64 only, natively on GitHub's arm64 runner (`ubuntu-24.04-arm`, free for public repos; lume-api is public), without QEMU.

- `release.yml`'s `release` job and `check.yml`'s `image` job: `runs-on: ubuntu-24.04-arm`, no `setup-qemu-action`; the release builds `platforms: linux/arm64`.
- `Dockerfile`: the build stage no longer pins `--platform=$BUILDPLATFORM`; it builds on the one platform there is.
- `.github/actions/oasdiff`: downloads the oasdiff binary for the runner's architecture (`RUNNER_ARCH`), since the release job's version step now runs on arm64; oasdiff publishes `linux_arm64` builds.
- Docs: `docs/conventions.md` (Image) and `docs/patterns/testing.md` (the image check no longer runs under QEMU); `scripts/check-image.sh`'s comment.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The oasdiff action hard-coded `linux_amd64`; on the arm64 release runner it would have failed, and with it the release. It now picks `amd64` or `arm64` from `RUNNER_ARCH`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/47
<!-- SECTION:FINAL_SUMMARY:END -->
