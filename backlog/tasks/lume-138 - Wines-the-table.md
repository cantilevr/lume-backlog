---
id: LUME-138
title: 'Wines: the table'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:40Z'
updated_date: '2026-12-08T15:26:58Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-137
  - LUME-134
type: feature
project: lume-console
ordinal: 113000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/pages/wines.md` (Catalogue's rows). Builds `WineTable`, `WineThumbnail` with the No photo bottle icon until photos come, and Load more. The rows aren't links yet: LUME-146 makes them links to the wine's page.

Designs: `#wines`, `#wines-more`, `#wines-loading-more`, `#wines-load-more-failed`.

Docs to update: doc-4, the seller's flow: wines: the table.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The table lists the wines with their status, and the status filter narrows them, kept in the address (`?status=`). Load more fetches the next page.
- [ ] #2 The price column shows the cheapest format's price, with its size, "12,50 € · 750 ml", and is empty without formats. A wine without a vintage shows "NV", and one without a name "No name".
- [ ] #3 A wine's name shows in your language when the account has it, otherwise in its main one. The states show as designed, in both languages, and an end-to-end test lists wines made through the API. It adds the end-to-end helper `addWine` (`e2e/support/wines.ts`): a signed-in `POST` through the `/api` proxy, with an `Idempotency-Key`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
