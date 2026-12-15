---
id: DRAFT-1
title: Console takes spacing, type, the column and the breakpoint from lume-tokens
status: Draft
assignee: []
created_date: '2026-12-15T14:28:19Z'
labels:
  - console
dependencies:
  - LUME-256
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
LUME-256 adds spacing, text, weight, line height, letter spacing, the column and the breakpoint to lume-tokens, under Tailwind's theme names, so lume-tokens' values win over Tailwind's. For text, weight, line height, letter spacing and the column, Tailwind's utilities read those variables in the browser; spacing reads the base `--spacing`. Tailwind fixes `md:` when it builds, from its own theme, so Console must define it from lume-tokens' breakpoint.

Not part of Cellar: Shared catalogue: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Built from lume-tokens `docs/README.md`; lume-console `docs/conventions.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Changing a lume-tokens value for spacing, text, weight, line height, letter spacing, the column or the breakpoint changes Console's styles to match
- [ ] #2 With lume-tokens' current values, Console's pages look as they did before
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
