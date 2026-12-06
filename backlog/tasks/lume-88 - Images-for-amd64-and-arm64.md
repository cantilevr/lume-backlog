---
id: LUME-88
title: Images for amd64 and arm64
status: Done
assignee: []
created_date: '2026-12-05T02:06:45Z'
updated_date: '2026-12-06T14:19:00Z'
labels: []
milestone: m-0
dependencies: []
type: chore
project: lume-api
ordinal: 76100
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. lume moves to Oracle Cloud's free Ampere nodes, which are arm64, and lume-api's image is amd64 only. Agreed with the user: the jar is built once, on the build platform, and only the small runtime stage is built per architecture, so no ARM runner is needed.

Built from: lume-api's Dockerfile and release workflow
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every released lume-api image is one manifest holding linux/amd64 and linux/arm64
- [x] #2 The arm64 image starts and answers its health check
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `Dockerfile`: the build stage runs on the build platform (`FROM --platform=$BUILDPLATFORM`), so Gradle builds the jar once, natively; only the runtime stage (`eclipse-temurin:25-jre`, the user, the jar copied in) is built per architecture. Its one `RUN` (`useradd`) runs under QEMU for arm64, so no ARM runner is needed.
- `release.yml`: set up QEMU and build `linux/amd64,linux/arm64`, so each pushed tag (the version and the commit) is one manifest list holding both.
- `check.yml`'s image job: build only the arm64 image on every pull request, and run `scripts/check-image.sh`, which starts it under QEMU against a Postgres container (roles from `src/test/resources/database/roles.sql`) with placeholder settings, and waits for `/actuator/health/readiness` on 8081 to say `UP` (the database reached and migrated). amd64 is built only on release.
- `docs/conventions.md`, the Image row: the image is built for amd64 and arm64, the jar once on the build platform.
- `docs/patterns/testing.md`, Running: the image check.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Under QEMU on a GitHub runner, the arm64 image takes about 2–2.5 minutes to get to readiness `UP`. `check-image.sh` waits up to 5 minutes, and prints the database's and the API's logs if it gives up.
- amd64 isn't built in the check: production moves to arm64, and amd64 stays only until LUME-94 retires DigitalOcean (LUME-95 and LUME-96 remove it).
- The check's settings are placeholders: nothing reaches mail or files at startup, so only Postgres is needed.
- `build-push-action` adds provenance attestations by default, so `imagetools inspect` also lists `unknown/unknown` entries next to the two platforms.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/44
<!-- SECTION:FINAL_SUMMARY:END -->
