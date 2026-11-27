---
id: LUME-33
title: CI
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T04:04:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-32
  - LUME-4
type: chore
project: lume-console
ordinal: 33000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-console docs/conventions.md CI, patterns/testing.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every PR runs format, lint, types, Vitest, commitlint and the build, and Playwright in Chromium and WebKit against the built app alone, until LUME-60 adds the API
- [ ] #2 A PR template with "Plan", "Implementation notes" and "Docs to update"; Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`; task status through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
