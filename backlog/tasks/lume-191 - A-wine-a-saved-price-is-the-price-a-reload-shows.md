---
id: LUME-191
title: 'A wine: a saved price is the price a reload shows'
status: To Do
assignee: []
created_date: '2026-12-11T16:56:59Z'
updated_date: '2026-12-13T17:06:43Z'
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
- [ ] #1 A price typed on a wine's page and saved is the price a reload shows, every time, in Chromium and WebKit
- [ ] #2 The end-to-end test that changes a wine's price and reloads passes 100 repeats in Chromium on CI
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
