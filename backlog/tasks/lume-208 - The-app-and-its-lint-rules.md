---
id: LUME-208
title: The app and its lint rules
status: To Do
assignee: []
created_date: '2026-12-15T00:43:23Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-207
type: chore
project: lume-cellar
ordinal: 166000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-cellar `docs/conventions.md` (stack, Running, the lint rules), `patterns/layout.md` (the tree, `%5Fhealth/route.ts`), `patterns/language.md` (messages in both languages).

Console's lint rules are the model; the rule that pages and components are made only of `ui/`'s is Console's own.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Its pull requests move their task's status, as LUME-4 does for the other repos
- [ ] #2 The production build serves a page drawn with lume-tokens, with its text in Portuguese and in English
- [ ] #3 A message missing in one language fails the type check (checked by hand in the PR)
- [ ] #4 The health path answers 200
- [ ] #5 Console's lint rules apply, with its rule that pages and components are made only of `ui/`'s components; each rule fails on a violation (checked by hand in the PR)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
