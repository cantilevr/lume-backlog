---
id: LUME-145
title: 'A wine: the page and its form'
status: Done
assignee: []
created_date: '2026-12-08T15:25:57Z'
updated_date: '2026-12-11T14:41:00Z'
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
- [x] #1 The wine's page shows its header and the form, filled in. Saving changes it, and Discard puts back what's saved.
- [x] #2 A save refused as stale keeps what you typed and offers "Load the latest". A wine removed by someone else shows "This wine was removed.", and an address whose wine id isn't a UUID shows Page not found.
- [x] #3 A save refused as incomplete shows the form's alert, naming what's missing. Without `cellar:wines:view`, the page shows "No access", checked by a route test.
- [x] #4 An end-to-end test opens a wine by its address, changes its price and sees it after a reload.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Bump `@cantilevr/lume-api-client` to 3.2.0, for `getWine`, `changeWine`, `ChangeWineBody` and `cellar.wine.incomplete`.
- `platform/forms`: `Edits` takes `sends?: 'whole'`; with it, `useLumeForm` sends every field and the version, still counting only the changed ones for Save and Discard (as `forms.md` already says). Tested in `test/platform/forms/` with the editing form.
- Route `/_signedIn/accounts/$accountId/cellar/wines/$wineId`: `beforeLoad` needs `cellar:wines:view`; the loader refuses a `wineId` that isn't a UUID with `schemas.GetWineParams` (`notFound()`, "Page not found"), then loads the wine; `pendingComponent` `WineSkeleton`; its `errorComponent` shows `PageMessage` "This wine was removed." with "Go to Wines" on a 404 `cellar.wine.not_found`, else `PageError`; `head` gives "producer name vintage · account · lume", else "Wine".
- `features/cellar/api/`: `use-wine.ts` (`wineQuery`, `loadWine`, `useWine`, `useReloadWine`, the title); `useChangeWine` (`useAction`, `permissionOf.changeWine`), which puts the answer in the cache and loads the wine lists and counts again; a refusal `cellar.wine.incomplete` is rethrown with `params.fields`, its `missing` read as the `missing.*` keys and joined with `Intl.ListFormat` (`missingText`, which LUME-150's `MissingAlert` will reuse); on `cellar.wine.not_found` the page shows "This wine was removed.".
- `WinePage`: `Page`, `PageHeader` with `WineThumbnail`, the wine's title and `WineStatusBadge` (moved out of the table) in a new badge slot, a `Separator`, then `WineForm` with `useLumeForm({ schema: ChangeWineBody, defaults: valuesOf(wine), action: change, edits: { sends: 'whole', valuesOf, loadLatest } })`, each format keeping its `id`.
- The breadcrumb's last item is the wine's title, read from the cache (agreed with the user), so the shell gets a `wine` place.
- Text: `wine`, `goToWines`, `cellar.wine.incomplete`, `missing.*` in both languages.
- Tests: the page's, the route's, the hooks', the parts', the top bar's, and an end-to-end test.
- Docs: `wine.md`, `features.md`, `shell.md`, `errors.md`, `testing.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- 3.2.0 lists `listing.offer.repeated` (an offer id sent twice, on `offers[i].id`). Console sends each format's id once, so it joins the codes only a bug in Console can cause (`textFor`'s list and `errors.md`), as LUME-128 foresaw ("it can be generic").
- `WineForm` takes either form, the add's or the change's; react-hook-form's types are invariant, so it reads the change's as the add's with one cast, commented: the change holds every field the add does, plus the version and the formats' ids, which have no field.
- `sends: 'whole'` sends the version from the form's starting point, not the values', so a version taken with `takeVersion` is the one sent.
- The wine lists are invalidated with `refetchType: "all"`, as `useAddWine` does: Wines' loader reads its lists with `staleTime: "static"`, which returns an invalidated list without refetching it, so Wines would otherwise show the wine as it was, or a wine that's gone.
- `WineStatusBadge` moved out of `wine-table.tsx` into its own file, for the header; its test moved with it.
- `PageHeader` gets a `badge` slot under the title, as the design draws the status.
- The UUID check is in `loadWine`, so the route's `beforeLoad` checks the permission first.
- "Gone" lives in the wine's query: `useWine` answers `isGone` when its error is `cellar.wine.not_found`. A Save's 404 refetches the wine so its query holds that error; Load the latest's 404 leaves it there; a background reload that finds it gone shows it too (dropping what was typed, since a Save could only get the 404). `loadWine` loads a wine that failed last time from the API, not the cache, as `loadAccount` does, so Back to a removed wine shows it removed.
- A save, and Load the latest, call `router.invalidate()`, as the details do, so the tab's title follows the wine.
- Review (fresh context, two rounds): every point settled. Agreed with the reviewer to keep `WineForm`'s one narrowing cast (generics leave `Path<Values>` unresolved; `UseFormReturn` is invariant), and to use `query(...)` rather than the deprecated `ensureQueryData`/`fetchQuery`.
- The end-to-end test couldn't run locally (no `PACKAGES_READ_TOKEN`); CI runs it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/46
<!-- SECTION:FINAL_SUMMARY:END -->
