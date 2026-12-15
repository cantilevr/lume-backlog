---
id: LUME-220
title: CI and versions
status: To Do
assignee: []
created_date: '2026-12-15T00:43:55Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-218
type: chore
project: lume-site
ordinal: 178000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `docs/conventions.md` (CI, Versions), `patterns/testing.md` (Vitest; Playwright and axe against `wrangler pages dev`), doc-6 (Versions, Rebuilds).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every pull request runs format, lint, types, the tests and the build; Renovate opens its weekly group
- [ ] #2 Its checks are required by lume-site's ruleset (by you)
- [ ] #3 Every pull request shows its computed version; a merge into the integration branch tags 0.1.0, then a patch; a rebuild run by hand (`release.yml`) releases the branch's head; a push to main never releases
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
