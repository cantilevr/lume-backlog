---
id: LUME-330
title: 'listing: check a listing without writing it'
status: To Do
assignee: []
created_date: '2026-12-18T23:02:08Z'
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
