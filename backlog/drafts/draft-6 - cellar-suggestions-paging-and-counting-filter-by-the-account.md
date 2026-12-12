---
id: DRAFT-6
title: 'cellar: suggestions, paging and counting filter by the account'
status: Draft
assignee: []
created_date: '2026-12-12T17:27:20Z'
updated_date: '2026-12-12T17:27:27Z'
labels:
  - cellar
dependencies: []
type: bug
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-api's tenancy pattern (`docs/patterns/tenancy.md`, Row-level security) holds every query to one account "by a policy on its table, as well as by its own filter". Three of `WineRepository`'s reads have only the policy, so they rely on row-level security alone:

| Method | Where | Filters on |
|---|---|---|
| `page(request, query)` | `main` | the status only |
| `count(query)` | `main` | the status only |
| `suggest(field, prefix)` | `cellar/catalogue` (LUME-158) | the prefix only |

`WineReader.suggest` takes the account only for `@InAccount`'s aspect, and suppresses detekt's `UnusedParameter` to do so. `docs/modules/cellar/persistence.md` draws the methods still to be built the same way: `WineRepository`'s `findAll(ids)`, `filters()` and `sheetKeys()`, and `ImportRepository`'s `find(id)`, `lock(id)`, `runningFileKeys()`, `deleteFinishedBefore(cutoff)` and `runningSince(cutoff)`.

The fix:
- `page`, `count` and `suggest` take the account and filter `cellar.wine` by `account_id`, `suggest` filtering `cellar.wine_grape` too for grapes. `WineReader` passes the account it already has, so the `@Suppress("UnusedParameter")` and its comment go.
- `persistence.md`'s planned methods take the account in its class diagram and text, so each is built with it. Jobs go account by account (tenancy.md), so the job's ones take it too.
- A Konsist rule, so it can't come back: every method of a repository port in a module whose tables all carry `account_id` (`cellar`, `listing`, and each product module to come) takes an `AccountId`, or a domain object that carries one (`insert(wine)`, `update(wine)`). It sits with the other architecture rules (`architecture/StructuralRules.kt`), and `docs/patterns/tenancy.md` names it.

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

What to decide:
- the modules the rule covers: `account` and `identity` hold tables without `account_id` (`account.account`, `identity.person`, `identity.session`, `identity.magic_link`) and reads across accounts (`AccountRepository.page()` and `count()` under `@EveryAccount`, `MembershipRepository.accountsOf(person)`), so they stay out, or the rule names its exceptions;
- how the rule tells an argument that carries the account: a parameter of type `AccountId`, or of a type with an `account: AccountId` property.

Type: bug, against tenancy.md. Lands in Cellar: Catalogue, since suggestions exist only on `cellar/catalogue`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 In a transaction set to one account, page and count given another account find none of the first account's wines, and the totals agree
- [ ] #2 In a transaction set to one account, suggest given another account offers none of the first account's producers, regions or grapes
- [ ] #3 The architecture tests fail on a repository port method in cellar or listing that takes no account
- [ ] #4 Every existing list, count and suggestion test passes unchanged
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
