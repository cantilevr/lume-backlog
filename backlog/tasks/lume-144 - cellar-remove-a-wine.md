---
id: LUME-144
title: 'cellar: remove a wine'
status: Done
assignee: []
created_date: '2026-12-08T15:25:55Z'
updated_date: '2026-12-11T13:28:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-143
type: feature
project: lume-api
ordinal: 119000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

Built from `use-cases/remove-wine.md`. Builds `RemoveWine`, `WineStore.remove`, `WineRepository.delete`, `WineController`'s `DELETE` and `WineRemoved`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `DELETE .../cellar/wines/{wineId}?version=` removes the wine and its listing in one transaction. It's then gone from the list and answers 404.
- [x] #2 A stale version is refused with `conflict.stale`, and an unknown wine with 404 `cellar.wine.not_found`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/cellar/use-cases/remove-wine.md` and the `remove` flow in `application.md`.

- **Web:** `WineController` gets `DELETE /accounts/{accountId}/cellar/wines/{wineId}?version=`, `@RequestParam version: Long` (missing: 400 `request.malformed` on `version`, as the logo's removal), answering 204, refusing `conflict.stale` and `cellar.wine.not_found`.
- **Use case:** `RemoveWine` (`cellar:wines:remove`), its `Command(account, wine, version) : Command<Unit>, ForAccount`.
- **Store:** `WineStore.remove` locks the wine with `lock(account, id)` (404 when none, 409 `conflict.stale` when the version differs), then `delete(account, id, version)` (its grapes by the cascade), then `ListingApi.remove(account, id)` (the listing, offers and texts), then publishes `WineRemoved`, all in the one transaction. It holds the lock, so `delete` answering false is a bug: `check`.
- **Repository:** `delete(account, id, version): Boolean`, filtered by the account as well as the policy.
- **Event:** `WineRemoved(header, wine)`, no `subject` yet, as `WineChanged`.
- **Tests:** `RemoveWineTest` (use case), `RemoveWineWebTest`, `WineRepositoryTest.Delete`.
- **Docs:** `persistence.md` and `application.md` (`delete(account, id, version)`, and that it exists), `remove-wine.md` (the flow's `lock(account, wine)` and `delete`), `testing.md` (the new fixtures), `openapi.json`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before coding: `delete` takes the account, `delete(account, id, version)`, filtering by it as well as the policy, as `patterns/tenancy.md` asks and as `lock(account, id)` does since LUME-143; the docs' `delete(id, version)` follows.
- "In one transaction" is tested by removing a wine whose listing is already gone (`WineBuilder.removeListing`): `ListingApi.remove` refuses with `listing.not_found` after the wine's row was deleted, and the wine and its grapes are still there, with no `WineRemoved`. That needed two fixtures, `WineBuilder.delete()` and `removeListing()`, which `testing.md` now describes.
- `ListingApi.remove` takes no version: the wine's version, checked under its lock, guards the listing, as in `change`.
- After a fresh-context review (second commit): a test that a retry with the same command id answers as the first remove did, publishing nothing again; `remove-wine.md` says it publishes `WineRemoved`, as its siblings say of theirs; a repository test renamed to say the version isn't the wine's, rather than that it moved on. Left as they are: a test of two removes at once (the docs promise nothing there), and `listing.not_found` from `ListingApi.remove`, which the wine's lock makes unreachable outside the one-transaction test.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/75
<!-- SECTION:FINAL_SUMMARY:END -->
