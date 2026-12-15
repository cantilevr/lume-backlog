---
id: LUME-210
title: Versions and images
status: To Do
assignee: []
created_date: '2026-12-15T00:43:28Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-209
type: chore
project: lume-cellar
ordinal: 168000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-cellar `docs/conventions.md` (Versions, Deploys) and doc-6 (Versions, Rebuilds): a patch on every merge, as Console.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every pull request shows its computed `version`, a check required by the ruleset (by you)
- [ ] #2 A merge into the integration branch tags 0.1.0, then a patch on each later merge, and pushes the arm64 image to GHCR tagged with the version and the commit SHA
- [ ] #3 A rebuild run by hand (`release.yml`) releases the integration branch's head; a push to main never releases
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
