---
id: LUME-145
title: 'A wine: the page and its form'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:57Z'
updated_date: '2026-12-11T14:20:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-142
  - LUME-144
  - LUME-184
  - LUME-185
  - LUME-186
type: feature
project: lume-console
ordinal: 120000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

Built from `docs/pages/wine.md` (the page, the form's states). The header shows the wine's status as a badge. Publish, Unpublish and `MissingAlert` come in LUME-150. The form sends the whole wine, with `sends: 'whole'` on `useLumeForm`.

It bumps the client and adds `cellar.wine.incomplete` and the `missing.*` keys, since a change can be refused as incomplete (LUME-143).

Designs: `#wine-stale`, `#wine-one-language`, `#wine-gone`, `#wine-save-incomplete`.

Docs to update: doc-4, the seller changing a wine.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The wine's page shows its header and the form, filled in. Saving changes it, and Discard puts back what's saved.
- [ ] #2 A save refused as stale keeps what you typed and offers "Load the latest". A wine removed by someone else shows "This wine was removed.", and an address whose wine id isn't a UUID shows Page not found.
- [ ] #3 A save refused as incomplete shows the form's alert, naming what's missing. Without `cellar:wines:view`, the page shows "No access", checked by a route test.
- [ ] #4 An end-to-end test opens a wine by its address, changes its price and sees it after a reload.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Bump `@cantilevr/lume-api-client` to 3.2.0, for `getWine`, `changeWine`, `ChangeWineBody` and `cellar.wine.incomplete`.
- `platform/forms`: `Edits` takes `sends?: 'whole'`; with it, `useLumeForm` sends every field and the version, still counting only the changed ones for Save and Discard (as `forms.md` already says). Tested in `test/platform/forms/` with the editing form.
- Route `/_signedIn/accounts/$accountId/cellar/wines/$wineId`: `beforeLoad` refuses a `wineId` that isn't a UUID with `schemas.GetWineParams` (`notFound()`, "Page not found"), then `needs(cellar:wines:view)`; the loader loads the wine; `pendingComponent` `WineSkeleton`; its `errorComponent` shows `PageMessage` "This wine was removed." with "Go to Wines" on a 404 `cellar.wine.not_found`, else rethrows to `PageError`; `head` gives "producer name vintage · account · lume", else "Wine".
- `features/cellar/api/`: `useWine` (`wineQuery`, `loadWine`, `useSuspenseQuery`); `useChangeWine` (`useAction`, `permissionOf.changeWine`), which puts the answer in the cache and marks the wine lists and counts stale; a refusal `cellar.wine.incomplete` is rethrown with `params.fields`, its `missing` read as the `missing.*` keys and joined with `Intl.ListFormat` in the page's language (a `missingText` helper LUME-150's `MissingAlert` will reuse); on `cellar.wine.not_found` the page shows "This wine was removed.".
- `WinePage`: `Page`, `PageHeader` with `WineThumbnail`, the wine's title and its status `Badge`, a `Separator`, then `WineForm` with `useLumeForm({ schema: ChangeWineBody, defaults: valuesOf(wine), action: change, edits: { sends: 'whole', valuesOf, loadLatest } })`, each format keeping its `id`. `WineForm`'s values type widens to take the change request's offers' ids.
- The breadcrumb's last item is the wine's title, read from the cache (agreed with the user), so the shell gets a `wine` place.
- Text: `wine`, `cellar.wine.incomplete`, `missing.*`, `goToWines` in both languages.
- Tests: the page's test (filled form, Save sends the whole wine with the version, Discard, stale with Load the latest, incomplete's alert, gone on opening and on Save, axe), the route's (not a UUID → Page not found; without `cellar:wines:view` → No access), the hooks' tests, and an end-to-end test that opens a wine by its address, changes its price and sees it after a reload.
- Docs: `wine.md`, `forms.md`, `routing.md`/`shell.md` where they change, `testing.md`'s end-to-end list.
<!-- SECTION:PLAN:END -->
