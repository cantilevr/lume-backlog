---
id: LUME-189
title: 'platform: each module tests and documents its own value schemas'
status: Done
assignee: []
created_date: '2026-12-10T23:42:17Z'
updated_date: '2026-12-11T15:56:00Z'
labels: []
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/value-schemas

`platform` reaches into the modules around their value schemas. `platform/web`'s `ValueCodesTest` imports the internals of `account`, `identity`, `listing` and `cellar` (their domain types, `*ValueSchemas` and errors) to check each module's schemas against its rules; and `openapi.md`, platform's doc, holds a row for every module's value type, so a module's new rule edits platform's doc. The schemas themselves already live in each module's `adapter/web`.

- Each module tests its own value schemas against its own domain: `AccountValueSchemasTest`, `IdentityValueSchemasTest`, `ListingValueSchemasTest`, `CellarValueSchemasTest`. What they share to do so goes in `platform.testing`. `ValueCodesTest` keeps only `shared`'s values (`email`, `languages`, `money`), which `platform` may import.
- `openapi.md` keeps the mechanism and `shared`'s rows. Each module's rows move to its `web.md`, where `account` and `cellar` already describe their `*ValueSchemas`; `listing`'s and `identity`'s descriptions move there from `application.md`.

Agreed 2026-12-11: `platform` and `shared` stay separate. `ValueSchema`, `ValueRules`, `moneyOf`, the schemas of `shared`'s values and `request.field.malformed` stay in `platform`, which may depend on `shared`; moving them to `shared` would put the spec's machinery among the business's values. No class moves, so no class diagram.

Docs to update: none (lume-api's own docs change in its pull request).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 No code in `platform`, main or test, imports a module's code: only `platform` and `shared`.
- [x] #2 Each module's value schemas are tested in that module, against its own rules; `shared`'s in `platform`.
- [x] #3 `openapi.json` and `openapi-admin.json` are the same as before.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **Value schema tests move to their modules.** `ValueCodesTest`'s checks of `account`, `identity`, `listing` and `cellar` move to `AccountValueSchemasTest`, `IdentityValueSchemasTest`, `ListingValueSchemasTest` and `CellarValueSchemasTest`, each in its module's `internal/adapter/web` test package, beside its `*ValueSchemas`. They test against the module's own domain. The helpers they share, `refusalOf` and `TextValueType` (whose `refusesWithItsSchemasCodes()` checks a text's `required`, `too_long` and `invalid` codes against its schema), go in `platform.testing`. `ValueCodesTest` keeps only `shared`'s values: `email`, `language`, `languages` and `money`.
- **`FakeEmailSender` leaves `TestDatabase`.** It stays a `@TestComponent` and gains `@ConditionalOnProperty(lume.email.sender = fake)`. `notification.testing`'s `FakeEmailSenderConfiguration`, a test-only auto-configuration listed in `src/test/resources/META-INF/spring/…AutoConfiguration.imports`, imports it into every `@SpringBootTest`.
- **A Konsist rule for criterion #1.** `StructuralRules.platformImportsAModule` checks that `platform`'s files import nothing from `com.lumeserve.api` except `platform` and `shared`. `StructuralRulesTest` runs it over both main and test code. It has a row in `conventions.md` and a line in `patterns/modules.md`.
- **Docs.** `openapi.md` keeps the mechanism and `shared`'s rows. Each module's rows move to its `web.md`. `listing` gets a new `web.md` (added to its README), and its schemas' description moves there from `application.md`. `identity`'s moves from `application.md` to its `web.md`. `platform/testing/testing.md` and `notification/testing.md` follow the `FakeEmailSender` change and describe the new helpers.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed 2026-12-11: `TestDatabase`'s import of `notification`'s `FakeEmailSender` also broke criterion #1, so it moves in this task. It stays a `@TestComponent`, as `platform/testing/testing.md`'s fixture rule says, and a test-only auto-configuration imports it, since a `@TestComponent` is never scanned.
- Agreed 2026-12-11: criterion #1 is tested with Konsist, which reads test sources too. Modulith's `verify()` reads only main code.
- I checked the Konsist rule by temporarily adding a `listing` import to a `platform.testing` file: "the tests follow the rule" failed on it.
- `ValueCodesTest` gets a test of `money` of its own (no minimum; `request.field.malformed` for its fields' `required` and `invalid`). Before, `money` was checked only inside the offer price's test, which now lives in `listing`.
- `TextValueType`'s `invalid` is now optional and checked only where the schema has a `format`, `pattern` or `enum`. Its `longerThan` defaults to `max + 1` letters.
- **Open, for you to settle:** rows for schemas written ahead of the code. `account.address` (`PublicAddress`) is in the docs, but `main` has no `PublicAddress` and no `account.address` schema, in code or in `openapi.json`. `listing.photo.content_type` and `listing.photo.size` are named in the docs but not declared by `ListingValueSchemas`. Both moved as they were, to `account/web.md` and `listing/web.md`.
- Review: one round, with an independent reviewer. It added a test of `account.whatsapp`'s code (b3a8438), so `AccountValueSchemasTest` covers every account schema in the code. A suggestion that the Konsist rule also catch fully qualified references was dropped: criterion #1 is about imports, and a text scan would flag comments.
- `InviteOwnerTest` fails when run on its own (`--tests '*InviteOwnerTest'`), on `main` too: emails not seen, or `CannotCreateTransactionException`. It passes in the full `check`. This was already the case before this change.
- Agreed 2026-12-11: `chore/value-schemas` was cut from `main`, but the latest release, v4.0.0, came from `cellar/catalogue`, which is ahead of `main`. So `version` compared this branch with that release and read `cellar/catalogue`'s additions as 5 breaking changes. `chore/value-schemas` now starts from `cellar/catalogue`, and this branch is rebased onto it. That brought in LUME-187's grapes and offers checks: the grapes' test and the `cellar.grapes` row moved to `CellarValueSchemasTest` and `cellar/web.md`, and the offers' value type test to `ListingValueSchemasTest` and `listing/web.md`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/78
<!-- SECTION:FINAL_SUMMARY:END -->
