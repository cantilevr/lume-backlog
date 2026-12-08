---
id: LUME-172
title: lume products' tests catch any request a refused flag sends
status: Done
assignee: []
created_date: '2026-12-08T20:35:47Z'
updated_date: '2026-12-08T21:26:00Z'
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
- [x] #1 Each products test that checks a refused flag sends nothing fails when the command sends a request
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`test/api.ts` gets `anyRequest()`: an MSW handler for any method and any address that records the request in `received` and answers 204. In `test/products.test.ts`, the "checked before sending" block installs it in a `beforeEach`, so any request a refused flag lets out is recorded and `expect(received).toEqual([])` fails. The block's two `--json` tests also assert nothing was sent. `docs/patterns/testing.md` says how a "sends nothing" test is written.

Verify by mutation: make the command really send despite refused flags, and separately inject a stray request at the command's start; every test in the block must fail on `received`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- LUME-117's fix in `test/invite.test.ts` (on `foundation/sign-in`, not yet on `main`) installs `answer("post", invites, ...)`. That works for invite because it always POSTs to one fixed path. Products sends to a path built from the flags, so a handler for `${products}/:product` missed the bad-account rows (`0193b0c4`, `x`) and `--products ""` (`.../products/`), and any other method or path. A catch-all handler is needed instead. invite's tests are left as they are.
- The first commit on this PR used `noContent(method, `${products}/:product`)`, and its mutation claim was wrong: with only the `throw` removed, `product.parse` throws a ZodError before anything is sent for the bad-key rows, and the bad-account rows sent to unmatched paths, so none failed on `received`. A fresh review caught it; the second commit replaces the handler and the check below replaces the claim.
- Mutation A, a command that really sends: in `src/products/request.ts`, removed the `throw` for problems and replaced `keys.map((it) => product.parse(it))` with `keys as AccountProduct[]`. All 12 tests in the block that reach `productsFrom` (5 "exits 2, sending nothing" rows and "writes the tool's own code with --json", for `on` and `off`) fail on `expect(received).toEqual([])`.
- Mutation B, a stray request: in `src/commands/products/on.ts` and `off.ts`, added `await fetch(`${process.env.LUME_API_URL}/admin/accounts`)` (a GET to another path) before `this.parse`. All 18 tests in the block, for `on` and `off`, fail on `expect(received).toEqual([])`, checked per test with vitest's JSON reporter: the 5 "sending nothing" rows, both `--json` tests and both "without a required flag" tests.
- Both mutations were restored; `pnpm check` passes.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/11
<!-- SECTION:FINAL_SUMMARY:END -->
