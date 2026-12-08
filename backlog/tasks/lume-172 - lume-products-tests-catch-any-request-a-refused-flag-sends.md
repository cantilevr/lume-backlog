---
id: LUME-172
title: lume products' tests catch any request a refused flag sends
status: In Progress
assignee: []
created_date: '2026-12-08T20:35:47Z'
updated_date: '2026-12-08T20:40:00Z'
labels:
  - cli
dependencies: []
type: chore
project: lume-cli
ordinal: 147000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The tests in `test/products.test.ts` that check a refused flag sends nothing (from LUME-69, around line 232) assert `received` is empty, but `received` (`test/api.ts`, `receive`) records only requests a handler answered, and those tests install none: a request sent anyway leaves it empty, so the assertion cannot fail. The tests still fail through their exit code and stderr checks today. LUME-117 fixed the same in `test/invite.test.ts` with a handler that records every request; found in its fresh review (lume-cli PR #10).

Built from: lume-cli test/products.test.ts, test/api.ts, test/invite.test.ts

Integration branch: chore/products-tests-catch-sends
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Each products test that checks a refused flag sends nothing fails when the command sends a request
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
In `test/products.test.ts`, the "checked before sending" block gets a `beforeEach` that installs `noContent(method, `${products}/:product`)`, the same way LUME-117 made `test/invite.test.ts` install `answer("post", invites, invited())` for its own "checked before sending" block. A request sent anyway is then answered and recorded in `received`, so `expect(received).toEqual([])` fails. Nothing changes in `test/api.ts`: the existing builders already record what they answer.

Verified by mutation: drop the `throw` in `src/products/request.ts` that refuses the flags, check the "sends nothing" tests fail on `received`, then restore.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- LUME-117's change is on `foundation/sign-in`, not yet on `main`, but it needs no shared helper: its fix is a `beforeEach` using the existing `answer` builder, so this applies the same pattern with `noContent`.
<!-- SECTION:NOTES:END -->
