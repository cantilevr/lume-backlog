---
id: LUME-32
title: The app and its lint rules
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-7
type: chore
project: lume-console
ordinal: 32000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-console docs/conventions.md, patterns/features.md; lume-tokens docs/README.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Vite, React, TanStack Router and TanStack Query run; `src/ui/` holds shadcn's components on @cantilevr/lume-tokens, with Geist bundled
- [ ] #2 `platform/` sets `data-pointer` on `<html>` to `touch` or `mouse` from `(pointer: coarse)`, and controls are 36px with a mouse and 44px on touch
- [ ] #3 Each rule in docs/conventions.md "Rules lint enforces" fails on a violation, except the `useAction`/`permissionOf` rule, which arrives with LUME-63
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
