---
id: LUME-146
title: Wines and Add a wine lead to the wine
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:00Z'
updated_date: '2026-12-11T14:44:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-145
  - LUME-144
type: feature
project: lume-console
ordinal: 121000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

Built from `docs/pages/wines.md` and `docs/pages/add-wine.md`. Ends LUME-141's stopgap.

Docs to update: doc-4, the seller adding a wine.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Wines' rows link to the wine's page.
- [ ] #2 Saving a new wine in Add a wine opens its page, not Wines.
- [ ] #3 An end-to-end test adds a wine and lands on its page, then opens it again from Wines.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/pages/wines.md`, `docs/pages/add-wine.md` and `docs/pages/wine.md`.

- **Wines' rows link to the wine.** `WineTable` passes `DataTable`'s existing `rowLink`: a `Link` to `/accounts/$accountId/cellar/wines/$wineId` on the name, whose `after:` covers the row, so the whole row opens the wine. The table's test checks each row's link.
- **Add a wine lands on the wine's page.** `AddWinePage`'s `onAdded(answer)` navigates to `/cellar/wines/{answer.id}`, replacing Add a wine in the history, with `ignoreBlocker`.
- **`useAddWine` puts the answer in the cache as that wine** (`wineQuery`'s key), so the wine's page opens without calling the API, and marks the account's wine lists stale instead of loading them again before it's done: nothing on Add a wine shows them, and Wines and the home card refetch when opened. Its hook test changes to match.
- **"Saved" on landing waits for the photo** (agreed): the wine's page opens with no "Saved"; LUME-154 adds it beside the photo's hint. `add-wine.md`'s Milestones note says so, replacing LUME-141's stopgap note.
- **Tests:** Add a wine's page test lands on the wine's page, in Add a wine's place in the history, without calling `GET` the wine; the end-to-end test adds a wine through Add a wine, lands on its page, then opens it again from Wines' row. `testing.md`'s end-to-end list follows.
<!-- SECTION:PLAN:END -->
