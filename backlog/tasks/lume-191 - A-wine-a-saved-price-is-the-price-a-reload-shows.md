---
id: LUME-191
title: 'A wine: a saved price is the price a reload shows'
status: Done
assignee: []
created_date: '2026-12-11T16:56:59Z'
updated_date: '2026-12-13T17:52:00Z'
labels:
  - cellar
dependencies: []
type: bug
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The end-to-end test "opens a wine by its address, changes its price, and finds it changed after a reload" (lume-console `e2e/cellar.spec.ts`) sometimes fails in Chromium only: after Save shows "Saved" and the page reloads, Price reads 12.50 instead of 14.00. It failed on LUME-188's CI run (2026-12-11, run 48810296273) and on LUME-150's first run (run 48828739816), and passed when run again; it hasn't failed in the 25 or so runs since. WebKit has passed every time.

The cause isn't known, and it may be the app's, not the test's: the save that "Saved" announced didn't carry the typed price. Possibilities: the form resetting to the loaded wine after the heading shows, wiping the typed value before Save; "Saved" matching before the save the test means; the reload racing the save; or the price field taking the typed value late in Chromium. Running the test with `--repeat-each` should reproduce it.

Decided with the user (2026-12-13): one task holds the investigation and the fix. The cause goes in the pull request; if the app loses a typed value, the fix comes with a page test for it.

Found during LUME-150 (2026-12-11).

Built from: lume-console `e2e/cellar.spec.ts`, `src/features/cellar/pages/wine-page.tsx`, `src/platform/forms/use-lume-form.ts`

Integration branch: bug/wine-page-fixes
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A price typed on a wine's page and saved is the price a reload shows, every time, in Chromium and WebKit
- [x] #2 The end-to-end test that changes a wine's price and reloads passes 100 repeats in Chromium on CI
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The cause is found (see Implementation notes): it's the test, not the app. The app never loses a typed price.

- In `e2e/cellar.spec.ts`, "opens a wine by its address, changes its price, and finds it changed after a reload" waits for `getByText("Saved", { exact: true })`, like every other end-to-end test that waits for "Saved", instead of `getByText("Saved")`.
- Verify with `--repeat-each` locally in Chromium and WebKit, then 100 repeats in Chromium on CI.
- No page test: the app doesn't lose a typed value, so the decision of 2026-12-13 doesn't call for one.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Reproduced locally: 3 failures in 400 runs in Chromium (`--repeat-each=400 --workers=16`), each one reading 12.50 after the reload.
- In a failing trace, the `PUT` started at 6533 ms, the wait for "Saved" passed at 6574 ms and the reload began at 6580 ms. The `PUT` had no answer yet (`net::ERR_ABORTED`), so the reload aborted the save before the API applied it.
- The wait passed early because `getByText("Saved")` is a case-insensitive substring match. Once the price changes, Discard appears beside Save, and their group's text is "SaveDiscard", which contains "saved". So the locator matched the buttons' group as soon as Save was clicked, before the form's own "Saved" status appeared. Logging every run showed the wait passing before the `PUT` answered in all of them. The test only failed when the reload also beat the save to the API, which made it rare and timing-dependent.
- The form shows "Saved" only after the `PUT` answers (`useLumeForm`'s `save`), so a wait on that exact text can't pass before the price is stored.
- Ruled out along the way: the browser's HTTP cache (the API answers `Cache-Control: no-store`, and the change is a `PUT` to the wine's own address) and the form resetting before Save (Save stays disabled until a change).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/57
<!-- SECTION:FINAL_SUMMARY:END -->
