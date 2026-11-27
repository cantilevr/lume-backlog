---
id: LUME-18
title: CI
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T04:04:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-17
  - LUME-4
type: chore
project: lume-api
ordinal: 18000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-7 Commits, CI; lume-api docs/conventions.md CI
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every PR runs `./gradlew check` and commitlint on its commits and its title
- [ ] #2 A PR template with "Plan", "Implementation notes" and "Docs to update"; a commit-msg hook calling commitlint through pnpm dlx; Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`
- [ ] #3 Task status is reported through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
