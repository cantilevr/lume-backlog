---
id: LUME-194
title: 'cellar: every repository read filters by the account'
status: To Do
assignee: []
created_date: '2026-12-12T17:27:20Z'
updated_date: '2026-12-13T17:06:44Z'
labels:
  - cellar
dependencies: []
type: bug
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-api's tenancy pattern (`docs/patterns/tenancy.md`, Row-level security) holds every query to one account "by a policy on its table, as well as by its own filter". Three of `WineRepository`'s reads have only the policy, so they rely on row-level security alone:

| Method | Filters on |
|---|---|
| `page(request, query)` | the status only |
| `count(query)` | the status only |
| `suggest(field, prefix)` | the prefix only |

`WineReader.suggest` takes the account only for `@InAccount`'s aspect, and suppresses detekt's `UnusedParameter` to do so. `docs/modules/cellar/persistence.md` draws methods still to be built the same way: `WineRepository`'s `findAll(ids)` and `filters()`, and `ImportRepository`'s `find(id)`, `lock(id)`, `runningFileKeys()`, `deleteFinishedBefore(cutoff)` and `runningSince(cutoff)`. (`sheetKeys` has since been built taking the account, and `ListingRepository` already does throughout.)

The fix:
- `page`, `count` and `suggest` take the account and filter `cellar.wine` by `account_id`, `suggest` filtering `cellar.wine_grape` too for grapes. `WineReader` passes the account it already has, so the `@Suppress("UnusedParameter")` and its comment go.
- `persistence.md`'s planned methods take the account in its class diagram and text, so each is built with it. Jobs go account by account (tenancy.md), so the job's ones take it too.
- A Konsist rule, with the other architecture rules (`architecture/StructuralRules.kt`), so it can't come back.

Decided with the user (2026-12-13): the rule covers every module except `account` and `identity`, whose tables and reads go across accounts on purpose, so a new product module is covered without being named. An argument carries the account when its type is `AccountId`, or a type that declares a property of type `AccountId` (`Wine`, `Listing`), whatever the property is called.

```mermaid
classDiagram
  class WineRepository {
    <<interface>>
    +find(account, id) Wine?
    +lock(account, id) Wine?
    +page(account, request, query) Page~Wine~
    +count(account, query) Long
    +insert(wine)
    +update(wine) Wine?
    +delete(account, id, version) Boolean
    +suggest(account, field, prefix) List~String~
    +sheetKeys(account) Set~FileKey~
  }
  class WineReader {
    +get(account, id) WineRecord
    +page(account, request, query) Page~WineRecord~
    +suggest(account, field, prefix) List~String~
  }
  class JooqWineRepository
  JooqWineRepository ..|> WineRepository
  WineReader --> WineRepository
```

Type: bug, against tenancy.md.

Docs to update in lume-api: `docs/patterns/tenancy.md` (names the rule), `docs/modules/cellar/persistence.md` (the methods take the account).

Built from: lume-api `docs/patterns/tenancy.md`, `docs/modules/cellar/persistence.md`, `WineRepository`, `WineReader`, `JooqWineRepository`, `architecture/StructuralRules.kt`

Integration branch: bug/api-fixes
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 In a transaction set to one account, page and count given another account find none of the first account's wines, and the totals agree
- [ ] #2 In a transaction set to one account, suggest given another account offers none of the first account's producers, regions or grapes
- [ ] #3 The architecture tests fail on a repository port method, in any module but account and identity, that takes neither an AccountId nor a type carrying one
- [ ] #4 Every existing list, count and suggestion test passes unchanged
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
