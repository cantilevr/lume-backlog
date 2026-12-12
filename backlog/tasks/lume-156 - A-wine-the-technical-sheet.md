---
id: LUME-156
title: 'A wine: the technical sheet'
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:25Z'
updated_date: '2026-12-12T13:21:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-154
  - LUME-155
type: feature
project: lume-console
ordinal: 131000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Catalogue, Technical sheets.

Built from `docs/pages/wine.md` (`SheetField`, a `FileRow`; `removeSheetBodyEarly`). Builds the `FileRow` component. Designs: `#wine-sheet-none` through `#wine-sheet-no-permission`.

It bumps the client to the version with LUME-155, adding the `cellar.sheet.*` rows.

This task closes the slice. Check, in production: upload a technical sheet and open it from the wine's page.

Docs to update: doc-4, the seller's flow: a wine: the technical sheet.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner uploads a PDF, opens it from the page, and removes it.
- [ ] #2 Every sheet state shows as designed, in both languages, the read-only row with a sheet included. A 409 on the sheet's buttons reloads the wine and shows the toast.
- [ ] #3 An end-to-end test uploads a PDF and opens it.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/wine.md` (A wine: The technical sheet, Calls, States, Text). Designs `#wine-sheet-none` through `#wine-sheet-no-permission`.

- **Client:** `@cantilevr/lume-api-client` 4.1.0 → 4.2.0, the version with LUME-155's sheet calls and `cellar.sheet.*` codes. Not 4.3.0, which brings LUME-157's filters, for LUME-159.
- **`ui/FileRow`:** a new component. It is a bordered row with an icon, a name (a link when there is an `href`, opening in a new tab), a line under the name, a spinner while busy, actions on the right, and a destructive border when invalid. It takes a dropped file the way `ImageFrame` does. I'm building only what the sheet needs; the tick and the error that `features.md`'s table lists wait for the import, which needs them.
- **`api/`:** `usePrepareSheetUpload` with `checkedSheet` and `acceptedSheetTypes`, all from `schemas.PrepareSheetUploadBody` as the photo does. `useChangeSheet` and `useRemoveSheet` work as the photo's do: each runs `inTurn` on the wine's query key, sends the cache's version, puts the answer in the cache, reloads the wine lists, calls `reloadAfterRefusal`, and calls `onChanged` so the form takes the version.
- **`uploadToStorage`** takes a timeout: the photo keeps 60 s and the sheet gets 120 s.
- **`SheetField`** replaces the placeholder. It shows a `FileRow` with a PDF icon, "Technical sheet" opening `sheetUrl` and "PDF", and Change and Remove beside it. With no sheet it shows "Upload a technical sheet" as a `FileButton` for PDFs. While uploading, the row shows a spinner and "Uploading". The hint carries "Saved" for 3 s (`useSavedFor`). A wrong type or a file too large is caught before sending. A failure keeps the old sheet and shows the sentence and the reference. Removing asks in a `ConfirmDialog` (`removeSheetBodyEarly`). A 409 `conflict.stale` reloads the wine and shows the toast. A dropped PDF uploads (agreed). The buttons and the drop wait while the form saves, as the photo's do (agreed). Without the sheet's permissions the row shows without Change and Remove, and "Not set" when there is no sheet. The read-only page shows the row with no hint and no actions, or "Not set".
- **The page:** in the editor, `PhotoField` and `SheetField` sit side by side from `md` up, as designed; `WineReader` passes the wine.
- **Text:** the sheet's keys, and `cellar.sheet.*`, in both languages.
- **Tests:** unit tests for the hooks, `FileRow`, `SheetField` (every state, both languages, the 409 toast) and the page. An end-to-end test in `e2e/cellar.spec.ts` uploads a PDF and opens it.
- **Docs:** `wine.md`, which names the drop on the sheet and the buttons waiting while the form saves; `data.md` Versions, which adds the sheet to the turn; `features.md`, `FileRow`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- I asked about two things `wine.md` didn't settle. The sheet takes a dropped PDF, on the row or on the empty field. Its buttons wait while the form saves, as the photo's do.
<!-- SECTION:NOTES:END -->
