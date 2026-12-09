---
id: LUME-123
title: 'account: the account''s languages'
status: Done
assignee: []
created_date: '2026-12-08T15:25:04Z'
updated_date: '2026-12-09T13:31:00Z'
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
- [x] #1 Every account, those opened before included, has `["pt"]`.
- [x] #2 `GET /accounts/{accountId}` answers `languages`.
- [x] #3 The database refuses a language twice, a language other than pt or en, or a third language.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From account `domain.md`, `persistence.md`, `application.md` and `use-cases/get-account.md`; changed mid-review from a `text[]` column to a table, at the user's request (LUME-123 updated in lume-backlog `ba132a4`):

- Migration `V3__create_account_language.sql`: `account.account_language` (`account_id`, `id`, `language`, `position`), one row per language, position 1 the main one. Checks on `language` (`pt`, `en`) and `position` (1, 2); `(account_id, language)` and `(account_id, position)` unique. Every account that exists gets `('pt', 1)`. Its policies are `account_product`'s (read across every account for `app.admin`, since the admin's page reads each account's languages); the history trigger is the standard one. jOOQ classes regenerated.
- `Account.languages` (`shared`'s `Languages`), `Languages.DEFAULT` when an account opens. `JooqAccountRepository` reads the languages in position order (`find`, `lock`, and `page` through a sub-select) and writes them on insert; `update()` is left alone until `changeLanguages` exists (agreed).
- `AccountSummary.languages` and `AccountView.languages`; `AccountResponse.languages`, the keys in the account's order, referring to `languages` in the spec. `AdminAccountResponse` unchanged.
- Fixture `anAccount(..., languages)`, as `testing.md` lists.
- Docs: account `persistence.md`, `application.md`, `use-cases/list-accounts.md`, `use-cases/get-account.md`, `patterns/tenancy.md`, `platform/command/command-log.md` for the new table; `openapi.md`'s note on the rule table's list rows (agreed after LUME-122's review).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- An account always having a language is `Languages`' rule, not the database's: a child table can't require rows of its own (agreed; LUME-123's criterion #3 reworded).
- `update()` doesn't write languages yet (agreed). `persistence.md` describes it for `changeLanguages`: rows replaced when the languages changed, under the account's version, raising it, as the column would have.
- The migration's backfill runs as the migration's owner, so the history trigger, which records only `lume_app`'s writes, skips it, and `afterMigrate.sql` attaches the trigger after.
- The admin's page reads languages as an array sub-select ordered by `position`, as it reads products.
- `anAccount` takes a sixth argument, over detekt's function limit of 5: `@Suppress("LongParameterList")` on it, as `InviteOwnerTest` and `TurnProductOffTest` already do in the test sources.
- Inviting an owner now records `account.account_language` in the command's history too (`InviteOwnerTest`, `AccountTablesTest.History`).
- Fresh review of the table: `AccountRepositoryTest.Languages` writes the rows out of position order and reads them back through `find` and the admin's `page`; `list-accounts.md`'s note on the page's query names the languages.
- Deploying: during the rolling update the old pod can still open an account, with no language row, which every read of it would then refuse. Invites are admin-only, so don't invite an owner while it rolls out, and run the check under #1 once the old pod is gone, on staging and on production.
- The client fix for the rule table's list rows goes with `PUT /accounts/{id}/languages`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/61
<!-- SECTION:FINAL_SUMMARY:END -->
