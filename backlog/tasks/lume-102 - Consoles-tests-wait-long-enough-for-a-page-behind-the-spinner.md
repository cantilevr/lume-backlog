---
id: LUME-102
title: Console's tests wait long enough for a page behind the spinner
status: Done
assignee: []
created_date: '2026-12-08T14:04:54Z'
updated_date: '2026-12-08T14:22:00Z'
labels:
  - console
milestone: m-0
dependencies: []
priority: low
type: bug
project: lume-console
ordinal: 85000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Console's route tests wait for a page with Testing Library's default 1 second. An account's page shows the router's spinner once loading passes 300 ms and keeps it at least 500 ms (defaultPendingMs and defaultPendingMinMs in src/app/router.tsx), so on a slow CI runner, where the first test of a file runs about ten times slower than locally while Chromium starts for the ui project, the page can't appear before about 800 ms plus rendering, and the wait runs out: logo-field.test.tsx's first test failed at 1,054 ms and passed on a rerun at 1,464 ms. The tests' wait is raised to 3 seconds in the test setup, which leaves room for the spinner on a slow runner without slowing any passing test.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A test that waits for an account's page passes when the account takes more than 300 ms to load, so the spinner shows and holds for 500 ms; a test makes that slow load
- [x] #2 The whole unit suite passes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Raise Testing Library's `asyncUtilTimeout` to 3 seconds in `test/setup.ts`, which both the unit and the ui projects load, so every `findBy` and `waitFor` waits long enough for a page behind the router's spinner (`defaultPendingMs` 300 and `defaultPendingMinMs` 500 in `src/app/router.tsx`) on a slow runner.
- Add a test that makes an account load slowly, past 300 ms, so the spinner shows and holds, and waits for the account's page with the default wait. With the old 1 second it fails; with 3 it passes.
- Update the testing doc.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Cause: `logo-field.test.tsx`'s first test failed on CI at 1,054 ms waiting for the Logo group, and passed on a rerun at 1,464 ms. Locally it takes about 100 ms. On CI the first test of a file runs about ten times slower, while Chromium starts for the ui project; once the account's load passes 300 ms the router's spinner shows and holds 500 ms, so the page can't appear before about 800 ms plus rendering.
- Route code splitting isn't the cause: turning `autoCodeSplitting` off in tests changed the suite's times by under 5%.
- The new test answers the account after 2 seconds: `findByRole` starts once the spinner shows, at about 350 ms, so the page comes about 1.65 seconds into the wait, well past the old 1 second (it fails there) and well inside 3. It proves a page more than a second behind the spinner is found; the 500 ms minimum itself is `platform`'s, tested in `_signedIn.test.tsx`.
- Vitest's per-test limit is 10 seconds (`vitest.config.ts`), so a test with two slow waits ends on Testing Library's error, not on Vitest's 5-second default.
- Review: the same family of real-time races remains in `_signedIn.test.tsx` (the 200 ms and 250 ms sleeps) and `choose-account-page.test.tsx` (the skeleton behind a 1-second delay); a longer wait can't help those, so they're a draft for a later task.
- `_signedIn.test.tsx`'s spinner test passed `{ timeout: 2000 }`, now shorter than the default, so it's gone.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/22
<!-- SECTION:FINAL_SUMMARY:END -->
