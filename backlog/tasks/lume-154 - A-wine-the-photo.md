---
id: LUME-154
title: 'A wine: the photo'
status: Done
assignee: []
created_date: '2026-12-08T15:26:20Z'
updated_date: '2026-12-12T13:12:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-150
  - LUME-153
type: feature
project: lume-console
ordinal: 129000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Catalogue, Photos.

Built from `docs/pages/wine.md` (`PhotoField`, built as `LogoField` is) and `docs/pages/wines.md` (`WineThumbnail` shows the photo). Moves `upload-to-storage.ts` from `features/account/api` to `platform`, since `cellar` can't import another feature's `api/`. Designs: `#wine-photo-none` through `#wine-photo-no-permission`.

It bumps the client to the version with LUME-153, adding `listing.photo.wrong_type`, `too_large` and `not_uploaded`, and updates `docs/patterns/features.md` for the `upload-to-storage.ts` move, in this task's own pull request.

This task closes the slice. Check, in production: a photo uploaded in Console is served from files.lumeserve.com in Wines.

Docs to update: doc-4, the seller's flow: a wine: the photo.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 An owner picks or drops a photo, sees it upload with "Saved" beside it once done, and it shows in the header and in Wines.
- [x] #2 After saving a new wine opens its page, add-wine.md's "Saved" shows beside the photo's hint for 3 seconds.
- [x] #3 A wrong type, too large, a failed upload, and removing, with its failure, show as designed. Without the photo's permissions there are no buttons. A 409 on the photo's buttons reloads the wine and shows the toast. An end-to-end test uploads a PNG and sees it in Wines.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/wine.md` (The photo, the button-409 toast), `docs/pages/wines.md` (`WineThumbnail`) and `docs/pages/add-wine.md` ("Saved" after saving), and their designs: `#wine-photo-none`, `#wine-photo-uploading`, `#wine-photo-done`, `#wine-photo-wrong-type`, `#wine-photo-too-large`, `#wine-photo-failed`, `#wine-photo-remove`, `#wine-photo-remove-failed`, `#wine-photo-no-permission`.

- **Client:** `@cantilevr/lume-api-client` 4.1.0, which carries LUME-153 (`preparePhotoUpload`, `changePhoto`, `removePhoto`, `cellar:photos:*`, and `listing.photo.wrong_type`, `too_large`, `not_uploaded`).
- **`uploadToStorage`** moves from `features/account/api` to `platform/api/` (agreed), since `cellar` can't import another feature's `api/`. `LogoField` imports it from there. `features.md` follows.
- **Hooks**, in `features/cellar/api/`: `usePreparePhotoUpload` with `checkedPhoto` and `acceptedPhotoTypes` from `PreparePhotoUploadBody`, as the logo's; `useChangePhoto` and `useRemovePhoto`, each sending the cache's version, putting the answer in the cache, loading the wine lists and counts again, and on a refusal recovering through `reloadAfterRefusal` (a 409 reloads the wine, a 404 the lists and the wine), as Publish does. Each tells the page the version it sent and the wine it got, so the form takes the new version.
- **`ImageFrame`** takes an optional `icon`, shown in place of the initials (agreed; same 80px square). `features.md`'s row says so.
- **`PhotoField`**, in `features/cellar/components/`, built as `LogoField` is: the bottle when there's none, Upload a photo / Change and Remove with `cellar:photos:upload` and `:change` / `:remove`, the picked file checked before sending, the preview dimmed with a spinner while uploading, "Saved" for 3 seconds, the file refusals under the photo with the file's size, a failure with its reference, the remove dialog and its failure. A 409 refetches the wine and shows the `changedElsewhere` toast, as the header's buttons do; a 404 shows "This wine was removed.". The wine's page shows it in the editor, between `MissingAlert` and the separator. The header's `WineThumbnail` and Wines show the photo from the cache.
- **"Saved" after Add a wine** (agreed): Add a wine navigates with router history state carrying when the wine was saved, and `PhotoField` shows "Saved" for what's left of the 3 seconds. A shared address never shows it, nor a reload after the 3 seconds. `add-wine.md`'s note goes, and `routing.md` says it.
- **Locales:** the photo's keys in `cellar`, and the `listing.photo.*` codes in `listing`'s namespace, in both languages.
- **Tests:** the hooks' (permission, cache, recoveries), `ImageFrame`'s icon, `PhotoField`'s states, the wine page's 409 and Add a wine's "Saved", and an end-to-end test that uploads a PNG and sees it in Wines.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Browser history state survives a reload, so Add a wine passes the save's time (`wineSavedAt`), not a flag. `useSavedFor` takes it as `savedSince` and shows "Saved" for what's left of its time. It sets it in an effect after the first render, so the polite status region starts empty and then changes, and a screen reader announces it.
- Typing `HistoryState` needs `declare module "@tanstack/history"`. pnpm only resolves it as a direct dependency, so `@tanstack/history` 1.162.5 (the router's own version) is added (agreed). The augmentation lives in `photo-field.tsx`, the one place that reads it, and needs the same `consistent-type-definitions` disable as `app/router.tsx`'s.
- `useFocusAfterRemoving` moved from `LogoField` to `platform/document/`, since `PhotoField` needs it too. The one-pixel PNG for end-to-end tests moved to `e2e/support/files.ts`, since two specs use it now.
- Unlike the logo, a 409 on the photo doesn't show a `FormAlert`. Following `wine.md`, the wine refetches through `reloadAfterRefusal` and the `changedElsewhere` toast shows. A 404 shows "This wine was removed.".
- From review: the photo's buttons and drops wait (disabled, not busy) while the form saves, as Publish and Unpublish do. `wine.md` says so.
- **The wine's changes go one at a time** (agreed with you after the first review). Pressing Save while the photo's last `PUT .../photo` was out gave one of the two a 409, though both changes were yours, and the same held both ways and for Publish and Unpublish. Now Save, Publish, Unpublish and the photo's change and removal each wait for the one before on the same wine (`inTurn` in `platform/api/`, keyed by the wine's query key), then read the version it answered. The form reads its version when its turn comes, not when Save is pressed. The photo's turn is only its last request, after the file is in storage. Removing the wine, and the logo with the account details form, are left as they were. Tests: `in-turn.test.ts`, `use-lume-form.test.tsx` "waits its turn, then sends the version the page moved on to meanwhile", and `photo-field.test.tsx` "waits to save the form until the photo's change has answered" and "waits to change the photo until the form's save has answered", and the same wait behind Publish and Unpublish (`wine-page.test.tsx`) and behind Remove photo while the lists reload (`photo-field.test.tsx`). One cost: a request that gets no answer holds the wine's later changes until the client gives up on it, at worst about 2.5 minutes (each attempt times out at 30 s, with up to 4 retries). Docs: `data.md` (Versions), `forms.md`, `features.md`, `wine.md`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/52
<!-- SECTION:FINAL_SUMMARY:END -->
