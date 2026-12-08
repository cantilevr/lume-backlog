---
id: LUME-103
title: Console's timing tests stop racing a slow runner
status: Done
assignee: []
created_date: '2026-12-08T14:12:55Z'
updated_date: '2026-12-08T14:23:00Z'
labels:
  - console
milestone: m-0
dependencies: []
priority: low
type: bug
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Some of Console's tests race real time, which a longer wait can't fix (found reviewing LUME-102): _signedIn.test.tsx sleeps 200 ms then expects no spinner, and finds the spinner, sleeps 250 ms and expects it still there; choose-account-page.test.tsx expects the skeleton while the accounts are delayed 1 second. A slow enough runner fails each. They're rewritten to check what happened and when, rather than what is there after a sleep.

Built from: lume-console test/app/routes/_signedIn.test.tsx, test/features/account/pages/choose-account-page.test.tsx; docs/patterns/testing.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The blank page is checked by when the spinner first shows, at 300 ms or later, so a slow runner can't fail it
- [x] #2 The spinner's 500 ms minimum is checked by when it shows and when it goes, so a slow runner can't fail it
- [x] #3 The accounts' skeleton is checked while the accounts are held back until the test has seen it
- [x] #4 The whole unit suite passes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `_signedIn.test.tsx`, the blank page: stop sleeping 200 ms then checking; record when the spinner first shows and expect it 300 ms or more after opening. A slow runner only makes that later.
- `_signedIn.test.tsx`, the 500 ms minimum: stop sleeping 250 ms then checking; watch the spinner with a `MutationObserver`, recording when it's added and removed, and expect it shown at least 500 ms.
- `choose-account-page.test.tsx`, the skeleton: hold the accounts' answer until the test has seen the skeleton, then release it, instead of delaying 1 second.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Each rewritten test checks a lower bound a slow runner can only make larger: the spinner can't show before its 300 ms timer, nor go before 500 ms from showing. Shortening `pendingMs` or `pendingMinMs` to 100 for a moment makes each fail, so they still catch a break.
- With 16 processes keeping the CPU busy, both files passed three runs in a row.
- `Promise.withResolvers` is past the TypeScript target, so the held answer is a plain promise with its `resolve` kept.
- The testing doc doesn't describe how timing is tested, so it's unchanged.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/23
<!-- SECTION:FINAL_SUMMARY:END -->
