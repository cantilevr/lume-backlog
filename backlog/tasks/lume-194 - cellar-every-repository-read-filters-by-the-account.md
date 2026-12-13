---
id: LUME-194
title: 'cellar: every repository read filters by the account'
status: Done
assignee: []
created_date: '2026-12-12T17:27:20Z'
updated_date: '2026-12-13T17:30:00Z'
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
- [x] #1 In a transaction set to one account, page and count given another account find none of the first account's wines, and the totals agree
- [x] #2 In a transaction set to one account, suggest given another account offers none of the first account's producers, regions or grapes
- [x] #3 The architecture tests fail on a repository port method, in any module but account and identity, that takes neither an AccountId nor a type carrying one
- [x] #4 Every existing list, count and suggestion test passes unchanged
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `WineRepository.page`, `count` and `suggest` take the account first. `JooqWineRepository` filters `cellar.wine` by `account_id` in each. In `suggest`, the grapes source also filters `cellar.wine_grape.account_id`. `WineReader.page` and `suggest` pass the account they already have, and `suggest`'s `@Suppress("UnusedParameter")` and its comment go.
- `WineRepositoryTest` gets `Page`, `Count` and `Suggest` nests. Each test opens a transaction in one account, `@InAccount`, and calls the repository with another account. It checks that `page` and `count` find none of the first account's wines and that `count` agrees with the page (AC #1). It also checks that `suggest` offers none of the first account's producers, regions or grapes (AC #2). Both go through a small test-only `@Transactional` helper, so the call really runs under the first account's row-level security.
- A Konsist rule `repositoryMethodsWithoutAnAccount`, in `architecture/StructuralRules.kt`, registered in `StructuralRulesTest`. It checks every function of an interface named `*Repository` in a module's `internal.core.application.port` package, for every module but `account` and `identity`. Such a function must have a parameter whose type is `AccountId`, or whose type's class declares a property of type `AccountId` (resolved through Konsist's source declaration). A unit test runs the rule on a small Kotlin source scope, to show that it fails on a method without an account and passes the two allowed forms (AC #3).
- The existing list, count and suggestion tests run unchanged (AC #4).
- Docs: `docs/patterns/tenancy.md` names the rule under Row-level security. In `docs/modules/cellar/persistence.md` and `application.md`, `page`, `count`, `suggest`, `findAll`, `filters` and every `ImportRepository` method take the account, in both the diagrams and the text. `use-cases/list-wines.md`, `suggest.md`, `get-import.md` and `delete-finished-imports.md` follow.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- In `suggest`, every field filters on `cellar.wine.account_id`. For grapes, the join to `cellar.wine` also filters `cellar.wine_grape.account_id`.
- The tests call the repository through two `@Transactional` helpers in `WineBuilder`, `pageAndCount` and `suggest`. Each opens a transaction in one account (`@InAccount`) and asks for another, so the query's own filter is what gets tested, not the policy. Without the filter, all four new tests fail; I checked this by removing it.
- The rule, `StructuralRules.repositoryMethodsWithoutAnAccount`, checks every interface named `*Repository` in a module's `internal.core.application.port`, except in `account` and `identity`. A parameter carries the account when its type resolves (through Konsist's source declaration) to `com.lumeserve.api.shared.AccountId`, or to a class with a property of that type. Konsist's `properties()` includes constructor `val`s.
- Konsist reads only files inside the project and outside `build/`, so the rule's fixtures are checked-in sources under `src/test/resources/architecture/repository-account/`. They aren't compiled, and `RepositoryAccountRuleTest` scans them as a directory.
- Six use-case diagrams still showed `lock(wine)`, though the built `lock` takes the account, as `change-wine.md` and `remove-wine.md` already showed. They now read `lock(account, wine)`.
- Review: one round. I agreed with all four findings and fixed them. (1) The rule doesn't check constructor parameters separately, since `properties()` covers them. (2) The new tests are named as rules. (3) `suggest`'s per-field `Source` class went in favour of one filter. (4) The edited doc lines are rewrapped.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/88
<!-- SECTION:FINAL_SUMMARY:END -->
