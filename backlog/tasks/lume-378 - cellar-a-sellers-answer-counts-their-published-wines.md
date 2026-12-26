---
id: LUME-378
title: 'cellar: a seller''s answer counts their published wines'
status: To Do
assignee: []
created_date: '2026-12-26T12:39:52Z'
updated_date: '2026-12-26T14:56:35Z'
field_updated_at:
  content: '2026-12-26T14:56:35.175Z'
labels:
  - lume-api
  - cellar
dependencies:
  - LUME-393
type: chore
ordinal: 299000
workflow_history:
  - at: '2026-12-26T12:39:53Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`GET /cellar/sellers/{address}` also answers `wineCount`, the number of wines the seller has published. lume-cellar reads the seller before the wines, so the count tells it whether to ask for the whole catalogue or one filtered page.

`GetSeller` gets it from a new `WineReader.countPublished(account)`, which calls the existing `WineRepository.count(account, WineQuery(status = PUBLISHED))`. No new SQL.

```mermaid
classDiagram
  class GetSeller {
    +execute(Query) SellerView
  }
  class WineReader {
    +filters(account) WineFilters
    +countPublished(account) Long
  }
  class WineRepository {
    +count(account, WineQuery) Long
  }
  class SellerView {
    +Long wineCount
  }
  class SellerResponse {
    +Long wineCount
  }
  GetSeller --> WineReader
  WineReader --> WineRepository
  GetSeller ..> SellerView
  SellerResponse ..> SellerView
```

```mermaid
sequenceDiagram
  participant UC as GetSeller
  participant SR as SellerReader
  participant Rd as WineReader
  participant Repo as WineRepository
  UC->>SR: resolve(address)
  UC->>Rd: filters(account)
  UC->>Rd: countPublished(account)
  Rd->>Repo: count(account, status PUBLISHED)
  UC-->>UC: SellerView, with wineCount
```

Starts once `chore/commit-hash-versions` has landed (LUME-393 merges just before it does).

Integration branch: chore/browser-filtering

Docs to update: lume-api's cellar `use-cases/get-seller.md`, `application.md` and `web.md`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A seller's answer has `wineCount`, the number of their published wines; drafts and other sellers' wines don't count
- [ ] #2 A seller with no published wines answers `wineCount` 0
- [ ] #3 `openapi.json` has `wineCount` as a required integer
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
