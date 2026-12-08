---
id: LUME-105
title: >-
  lume-console exempts every version of our own packages from the release-age
  wait
status: To Do
assignee: []
created_date: '2026-12-04T21:03:15Z'
updated_date: '2026-12-08T15:12:02Z'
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
- [ ] #1 Installing a @cantilevr package version published minutes ago adds no entry to pnpm-workspace.yaml
- [ ] #2 pnpm-workspace.yaml names no single @cantilevr version
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
