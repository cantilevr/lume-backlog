---
id: LUME-20
title: 'shared: the values and Module'
status: In Review
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T16:42:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-19
type: feature
project: lume-api
ordinal: 20000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/modules/shared/values.md, patterns/modules.md, modules/platform/web/openapi.md; vision doc-2
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `Module` lists the base modules and every product in Product lines (doc-2), each marked product or not
- [ ] #2 `shared`'s values appear in the spec with their rules and codes as openapi.md's table says, and a test checks each value type's codes match the domain's
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-20, `docs/modules/shared/values.md`, `docs/patterns/modules.md`, `docs/modules/platform/web/openapi.md` and doc-2, Product lines.

Agreed with the user before starting:

- `Refusal`, its six kinds, `ErrorCode`, `FieldError` and `SharedErrors` move from `platform.error` to `shared`'s root package. A value type can then refuse while `shared` still depends on nothing, and every module's domain can throw them without reaching into `platform`'s internals. `platform.error` keeps `ProblemHandler` and `Problems`.
- An email over 254 characters is `email.too_long`, and a missing language is `language.required`, both by openapi.md's rule. invite-owner.md and change-my-language.md change to match.
- Ids are UUIDv7s from FasterXML's `java-uuid-generator`, fed the injected `Clock`: `AccountId.new(clock)`.

**In `shared`**, package `com.lumeserve.api.shared`:

- **`Module`:** the base modules (`account`, `identity`, `notification`) and every product in doc-2, each with its `key` and `isProduct`.
- **`AccountId` and `PersonId`:** value classes over a UUID. `new(clock)` makes a UUIDv7, and `toString()` prints `account:<uuid>` and `person:<uuid>`.
- **`Email`:** `Email.of(raw)` trims and lowercases. It refuses blank with `email.required`, over 254 characters with `email.too_long`, and a failed light format check with `email.invalid`. `toString()` prints `Email(***)`.
- **`Language`:** `PT` and `EN`, with keys `pt` and `en`. `Language.of(raw)` refuses null or blank with `language.required` and anything else with `language.invalid`.
- **`ValueSchema`:** a value type's rules as plain data: a name, plus any of `minLength`, `maxLength`, `format`, `pattern` and `values`. Each value type's companion holds one, and its `of` checks those same rules, so each rule is written once.
- **Codes:** each value type refuses with `const val` codes in `SharedErrors`, `email.required` and the rest, so `@Refuses` can name them.

**In `platform`:**

- **The spec:** a springdoc customiser writes each `ValueSchema` bean into the spec as a component schema named after it: `email` and `language` here. Modules add theirs as beans. springdoc stops removing schemas nothing refers to yet, so they show before any endpoint uses them.
- **JSON:** `Module` and `Language` are written and read as their keys, configured in `JsonConfig`, so `shared` stays free of Jackson.

**Tests:**

- Each value type's refusal codes match the names openapi.md's table derives from its schema.
- `Email.of` normalises and masks.
- An id's timestamp and version come from the injected clock.
- `openapi.json` is regenerated.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Choices agreed with the user:**
  - The refusal types and `SharedErrors` are in `shared`.
  - The codes are `email.too_long` and `language.required`.
  - Ids are UUIDv7s from JUG behind `new(clock)`. The user asked whether writing our own generator was genuinely better than a dedicated library; it wasn't, since "shared depends on nothing" is about modules, not libraries.
- **`SharedErrors` moved with the refusals.** `Invalid` uses `request.invalid`, so leaving `SharedErrors` in `platform` would have made `shared` depend on `platform`. Its list of the machinery's codes, which every operation's error enum gets, is renamed `SharedErrors.machinery`, because `SharedErrors` now holds the value codes too.
- **UUIDv7 through JUG:**
  - `Generators.timeBasedEpochRandomGenerator(SecureRandom, UUIDClock)`, with a `UUIDClock` that reads the injected `Clock`.
  - Random bits fill the rest of each id, so ids made in the same millisecond differ. A test makes 1000 with a fixed clock.
  - LUME-17's clock rule needs no exemption.
- **The value types throw their constants,** and `ValueCodesTest` derives each code from the schema by openapi.md's table: `<name>.required`, `.too_long` and `.invalid`. A mismatch fails the test: with `EMAIL_TOO_LONG` changed to `email.too_big`, the email case failed.
- **`Email.of`'s format check** is `local@domain.tld`, with no spaces and one `@`. It refuses once, through `refusalOf`, within detekt's `ThrowsCount`.
- **Schemas in the spec:** each `ValueSchema` is a bean, and the `writeValueSchemas` customiser writes them. springdoc's `remove-broken-reference-definitions` is off, so `email` and `language` are in `openapi.json` before any endpoint uses them. `Problem` and `FieldError` now show there too.
- **`Module` and `Language` in JSON** are their keys, through serialisers in `platform`'s `JsonConfig`, so `shared` doesn't import Jackson. An unknown key fails as a mismatched value, which is a 400 `request.malformed` on that field. I checked writing, reading and an unknown key with a throwaway test, then deleted it, in line with LUME-19's choice not to keep JSON tests.
- **Not here:** the structural test that every module has an entry in `Module` comes with LUME-44, as LUME-17 recorded.
<!-- SECTION:NOTES:END -->
