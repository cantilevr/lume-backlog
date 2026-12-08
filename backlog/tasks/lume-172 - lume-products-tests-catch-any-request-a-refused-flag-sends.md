---
id: LUME-172
title: lume products' tests catch any request a refused flag sends
status: To Do
assignee: []
created_date: '2026-12-08T20:35:47Z'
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
