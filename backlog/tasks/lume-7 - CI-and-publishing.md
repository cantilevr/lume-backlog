---
id: LUME-7
title: CI and publishing
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T04:04:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-6
type: chore
project: lume-tokens
ordinal: 7000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-6 Versions, lume-tokens labels
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A PR without exactly one of major, minor, patch, no-release fails CI
- [ ] #2 A merge into the integration branch publishes @cantilevr/lume-tokens to GitHub Packages at 0.1.0 first, then at the version the label calls for, tagged in git; a push to main never releases
- [ ] #3 commitlint locally and in CI, a PR template with "Plan", "Implementation notes" and "Docs to update", Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`, task status through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
