---
id: LUME-144
title: 'cellar: remove a wine'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:55Z'
updated_date: '2026-12-11T12:04:00Z'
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
- [ ] #1 `DELETE .../cellar/wines/{wineId}?version=` removes the wine and its listing in one transaction. It's then gone from the list and answers 404.
- [ ] #2 A stale version is refused with `conflict.stale`, and an unknown wine with 404 `cellar.wine.not_found`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/cellar/use-cases/remove-wine.md` and the `remove` flow in `application.md`.

- **Web:** `WineController` gets `DELETE /accounts/{accountId}/cellar/wines/{wineId}?version=`, `@RequestParam version: Long` (missing: 400 `request.malformed` on `version`, as the logo's removal), answering 204, refusing `conflict.stale` and `cellar.wine.not_found`.
- **Use case:** `RemoveWine` (`cellar:wines:remove`), its `Command(account, wine, version) : Command<Unit>, ForAccount`.
- **Store:** `WineStore.remove` locks the wine with `lock(account, id)` (404 when none, 409 `conflict.stale` when the version differs), then `delete(account, id, version)` (its grapes by the cascade), then `ListingApi.remove(account, id)` (the listing, offers and texts), then publishes `WineRemoved`, all in the one transaction. It holds the lock, so `delete` answering false is a bug: `check`.
- **Repository:** `delete(account, id, version): Boolean`, filtered by the account as well as the policy.
- **Event:** `WineRemoved(header, wine)`, no `subject` yet, as `WineChanged`.
- **Tests:** `RemoveWineTest` (use case: removes wine and listing, then gone from the list and `get` is not found; stale; unknown; event), `RemoveWineWebTest` (204, then 404 and absent from the list; 409; 404; no version), `WineRepositoryTest.Delete`.
- **Docs:** `persistence.md` and `application.md` (`delete(account, id, version)`, and that it exists), `remove-wine.md` (the flow's `lock(account, wine)` and `delete`), `openapi.json`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before coding: `delete` takes the account, `delete(account, id, version)`, filtering by it as well as the policy, as `patterns/tenancy.md` asks and as `lock(account, id)` does since LUME-143; the docs' `delete(id, version)` follows.
<!-- SECTION:NOTES:END -->
