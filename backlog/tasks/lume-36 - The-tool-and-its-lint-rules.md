---
id: LUME-36
title: The tool and its lint rules
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels:
  - cli
milestone: m-0
dependencies:
  - LUME-4
type: chore
project: lume-cli
ordinal: 36000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-cli docs/conventions.md, patterns/commands.md, patterns/configuration.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An oclif tool `lume` whose commands extend LumeCommand, reading LUME_API_KEY and LUME_API_URL as docs/patterns/configuration.md says
- [ ] #2 A missing LUME_API_KEY exits 2 with "Set LUME_API_KEY to the admin key." before calling anything, tested with a test-only command until LUME-50
- [ ] #3 Each rule in docs/conventions.md "Rules lint enforces" fails on a violation
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
