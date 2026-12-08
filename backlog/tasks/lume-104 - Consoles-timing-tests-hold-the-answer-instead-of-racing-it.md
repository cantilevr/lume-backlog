---
id: LUME-104
title: Console's timing tests hold the answer instead of racing it
status: Done
assignee: []
created_date: '2026-12-08T14:36:43Z'
updated_date: '2026-12-08T15:02:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-103
priority: low
type: bug
project: lume-console
ordinal: 86000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Reviewing LUME-103 found more of Console's tests racing real time on a slow runner. _signedIn.test.tsx's 500 ms test answers you at 350 ms against the router's 300 ms pending timer: if the runner stalls, the answer lands before the spinner has drawn, and TanStack's pendingMinMs only starts once it has, so the spinner never shows or shows for less. use-lume-form.test.tsx's "waits on Load the latest while it loads" (delay 200) and use-action.test.tsx's "is pending while the call runs" (delay 100) can miss the busy state if the answer comes first. Others sleep a fixed 10 or 50 ms then check that nothing happened, so they can pass when the code is broken: use-lume-form.test.tsx's 403 alert, access-changed.test.tsx's "leaves the account's own load" and "ignores", logo-field.test.tsx's ignored drop. The races are fixed by holding the API's answer until the test has seen what it checks, then releasing it, and the absence checks by checking once the work that would have done it has settled. Timing tests take the router's pendingMs and pendingMinMs rather than writing 300 and 500, and a test's held answers and observers are released when it ends, even when it fails.

Built from: lume-console test/app/routes/_signedIn.test.tsx, test/platform/forms/use-lume-form.test.tsx, test/platform/access/use-action.test.tsx, test/platform/api/access-changed.test.tsx, test/features/account/components/logo-field.test.tsx; docs/patterns/testing.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The spinner's 500 ms minimum is checked with you known as soon as the spinner shows, so a slow runner can't fail it
- [x] #2 Load the latest's busy state and an action's pending state are checked while their answer is held, so a slow runner can't fail them
- [x] #3 A test that checks something didn't happen checks it once the work that would have done it has settled, not after a fixed sleep
- [x] #4 The testing doc says how a test holds an answer, and the whole suite passes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- A test helper, `answerOnRelease()`, in `src/platform/testing/api.ts`: an MSW handler that waits for `release()`, released by `onTestFinished` too, so a failing test never leaves a handler waiting.
- `_signedIn.test.tsx`: the spinner tests hold `/identity/me`; the 500 ms test finds the spinner, releases you, and expects the spinner shown at least `pendingMinMs`; the tests take `pendingMs` and `pendingMinMs`. `watchSpinner` disconnects itself when the test ends.
- `choose-account-page.test.tsx`: the skeleton uses `answerOnRelease`.
- `use-lume-form.test.tsx`, Load the latest, and `use-action.test.tsx`, pending: hold the answer while checking the busy state.
- The absence checks: check once the work that would have done it has settled, not after a sleep.
- `docs/patterns/testing.md`: how a test holds an answer and checks an absence.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The 500 ms race was TanStack's: `pendingMinMs` only starts once the pending component has rendered, so an answer landing first skips the minimum. Releasing you only after the spinner is found makes the minimum always apply, and the test stronger: you're known at once, yet the spinner must stay.
- "Shows the spinner from 300 ms until you are known" answered at 600 ms against the 300 ms timer, the same race, so it holds the answer too.
- Absence checks, each tied to the point where the work would have happened:
  - the form's 403: the test form shows "Submitted" once react-hook-form's submit has finished (`isSubmitSuccessful`), and the alert, set inside the same submit, is checked then;
  - `reloadAccessOn403`: a reload would start its refetch synchronously, so `queryClient.isFetching()` is 0 straight after the call;
  - the logo dropped while uploading: a second upload would swap the preview synchronously, so the preview is checked unchanged straight after the drop, inside `act`.
- Each rewritten test fails when the code breaks: making the 403 show its alert, reloading on an account's own 403, reloading on another refusal, accepting a drop while busy, and shortening `pendingMs` or `pendingMinMs` each turn the matching test red.
- With 16 processes keeping the CPU busy, the six files passed three runs in a row.
- Review: the router sets its minimum with whole-millisecond `Date.now()` while `watchSpinner` measures with `performance.now()`, so the 500 ms check allows 1 ms. "Ignores a …" also checks no account was loaded.
- Left as they are: `$accountId.test.tsx`'s "more than a second after the spinner shows" (LUME-102) answers after 2 seconds on purpose, to prove the 3-second wait; it's well inside it, not a race. The `delay("infinite")` holds in `logo-field.test.tsx` and `sign-in-page.test.tsx` never answer and race nothing, so the doc's release rule names `answerOnRelease` only.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/24
<!-- SECTION:FINAL_SUMMARY:END -->
