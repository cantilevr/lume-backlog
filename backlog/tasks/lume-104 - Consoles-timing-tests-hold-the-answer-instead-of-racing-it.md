---
id: LUME-104
title: Console's timing tests hold the answer instead of racing it
status: In Progress
assignee: []
created_date: '2026-12-08T14:36:43Z'
updated_date: '2026-12-08T14:37:00Z'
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
- [ ] #1 The spinner's 500 ms minimum is checked with you known as soon as the spinner shows, so a slow runner can't fail it
- [ ] #2 Load the latest's busy state and an action's pending state are checked while their answer is held, so a slow runner can't fail them
- [ ] #3 A test that checks something didn't happen checks it once the work that would have done it has settled, not after a fixed sleep
- [ ] #4 The testing doc says how a test holds an answer, and the whole suite passes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- A small test helper, `holdAnswer()`, in `src/platform/testing/`: a promise a handler awaits, and `release()`, released by `onTestFinished` too, so a failing test never leaves a handler waiting.
- `_signedIn.test.tsx`: the 500 ms test holds `/identity/me`, finds the spinner, releases you, and expects the spinner shown at least `pendingMinMs`; the blank page holds you too, so the spinner surely comes; both take `pendingMs` and `pendingMinMs`. `watchSpinner` disconnects itself when the test ends.
- `choose-account-page.test.tsx`: the skeleton uses `holdAnswer()`.
- `use-lume-form.test.tsx`, Load the latest, and `use-action.test.tsx`, pending: hold the answer, check the busy state, release, check it's done.
- The absence checks: wait for the work that would have done it to settle (the save finished, the mutation or query idle), then check, instead of sleeping.
- `docs/patterns/testing.md`: a line on holding an answer.
<!-- SECTION:PLAN:END -->
