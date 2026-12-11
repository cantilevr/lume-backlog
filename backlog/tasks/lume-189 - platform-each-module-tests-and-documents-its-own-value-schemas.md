---
id: LUME-189
title: 'platform: each module tests and documents its own value schemas'
status: In Progress
assignee: []
created_date: '2026-12-10T23:42:17Z'
updated_date: '2026-12-11T15:13:00Z'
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
- [ ] #1 No code in `platform`, main or test, imports a module's code: only `platform` and `shared`.
- [ ] #2 Each module's value schemas are tested in that module, against its own rules; `shared`'s in `platform`.
- [ ] #3 `openapi.json` and `openapi-admin.json` are the same as before.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **Value schema tests move to their modules.** `ValueCodesTest`'s checks of `account`, `identity`, `listing` and `cellar` move to `AccountValueSchemasTest`, `IdentityValueSchemasTest`, `ListingValueSchemasTest` and `CellarValueSchemasTest`, each in its module's `internal/adapter/web` test package, beside its `*ValueSchemas`. They test against the module's own domain. The helpers they share (`refusalOf`, and the value-type check that a text's `required`, `too_long` and `invalid` codes follow its schema) go in `platform.testing`. `ValueCodesTest` keeps only `shared`'s values: `email`, `language`, `languages` and `money`.
- **`FakeEmailSender` leaves `TestDatabase`.** It becomes a `@Component` with `@ConditionalOnProperty(lume.email.sender = fake)`, the same way `SmtpConfig` and `ResendConfig` choose their sender. The test configuration already sets `sender: fake`, so every Spring test's scan finds it, and `TestDatabase` stops importing it. Tests that `@Import` it themselves drop that import.
- **A Konsist rule for criterion #1.** `StructuralRules` gets a rule that `platform`'s files import nothing from `com.lumeserve.api` except `platform` and `shared`. `StructuralRulesTest` runs it over both main and test code. It gets a row in `conventions.md`.
- **Docs.** `openapi.md` keeps the mechanism and `shared`'s rows. Each module's rows move to its `web.md`. `listing` gets a new `web.md` (added to its README), holding its schemas, which move there from `application.md`. `identity`'s description moves from `application.md` to its `web.md`. `platform/testing/testing.md`, `notification/testing.md` and `patterns/testing.md` follow the `FakeEmailSender` change.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed 2026-12-11: `TestDatabase`'s import of `notification`'s `FakeEmailSender` also breaks criterion #1, so it moves in this task. Criterion #1 is tested with Konsist, which reads test sources too; Modulith's `verify()` reads only main code.
<!-- SECTION:NOTES:END -->
