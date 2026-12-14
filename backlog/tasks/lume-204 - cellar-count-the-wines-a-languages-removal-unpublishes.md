---
id: LUME-204
title: 'cellar: count the wines a language''s removal unpublishes'
status: Done
assignee: []
created_date: '2026-12-14T19:54:00Z'
updated_date: '2026-12-14T21:59:00Z'
labels:
  - cellar
milestone: m-2
dependencies:
  - LUME-200
type: feature
project: lume-api
ordinal: 163000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Languages, The count before removing.

New design, signed off with this task:

- `GET /accounts/{accountId}/cellar/named-only-in?language=en`, `CountNamedOnlyIn`, a query use case (`ForAccount`, never claimed), `cellar:wines:list`, held by `OWNER`. Answers `NamedOnlyInResponse`, `{ "total": 3 }`, a `Long`, named and typed as `patterns/paging.md`'s total: how many published wines have their name only in that language, the wines LUME-200 would unpublish if it were removed. Console asks only about a language the account has.
- `language` is bound by a `LanguageEditor`, registered in `WineController`'s `@InitBinder` beside `SuggestionFieldEditor` (cellar `web.md` lines 139-142), whose failure is final: left out, or not `pt` or `en` as written, is refused with 400 `request.malformed`, field `language`: `request.field.malformed`, as `suggest.md` does for `field`. The spec's parameter refers to `language`.
- `WineReader.countNamedOnlyIn(@InAccount account, language) Long`: one read-only transaction, `ListingApi.nameOnlyIn(account, [language])`, then `WineRepository.countPublished(account, ids) Long`. Its own method, not `count(account, WineQuery)`: `WineQuery`'s ids are a cart's, 50 at most, and a removal may name any number of wines.
- New file `use-cases/count-named-only-in.md`, with these diagrams.

```mermaid
classDiagram
  class WineController {
    +GET /accounts/[accountId]/cellar/named-only-in
  }
  class NamedOnlyInResponse {
    +Long total
  }
  class LanguageEditor {
    <<PropertyEditor>>
    +setAsText(text)  request.field.malformed
  }
  class CountNamedOnlyIn {
    <<QueryUseCase>>
    +permission WINES_LIST
    +execute(Query) Long
  }
  class CountNamedOnlyIn_Query {
    <<ForAccount>>
    +AccountId account
    +Language language
  }
  class WineReader {
    <<ReadOnly>>
    +countNamedOnlyIn(@InAccount account, language) Long
  }
  class WineRepository {
    +countPublished(account, ids) Long
  }
  WineController ..> CountNamedOnlyIn_Query
  WineController ..> NamedOnlyInResponse
  WineController ..> LanguageEditor : @InitBinder
  CountNamedOnlyIn ..> CountNamedOnlyIn_Query
  CountNamedOnlyIn --> WineReader
  WineReader ..> ListingApi : nameOnlyIn
  WineReader --> WineRepository
```

```mermaid
sequenceDiagram
  autonumber
  participant C as Console
  participant D as Dispatcher
  participant UC as CountNamedOnlyIn
  participant Rd as WineReader
  participant LA as ListingApi
  participant Repo as WineRepository
  C->>D: GET /accounts/[accountId]/cellar/named-only-in?language=en, through WineController
  D->>D: cellar:wines:list, Cellar on, never claimed
  D->>UC: execute(query)
  UC->>Rd: countNamedOnlyIn(account, en)
  Rd->>LA: nameOnlyIn(account, [en]), in one read-only transaction
  Rd->>Repo: countPublished(account, those ids)
  UC-->>C: 200, total
```

Docs: lume-api cellar `use-cases/count-named-only-in.md` (new), `README.md` (the use case's row; line 62, `nameOnlyIn` also counts), `web.md` (the endpoint, `NamedOnlyInResponse`, `LanguageEditor`), `application.md` (the `WineReader` class and its `ListingApi` line with `nameOnlyIn`), `persistence.md` (`countPublished`); listing `README.md` line 33 (`nameOnlyIn` also counts). lume-console's `pages/languages.md` Calls row is rewritten by C3.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `GET .../cellar/named-only-in?language=en` answers how many published wines are named only in English: not drafts, not wines also named in Portuguese.
- [x] #2 A `language` left out, or other than pt or en, is refused with `request.field.malformed` on `language`; a member without `cellar:wines:list` gets 403; Cellar off gives the product-off refusal.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from the task's design, cellar `web.md`, `application.md`, `persistence.md`, `use-cases/suggest.md` (the editor pattern) and `use-cases/unpublish-unnamed.md` (`nameOnlyIn`).

- **Web.** `GET /accounts/{accountId}/cellar/named-only-in` on `WineController`, `@Sends(CountNamedOnlyIn.Query)`, answering `NamedOnlyInResponse(total: Long)`. `language` is a required `@RequestParam Language`, bound by a new `LanguageEditor` (`shared`'s `Language`, by its `key`, `pt` or `en` as written; any other text is a final failure, so Spring answers `request.malformed` with `request.field.malformed` on `language`). It is registered in the existing `@InitBinder` beside `SuggestionFieldEditor`. The parameter's schema refers to `#/components/schemas/language`.
- **Application.** `query/CountNamedOnlyIn`: `QueryUseCase<Query, Long>`, permission `CellarPermissions.WINES_LIST`; `Query(account, language) : Query<Long>, ForAccount`; it calls `WineReader.countNamedOnlyIn`.
- **Service.** `WineReader.countNamedOnlyIn(@InAccount account, language): Long`, `@Transactional(readOnly = true)`: `listings.nameOnlyIn(account, Languages.of(listOf(language)))`, then `wines.countPublished(account, ids)`.
- **Persistence.** `WineRepository.countPublished(account, ids): Long`; `JooqWineRepository` counts `WINE` rows of the account with status `PUBLISHED` and id in the ids (jOOQ renders an empty id list as a false condition, so none answers 0).
- **Spec.** `openapi.json` regenerated with `-PwriteOpenApi`.
- **Docs.** New `use-cases/count-named-only-in.md` with the task's class and sequence diagrams; cellar `README.md` (the use case's row; `nameOnlyIn` also counts), `web.md` (endpoint, `NamedOnlyInResponse`, `LanguageEditor`), `application.md` (`WineReader`, its `ListingApi` line), `persistence.md` (`countPublished`); listing `README.md` (`nameOnlyIn` also counts).
- **Tests.**
  - `CountNamedOnlyInTest` (use case): it counts the published wines named only in English, leaving out drafts, wines also named in Portuguese, and another account's; it answers 0 when there are none; it refuses someone without `cellar:wines:list` with `access.denied` and an account with Cellar off with `product.off`.
  - `CountNamedOnlyInWebTest`: 200 with `total`; `language` left out, or `EN`, `fr` or empty, is malformed on `language`; a stranger gets 403.
  - `WineRepositoryTest`: `countPublished` counts only the published wines among the ids, of the account.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `LanguageEditor` matches `Language.entries` by `key` itself rather than calling `Language.of`: `of` throws `InvalidValue` (a 422 field code), while the editor must fail as a binding failure for Spring's `request.field.malformed`, as `SuggestionFieldEditor` does.
- `WineController`'s `@InitBinder` method is renamed `bindQueryValues`, since it now binds two types.
- `count-named-only-in.md` notes that the count is read before the removal, so a wine changed between the two is counted as it was then. The flow follows from the design; nothing new is decided.
- `WineBuilder.countPublished(inAccount, given, ids)` was added for the repository test, as `pageAndCount` and `suggest` are, to show the repository filters by the account it's given and not only by the transaction's.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/95
<!-- SECTION:FINAL_SUMMARY:END -->
