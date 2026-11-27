---
id: LUME-37
title: CI and publishing
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T04:04:00Z'
labels:
  - cli
milestone: m-0
dependencies:
  - LUME-36
type: chore
project: lume-cli
ordinal: 37000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-6 Versions, First versions; lume-cli docs/conventions.md CI
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every PR runs format, lint, types, tests and commitlint, and shows the next version: the larger of the manifest comparison's bump and the admin client's, when the PR upgrades it, and at least a patch; 0.1.0 when there is no release
- [ ] #2 A merge into the integration branch publishes @cantilevr/lume-cli to GitHub Packages and stores the manifest on its release; `npm i -g @cantilevr/lume-cli` then `lume --help` works; a push to main never releases
- [ ] #3 A PR template with "Plan", "Implementation notes" and "Docs to update"; Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`; task status through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
