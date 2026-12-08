---
id: LUME-116
title: lume invite's lists stop at their ends instead of wrapping round
status: In Progress
assignee: []
created_date: '2026-12-08T15:13:08Z'
updated_date: '2026-12-08T15:52:00Z'
labels:
  - cli
dependencies: []
priority: low
type: bug
project: lume-cli
ordinal: 92000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume invite asks for the language and the products as lists (@inquirer/prompts select and checkbox), which loop by default: moving past the last product wraps back to the first, and the list scrolls round as if it never ended. The user wants each list to stop at its ends. The lists are given loop: false, and invite.md says so where it describes how each flag is asked.

Built from: lume-cli src/invite/questions.ts; docs/commands/invite.md, When it asks
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Moving down past the last product, or up past the first, stays where it is
- [ ] #2 The same holds for the language
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `src/invite/questions.ts`: give the language's `select` and the products' `checkbox` `loop: false`, so moving past either end of a list stays where it is.
- `test/invite.test.ts`: under "with no flags, at a terminal", check that both prompts are asked with `loop: false`.
- `docs/commands/invite.md`, When it asks: say each list stops at its ends.
<!-- SECTION:PLAN:END -->
