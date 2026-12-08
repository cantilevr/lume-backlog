---
id: LUME-116
title: lume invite's lists stop at their ends instead of wrapping round
status: Done
assignee: []
created_date: '2026-12-08T15:13:08Z'
updated_date: '2026-12-08T18:59:00Z'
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
- [x] #1 Moving down past the last product, or up past the first, stays where it is
- [x] #2 The same holds for the language
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `src/invite/questions.ts`: give the language's `select` and the products' `checkbox` `loop: false`, so moving past either end of a list stays where it is.
- `test/invite.test.ts`: under "with no flags, at a terminal", check that both prompts are asked with `loop: false`.
- `docs/commands/invite.md`, When it asks: say each list stops at its ends.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `loop: false` also stops the list being drawn as if it scrolled round: both prompts pass it to @inquirer/core's pagination.
- The rule sits in the language's and the products' rows of invite.md's When it asks table.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/6
<!-- SECTION:FINAL_SUMMARY:END -->
