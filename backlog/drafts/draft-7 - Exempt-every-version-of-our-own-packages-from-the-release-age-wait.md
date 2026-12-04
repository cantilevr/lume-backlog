---
id: DRAFT-7
title: Exempt every version of our own packages from the release-age wait
status: Draft
assignee: []
created_date: '2026-12-04T21:03:15Z'
labels:
  - cli
  - console
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
pnpm holds back any package version younger than its minimum release age. Each time a repo upgrades one of our own `@cantilevr` packages to a version that is still new, pnpm adds that exact version to `minimumReleaseAgeExclude` in `pnpm-workspace.yaml`. The entries pile up (lume-console has `"@cantilevr/lume-api-client@1.3.0 || 1.4.1"`), and every upgrade needs another one. We publish these packages ourselves, so the wait guards against nothing for them.

A scope pattern, `"@cantilevr/*"`, exempts every version. It was checked on 2026-12-04 with pnpm 12.23.0: with the pattern, a newly published `@cantilevr/lume-api-admin-client@1.6.0` installed without pnpm adding an entry; without it, pnpm added one.

Repos with per-version entries today: lume-cli, lume-console, lume-designs. A task changes one repo, so when planned this becomes one `chore` per repo. Each replaces its `@cantilevr` entries with the pattern and keeps any other settings in the file. Whether the Engineering conventions should state the rule is for the user to decide.
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
