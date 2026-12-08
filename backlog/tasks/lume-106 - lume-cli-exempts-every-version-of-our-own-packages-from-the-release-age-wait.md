---
id: LUME-106
title: lume-cli exempts every version of our own packages from the release-age wait
status: Done
assignee: []
created_date: '2026-12-08T15:11:48Z'
updated_date: '2026-12-08T16:45:00Z'
labels:
  - cli
dependencies: []
type: chore
project: lume-cli
ordinal: 87000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
pnpm holds back any package version younger than its minimum release age, and each upgrade of one of our own @cantilevr packages to a new version adds that exact version to minimumReleaseAgeExclude in pnpm-workspace.yaml, so the entries pile up and every upgrade needs another. We publish these packages ourselves, so the wait guards against nothing for them. A scope pattern, "@cantilevr/*", exempts every version: checked on 2026-12-04 with pnpm 12.23.0, a newly published @cantilevr/lume-api-admin-client@1.6.0 installed without pnpm adding an entry. This repo's @cantilevr entries are replaced with the pattern; any other setting in the file stays.

Built from: lume-cli pnpm-workspace.yaml; doc-7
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
- In `pnpm-workspace.yaml`, replace the one pinned `@cantilevr` entry under `minimumReleaseAgeExclude` (`@cantilevr/lume-api-admin-client@1.6.0`) with the pattern `"@cantilevr/*"`. The file has no other setting.
- Run `pnpm install` and check the lockfile comes out unchanged.
- No test: what's checked is pnpm's own behaviour, not the tool's. Acceptance criterion #1 is checked by hand, as lume-console's LUME-105 did: installing a `@cantilevr` version younger than the release age, with no entry added to `pnpm-workspace.yaml`; the check is described below.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- No `@cantilevr` version was published in the last few minutes, so the check for #1 sets a release age longer than a fresh version's: in scratch copies of `package.json`, `pnpm-lock.yaml` and `pnpm-workspace.yaml` (the repo has no `.npmrc`; the registry comes from the user's), with `minimumReleaseAge: 7200` (five days) added, `pnpm add @cantilevr/lume-api-admin-client@1.8.0 --lockfile-only` (1.8.0, the latest, was published 2026-12-05T08:57Z, about 3 days 7 hours before):
  - with this branch's `pnpm-workspace.yaml`: installs (`package.json` gets 1.8.0), and `pnpm-workspace.yaml` is unchanged;
  - with `main`'s: refused, `ERR_PNPM_NO_MATURE_MATCHING_VERSION`, "@cantilevr/lume-api-admin-client@1.8.0 was published at 2026-12-05T08:57:44Z, within the minimumReleaseAge cutoff".
- `pnpm install` on the branch leaves the lockfile as it was ("Lockfile is up to date").
- No doc in this repo mentions the pinned entry.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/8
<!-- SECTION:FINAL_SUMMARY:END -->
