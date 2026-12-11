---
id: LUME-148
title: 'A wine: remove'
status: Done
assignee: []
created_date: '2026-12-08T15:26:05Z'
updated_date: '2026-12-11T16:22:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-147
  - LUME-144
type: feature
project: lume-console
ordinal: 123000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

Built from `docs/pages/wine.md` (Remove; `removeWineBodyEarly`, until Shared catalogue). Designs: `#wine-remove`, `#wine-removing`, `#wine-remove-failed`, `#wine-no-remove`.

This task closes the slice. Check, in production: change a wine's price, reload and see it, then remove the wine.

Docs to update: doc-4, the seller's flow: a wine: remove.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Remove asks first, then removes the wine and goes back to Wines, without it.
- [x] #2 A slow or failed removal shows as designed. Without `cellar:wines:remove` there's no Remove.
- [x] #3 An end-to-end test removes a wine.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/pages/wine.md` (Remove; the states Removing, Removing waiting, Couldn't remove, Changed by someone else on a button, Removed by someone else, Without `cellar:wines:remove`), `docs/patterns/errors.md`, `access.md`, `data.md` and the designs `#wine-remove`, `#wine-removing`, `#wine-remove-failed`, `#wine-no-remove`.

- `useRemoveWine(accountId, wineId)` in `features/cellar/api/`: `useAction` with `permissionOf.removeWine`, sending the cache's version. Once done, it drops the wine from the cache (so coming back opens it from the API) and reloads the wine lists and counts (`reloadWineLists`).
- `WinePage`'s header gets, with `cellar:wines:remove`, a "More" menu (`DropdownMenu`, a ghost icon button) holding Remove, destructive. Without it, no menu.
- Remove opens `ConfirmDialog`: "Remove this wine?", `removeWineBodyEarly`; its Remove shows the spinner after `useDelayedPending`, and Cancel and Escape wait while it runs.
- Done: go to Wines, ignoring the leave guard (agreed: confirming Remove is the decision), with a toast "Wine removed.".
- Failed: no answer, a 5xx or any other code: a toast "Couldn't remove the wine. Try again.", with the reference when there's one. 409 `conflict.stale`: the wine refetches, and the toast "This wine was changed by someone else. Check it and try again."; what's typed stays. 404 `cellar.wine.not_found`: the lists and the wine reload, and the page shows "This wine was removed.". 403: the platform's handler, no toast of our own.
- Tests: a hook test for `useRemoveWine` (permission, cache), page tests for each state above and without the permission, and an end-to-end test that removes a wine.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: after a confirmed Remove, Console goes to Wines without the leave guard asking, even with unsaved changes in the form.

- `docs/pages/wine.md`'s Remove now says where Remove is (the header's "More" menu), that it skips the leave guard, what `useRemoveWine` does to the cache, and what a failure shows. `docs/patterns/testing.md`'s end-to-end list gains removing a wine.
- Before Shared catalogue, the dialog's body is `removeWineBodyEarly`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/50
<!-- SECTION:FINAL_SUMMARY:END -->
