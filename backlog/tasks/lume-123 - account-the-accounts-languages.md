---
id: LUME-123
title: 'account: the account''s languages'
status: In Review
assignee: []
created_date: '2026-12-08T15:25:04Z'
updated_date: '2026-12-09T13:08:08Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-122
type: feature
project: lume-api
ordinal: 98000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from account `domain.md`, `persistence.md`, `application.md` (`AccountSummary.languages`) and `use-cases/get-account.md`. The table `account.account_language` (one row per language, its position 1 the main one), `Account.languages`, and the field on `AccountSummary` and `AccountResponse`. No endpoint changes them yet (Languages). An account always having a language is held by `Languages`, not by the database.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every account, those opened before included, has `["pt"]`.
- [ ] #2 `GET /accounts/{accountId}` answers `languages`.
- [ ] #3 The database refuses a language twice, a language other than pt or en, or a third language.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From account `domain.md`, `persistence.md`, `application.md` and `use-cases/get-account.md`:

- Migration `V3__add_account_languages.sql`: `account.account.languages text[] not null default '{pt}'`, so every account opened before has Portuguese alone; a check constraint holds it to a one-dimensional list of one or two of `pt` and `en`, none twice. jOOQ classes regenerated.
- `Account.languages` (`shared`'s `Languages`), `Languages.DEFAULT` when an account opens. `JooqAccountRepository` reads it and writes it on insert; `update()` is left alone until `changeLanguages` exists (agreed).
- `AccountSummary.languages` and `AccountView.languages`; `AccountResponse.languages`, the keys in the account's order, referring to `languages` in the spec. `AdminAccountResponse` unchanged.
- Fixture `anAccount(..., languages)`, as `testing.md` lists.
- lume-api's `openapi.md`: a line saying the list rows of the rule→code table are the API's only until the clients handle them (agreed, from LUME-122's review).
- Tests: `AccountTablesTest` (default for a row inserted without it; refusals of `{}`, `{pt,pt}`, `{fr}`), `AccountWebTest` (`GET /accounts/{accountId}` answers `languages`), `AccountApiTest` (the summary), `AccountRepositoryTest` (round trip).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `update()` doesn't write `languages` yet (agreed): `persistence.md` already describes it, and it arrives with `changeLanguages`, where a test can reach it. The account docs otherwise already matched this task.
- The check constraint is `account_languages_check`: one dimension, one or two entries, each `pt` or `en`, and the second unlike the first. With at most two, that's "each once" without a subquery, which a check can't hold.
- The jOOQ column is `Array<String?>?` though the column is `not null`; the repository reads it through `Languages.of`, so a damaged row fails loudly rather than being patched.
- `anAccount` takes a sixth argument, over detekt's function limit of 5: `@Suppress("LongParameterList")` on it, as `InviteOwnerTest` and `TurnProductOffTest` already do in the test sources.
- `openapi.md` now says the rule table's list rows are the API's alone until the clients read them (agreed after LUME-122's review). The client fix goes with `PUT /accounts/{id}/languages`.
<!-- SECTION:NOTES:END -->
