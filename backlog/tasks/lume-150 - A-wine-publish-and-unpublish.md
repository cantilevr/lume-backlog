---
id: LUME-150
title: 'A wine: publish and unpublish'
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:10Z'
updated_date: '2026-12-11T16:33:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-148
  - LUME-149
type: feature
project: lume-console
ordinal: 125000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Catalogue, Publishing.

Built from `docs/pages/wine.md` (Publish, `MissingAlert`, the button-409 toast). Designs: `#wine-draft-missing`, `#wine-draft-complete`, `#wine`, `#wine-publishing`, `#wine-save-before-publish`, `#wine-publish-failed`, `#wine-unpublish-failed`, `#wine-publish-incomplete`, `#wine-changed-on-button`, `#wine-no-publish`.

It bumps the client to the version with LUME-149, adding its codes.

This task closes the slice. Check, in production: publish a wine and see the home's published count go up.

Docs to update: doc-4, the seller's flow: a wine: publish and unpublish.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Publish is off while something is missing, and the alert names what's missing ("the producer, the alcohol and a format").
- [ ] #2 Publishing with unsaved changes asks to save first. Unpublish takes it back to a draft. A 409 on Publish, Unpublish or Remove reloads the wine and shows the toast. Without `cellar:wines:publish` or `:unpublish` there's no Publish or Unpublish.
- [ ] #3 An end-to-end test publishes a wine and sees it Published in Wines.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/wine.md` (Publish, `MissingAlert`, the button-409 toast) and its designs: `#wine-draft-missing`, `#wine-draft-complete`, `#wine`, `#wine-publishing`, `#wine-save-before-publish`, `#wine-publish-failed`, `#wine-unpublish-failed`, `#wine-publish-incomplete`, `#wine-changed-on-button`, `#wine-no-publish`.

- **Client:** `@cantilevr/lume-api-client` 4.0.0, already on `cellar/catalogue`, carries LUME-149 (`publishWine`, `unpublishWine`, their permissions and codes), so no bump is needed.
- **Hooks**, in `features/cellar/api/`: `usePublishWine` (`PUT .../published`) and `useUnpublishWine` (`DELETE .../published?version=`). Each sends the cache's version, puts the answer in the cache, and loads the account's wine lists and counts again. On `conflict.stale` or `cellar.wine.incomplete` the wine reloads. On `cellar.wine.not_found` the lists and the wine reload, so the page shows "This wine was removed.". `useRemoveWine` already does this recovery, so it moves into one shared helper used by all three.
- **`MissingAlert`**, in `features/cellar/components/`: for a draft with something missing, "Not published yet" and "To publish, add …", from the wine's `missing` through `missingText`. It always reads the wine in the cache. A publish refused as incomplete reloads the wine, so the alert shows what the refusal named (agreed; `wine.md` is reworded to say so).
- **The page:** in the header, Publish on a draft (disabled while `missing` isn't empty) with `cellar:wines:publish`, and Unpublish (outline) on a published wine with `cellar:wines:unpublish`. Each button is disabled at once, then shows its spinner (`useDelayedPending`). A failure shows its toast ("Couldn't publish…" / "Couldn't unpublish…", with the reference when there's one), and a 409 shows the `changedElsewhere` toast. The form and the header move under one editor, so Publish can see the form's unsaved changes.
- **Save and publish** (agreed): with unsaved changes, Publish opens `ConfirmDialog` "Save your changes before publishing?", with Save and publish (not destructive) and Cancel. The dialog stays open with its spinner, Cancel and Escape waiting, until the save and then the publish answer. A failed save closes it and shows in the form. A failed publish closes it and shows its toast. To support this, `ConfirmDialog` gets an optional description and a non-destructive confirm, and `useLumeForm`'s `submit` answers whether it saved (`forms.md` updated).
- **Tests:** the hooks' tests (permission, cache, recoveries), `MissingAlert`'s, `ConfirmDialog`'s new variant, `useLumeForm`'s `submit` result, the page's states (owner: the page), and an end-to-end test that publishes a wine and sees it Published in Wines (`testing.md`'s list updated).
<!-- SECTION:PLAN:END -->
