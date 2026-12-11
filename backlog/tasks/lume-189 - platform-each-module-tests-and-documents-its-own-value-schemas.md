---
id: LUME-189
title: 'platform: each module tests and documents its own value schemas'
status: To Do
assignee: []
created_date: '2026-12-10T23:42:17Z'
updated_date: '2026-12-11T12:30:19Z'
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
