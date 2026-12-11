---
id: DRAFT-3
title: 'platform: each module owns its value schemas, shared''s in shared'
status: Draft
assignee: []
created_date: '2026-12-10T23:42:17Z'
labels: []
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/value-schemas

Today `platform` reaches into the modules around its value schemas: `platform/web`'s `ValueCodesTest` imports `account`'s, `identity`'s, `listing`'s and `cellar`'s internals (their domain types, `*ValueSchemas` and errors) to check each module's schemas; `openapi.md`, platform's doc, holds a row for every module's value type, so a module's new rule edits platform's doc; and the schemas of `shared`'s values (`email`, `language`, `languages`, `money`) are declared in `platform/web`'s `ValueSchemas`.

- `ValueSchema` and `ValueRules`, plain Kotlin describing a value's rules, move to `shared`, with `moneyOf`. `shared` declares its own values' schemas beside their types, with no Spring (it still depends on nothing); `platform/web`'s writer writes them into the spec with the modules' `*ValueSchemas` beans, and keeps only that machinery.
- Each module tests its own value schemas against its own domain (`AccountValueSchemasTest`, `IdentityValueSchemasTest`, `ListingValueSchemasTest`, `CellarValueSchemasTest`), and `shared` its own; `platform/web` tests the writer (`x-codes`, a `Fields` schema's fields by `$ref`) on schemas made in the test. `ValueCodesTest` goes.
- `openapi.md` keeps the mechanism; each value type's row moves to its owner's docs: `shared`'s to `patterns/modules.md` (or the doc on `shared`), each module's to its `application.md`, as `listing`'s already lists its own.

Docs to update: none (lume-api's own docs change in its pull request).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No code in `platform`, main or test, imports a module's code: only `platform` and `shared`.
- [ ] #2 Each module's value schemas, and `shared`'s, are tested in their owner, against their owner's rules.
- [ ] #3 `openapi.json` and `openapi-admin.json` are the same as before.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
