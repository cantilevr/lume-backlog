---
id: LUME-107
title: >-
  lume-designs exempts every version of our own packages from the release-age
  wait
status: Done
assignee: []
created_date: '2026-12-08T15:11:51Z'
updated_date: '2026-12-08T16:45:00Z'
labels: []
dependencies: []
type: chore
project: lume-designs
ordinal: 88000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
pnpm holds back any package version younger than its minimum release age, and each upgrade of one of our own @cantilevr packages to a new version adds that exact version to minimumReleaseAgeExclude in pnpm-workspace.yaml, so the entries pile up and every upgrade needs another. We publish these packages ourselves, so the wait guards against nothing for them. A scope pattern, "@cantilevr/*", exempts every version: checked on 2026-12-04 with pnpm 12.23.0, a newly published @cantilevr/lume-api-admin-client@1.6.0 installed without pnpm adding an entry. This repo's @cantilevr entries are replaced with the pattern; any other setting in the file stays.

Built from: lume-designs pnpm-workspace.yaml; doc-7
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
- In `pnpm-workspace.yaml`, replace the one pinned `@cantilevr` entry under `minimumReleaseAgeExclude` (`@cantilevr/lume-tokens@0.1.0`) with the pattern `'@cantilevr/*'`. The file has no other setting.
- Run `pnpm install` and check the lockfile comes out unchanged.
- No test: what's checked is pnpm's own behaviour, not the app's. Acceptance criterion #1 is checked by hand, as in lume-console's LUME-105: installing a `@cantilevr` version younger than the release age, with no entry added to `pnpm-workspace.yaml`; the check is described in the implementation notes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- No `@cantilevr` version was published in the last few minutes, so the check for #1 sets a release age longer than a recent version's: in scratch copies of `package.json`, `pnpm-lock.yaml`, `pnpm-workspace.yaml` and `.npmrc`, with `minimumReleaseAge: 14500` (about ten days) added, run `pnpm add <package>@<version> --lockfile-only`. A longer age is refused for other packages already in the lockfile, so the age sits just above `@cantilevr/lume-tokens@0.1.0`'s (published 2026-11-28, ten days before).
  - `@cantilevr/lume-tokens@0.1.0`, the one `@cantilevr` package this repo uses and its only version: with this branch's `pnpm-workspace.yaml` it installs and the file is unchanged. `main`'s file also lets it in, since it pins that exact version, so it can't show the difference.
  - `@cantilevr/lume-api-client@1.8.6` (published 2026-12-07, about 27 hours before), a version no file pins: with this branch's file it installs and the file is unchanged; with `main`'s it's refused, "1 version does not meet the minimumReleaseAge constraint: @cantilevr/lume-api-client@1.8.6".
- `pnpm install` on the branch leaves the lockfile as it was.
- No doc in this repo names the pinned entry.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-designs/pull/6
<!-- SECTION:FINAL_SUMMARY:END -->
