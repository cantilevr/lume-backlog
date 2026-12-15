---
id: LUME-209
title: CI
status: To Do
assignee: []
created_date: '2026-12-15T00:43:25Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-208
type: chore
project: lume-cellar
ordinal: 167000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-cellar `docs/conventions.md` (CI) and `patterns/testing.md`. Until task "End-to-end tests against the API", Playwright runs against the built app alone, with no API.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every pull request runs format, lint, types, Vitest, the build, commitlint, and Playwright against the built app; `@cantilevr` packages install in CI
- [ ] #2 Renovate opens its weekly group of minor and patch updates, and a pull request of its own for each new `@cantilevr` package version
- [ ] #3 Its `check`, `e2e` and `commitlint` checks are required by lume-cellar's ruleset (by you)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
