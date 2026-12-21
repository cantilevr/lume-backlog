---
id: LUME-330
title: 'listing: check a listing without writing it'
status: In Progress
assignee: []
created_date: '2026-12-18T23:02:08Z'
updated_date: '2026-12-21T16:35:00Z'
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
- [ ] #1 `check` refuses a new listing exactly as `create` would, and writes nothing
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `ListingApi.check(account, listing, languages)`: `ListingApiImpl` maps the `NewListing` with `FrontDoorTypes.content`, as `create` does, and calls `ListingStore.check`.
- `ListingStore.check(@InAccount account, content, languages)`, `@Transactional` so it joins the caller's transaction: calls `Listing.create` on the content and drops the result, calling no repository. Both steps of `create`'s refusals (the values, then what spans the listing) are `check`'s by the same code.
- `ListingCheckTest`, through the front door, inside a command: `check` and `create` refuse the same inputs alike (same refusal, same codes on the same fields) for a value's rule and for one that spans the listing; `check` accepts what `create` accepts, and writes nothing (no rows in the account's listing tables).
<!-- SECTION:PLAN:END -->
