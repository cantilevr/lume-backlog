---
id: LUME-330
title: 'listing: check a listing without writing it'
status: Done
assignee: []
created_date: '2026-12-18T23:02:08Z'
updated_date: '2026-12-21T16:55:00Z'
labels:
  - cellar
milestone: m-4
dependencies:
  - LUME-324
type: feature
project: lume-api
ordinal: 275000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Agents, The agent keeps the catalogue.

Built from listing `application.md` (`ListingApi.check`, `ListingStore.check`), `README.md`,
`testing.md` (`ListingCheckTest`).

The class diagram it carries:

```mermaid
classDiagram
  class ListingApi {
    <<interface>>
    +check(account, listing, languages)
  }
  class ListingApiImpl
  class ListingStore {
    +check(@InAccount account, content, languages)
  }
  ListingApiImpl ..|> ListingApi
  ListingApiImpl --> ListingStore
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `check` refuses a new listing exactly as `create` would, and writes nothing
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `ListingApi.check(account, listing, languages)`: `ListingApiImpl` maps the `NewListing` with `FrontDoorTypes.content`, as `create` does, and calls `ListingStore.check`.
- `ListingStore.check(@InAccount account, content, languages)`, `@Transactional` so it joins the caller's transaction: calls `Listing.create` on the content and drops the result, calling no repository. Both steps of `create`'s refusals (the values, then what spans the listing) are `check`'s by the same code.
- `ListingCheckTest`, through the front door, inside a command: `check` and `create` refuse the same inputs alike (same refusal, same codes on the same fields) for a value's rule and for one that spans the listing; `check` accepts what `create` accepts, and writes nothing (no rows in the account's listing tables).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The review found that a refusal from `ListingStore.check` (one that spans the listing, thrown inside the proxy) marked the caller's joined transaction rollback-only. So Add wines would have lost every wine on one wine's refusal, with `UnexpectedRollbackException` at commit. A test reproduced it. `ListingStore.check` is now `@Transactional(noRollbackFor = [Invalid::class])`. Moving `Listing.create` out of the proxy was the alternative, but it would drop the `@InAccount` check that application.md requires. `Invalid` is the only exception `Listing.create` throws, so nothing else is exempted. The listing's `application.md` says so, in the `ListingStore.check` bullet.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/145
<!-- SECTION:FINAL_SUMMARY:END -->
