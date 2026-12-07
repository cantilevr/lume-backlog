---
id: LUME-95
title: Console's e2e on arm64
status: Done
assignee: []
created_date: '2026-12-06T14:14:56Z'
updated_date: '2026-12-07T01:07:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-88
type: chore
project: lume-console
ordinal: 81000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. lume-api's images hold linux/amd64 and linux/arm64 (LUME-88) only because DigitalOcean's cluster and Console's end-to-end tests run on amd64. Once DigitalOcean goes (LUME-94), the end-to-end tests are the last reason to build amd64; they move to GitHub's arm64 runners (ubuntu-24.04-arm, free for public repos) so lume-api can drop it.

Built from: lume-console's check workflow and e2e/compose.yaml
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Console's end-to-end tests run on an arm64 runner, against lume-api's arm64 image, and pass
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Console's end-to-end tests move to GitHub's arm64 runner (`ubuntu-24.04-arm`, free for public repos; lume-console is public), so they run against lume-api's arm64 image, the one production runs on Hetzner, and lume-api can drop amd64 in LUME-96.

- `check.yml`'s `e2e` job: `runs-on: ubuntu-24.04-arm`. Docker pulls each image's arm64 variant; every image in `e2e/compose.yaml` has one (postgres:18-alpine, mailpit v1.34.1, eclipse-temurin:25-jre, rustfs 1.0.7, aws-cli 2.43.2, and lume-api since LUME-88). Playwright's Chromium and WebKit support Ubuntu 24.04 on arm64.
- `docs/conventions.md`, CI: the `e2e` job runs on arm64.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- On an arm64 host Docker pulls each image's arm64 variant, and an image without one would log a platform mismatch; this run's pulls logged none, and `lume-e2e-api-1` came up healthy.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/16
<!-- SECTION:FINAL_SUMMARY:END -->
