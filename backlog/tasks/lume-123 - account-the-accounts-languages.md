---
id: LUME-123
title: 'account: the account''s languages'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:04Z'
updated_date: '2026-12-09T11:58:00Z'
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

Built from account `domain.md`, `persistence.md`, `application.md` (`AccountSummary.languages`) and `use-cases/get-account.md`. The column, `Account.languages`, and the field on `AccountSummary` and `AccountResponse`. No endpoint changes them yet (Languages).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every account, those opened before included, has `["pt"]`.
- [ ] #2 `GET /accounts/{accountId}` answers `languages`.
- [ ] #3 The database refuses an empty list, a language twice, or a language other than pt or en.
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
