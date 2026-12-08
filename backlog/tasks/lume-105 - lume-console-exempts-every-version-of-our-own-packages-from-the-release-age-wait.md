---
id: LUME-105
title: >-
  lume-console exempts every version of our own packages from the release-age
  wait
status: Done
assignee: []
created_date: '2026-12-04T21:03:15Z'
updated_date: '2026-12-08T16:30:00Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
pnpm holds back any package version younger than its minimum release age, and each upgrade of one of our own @cantilevr packages to a new version adds that exact version to minimumReleaseAgeExclude in pnpm-workspace.yaml, so the entries pile up and every upgrade needs another. We publish these packages ourselves, so the wait guards against nothing for them. A scope pattern, "@cantilevr/*", exempts every version: checked on 2026-12-04 with pnpm 12.23.0, a newly published @cantilevr/lume-api-admin-client@1.6.0 installed without pnpm adding an entry. This repo's @cantilevr entries are replaced with the pattern; any other setting in the file stays.

Built from: lume-console pnpm-workspace.yaml; doc-7
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Installing a @cantilevr package version published minutes ago adds no entry to pnpm-workspace.yaml
- [x] #2 pnpm-workspace.yaml names no single @cantilevr version
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- In `pnpm-workspace.yaml`, replace the three pinned `@cantilevr` entries under `minimumReleaseAgeExclude` (`lume-api-client@1.3.0 || 1.4.1 || 1.7.0`, `lume-api-admin-client@1.0.0`, `lume-cli@0.2.0`) with the one pattern `"@cantilevr/*"`. The `permissions` block stays as it is.
- Run `pnpm install` and check the lockfile and the workspace file come out unchanged apart from that.
- No test: what's checked is pnpm's own behaviour, not the app's. Acceptance criterion #1 is checked by hand: installing a `@cantilevr` version younger than the release age, with no entry added to `pnpm-workspace.yaml`; the check is described below.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- No `@cantilevr` version was published in the last few minutes, so the check for #1 sets a release age longer than a fresh version's: in scratch copies of `package.json`, `pnpm-lock.yaml` and `pnpm-workspace.yaml`, with `minimumReleaseAge: 2880` (two days) added, `pnpm add @cantilevr/lume-api-client@1.8.6 --lockfile-only` (1.8.6 was published about 27 hours before):
  - with this branch's `pnpm-workspace.yaml`: installs, and `pnpm-workspace.yaml` is unchanged;
  - with `main`'s: refused, "1 version does not meet the minimumReleaseAge constraint: @cantilevr/lume-api-client@1.8.6".
- `pnpm install` on the branch leaves the lockfile as it was.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/25
<!-- SECTION:FINAL_SUMMARY:END -->
