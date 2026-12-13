---
id: LUME-196
title: No fully qualified names in lume-api's code
status: Done
assignee: []
created_date: '2026-12-12T13:41:00Z'
updated_date: '2026-12-13T18:17:00Z'
labels: []
dependencies:
  - LUME-194
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Kotlin code in lume-api names some types by their fully qualified name instead of importing them: 38 files outside the generated jOOQ code. Most (32) are a use case's nested `Command` or `Query` implementing the platform's type of the same name, which an import would clash with:

```kotlin
data object Command : com.lumeserve.api.platform.command.Command<Int>
) : com.lumeserve.api.platform.command.Query<WineView>,
```

A few are in tests: `shouldThrow<com.lumeserve.api.platform.error.Refused>` in `PublishWineTest` and `ChangeWineTest`, and `java.lang.reflect.Modifier` in `ListingRulesTest`. Nothing stops new ones: detekt's `UnnecessaryFullyQualifiedName` flags only names that could be imported without a clash, so it would pass the nested `Command`s.

Decided with the user (2026-12-13):
- A clashing name is imported under one alias everywhere: `import com.lumeserve.api.platform.command.Command as PlatformCommand`, and `PlatformQuery` likewise. The nested types keep their names, so the docs' `UseCase.Command` stays.
- A Konsist rule with the other architecture rules (`architecture/StructuralRules.kt`) enforces it, alone: no qualified type name outside `package` and `import` lines, string literals and comments. String literals stay allowed for the AspectJ pointcuts in `InAccountAspect` and `CommandWrites`, which name the annotation in full; the generated jOOQ code is outside `src`.

Lands after `bug/api-fixes`, which adds its own rule to `StructuralRules.kt`.

Type: chore, no change in behaviour.

Docs to update in lume-api: `docs/conventions.md`, or wherever the Kotlin style rules live: the rule and the `PlatformCommand` and `PlatformQuery` aliases.

Built from: lume-api `src/main/kotlin` and `src/test/kotlin` (the 38 files), `architecture/StructuralRules.kt`, `config/detekt/detekt.yml`

Integration branch: chore/no-qualified-names
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 No Kotlin file under src names a type by its qualified name outside its package and import lines, string literals and comments
- [x] #2 A file with such a name fails the architecture tests
- [x] #3 Every existing test passes unchanged
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Replace every qualified type name outside generated code with an import:
  - In the 32 use cases whose nested `Command` or `Query` implements the platform type of the same name, import `com.lumeserve.api.platform.command.Command as PlatformCommand` (and `Query as PlatformQuery`). The nested types keep their names.
  - In `JsonConfig`, alias Jackson's class as `tools.jackson.databind.KeyDeserializer as JacksonKeyDeserializer`, because the file's own private `KeyDeserializer` uses that name.
  - In `ListingRulesTest`, import `java.lang.reflect.Modifier`. In `PublishWineTest` and `ChangeWineTest`, import `Refused as PlatformRefused`: each has a `@Nested inner class Refused` that clashes with it.
- Add `StructuralRules.qualifiedNames`. For each file, it blanks out string literals (including raw and char literals) and comments, keeping line numbers. It then skips the `package` and `import` lines and reports every `a.b.Type` with its file and line. Files under `**/jooq/**` are skipped, as Spotless and detekt skip them. The rule runs on both the production scope and the test scope.
- Add `QualifiedNameRuleTest`, which runs the rule on fixture files under `src/test/resources/architecture/qualified-names`. The fixtures have qualified names in code, including `kotlin.Result` and a test name with an apostrophe before a char literal. They also have qualified names in each allowed place: a string, a raw string, a line comment, KDoc, an import, and a `jooq/` folder. The test expects only the names in code. This covers AC #2.
- In `docs/conventions.md`, under "Code style", add two rows: no qualified names (Konsist), and the same alias wherever a name clashes, `PlatformCommand` / `PlatformQuery` / `PlatformRefused` (Review). In `docs/patterns/testing.md`, describe the rule tests' fixture files.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user (2026-12-13): the generated jOOQ code is under `src`, in every `**/jooq/**` folder, not outside it as the task says. The rule skips those folders, as Spotless and detekt do.
- Agreed with the user (2026-12-13): `JsonConfig` aliases Jackson's `KeyDeserializer` as `JacksonKeyDeserializer`, in the same way as `PlatformCommand`.
- `PublishWineTest` and `ChangeWineTest` alias `Refused` as `PlatformRefused`, because their `@Nested inner class Refused` takes the plain name. This follows the agreed rule (one alias everywhere for a clashing name), but the user did not pick the alias name.
- `Konsist.scopeFromTest()` also reads `.kt` files under `src/test/resources`, so the test-scope run of the rule leaves out `src/test/resources/`, where the rule's fixture deliberately contains a qualified name.
- The rule also catches `kotlin.X`, a qualifier with a single segment, which is the one most likely to shadow a local type. It doesn't handle nested block comments, backticked package segments, or a jOOQ path property read as `alias.path.COLUMN`, which it would report wrongly. None of these occurs today, and handling them would need a real lexer (agreed in review).
- The integration branch `chore/no-qualified-names` was cut from `main`, as the task skill says. `bug/api-fixes` adds no qualified names. When this branch lands after it, the only conflict is in `StructuralRules.kt` and `StructuralRulesTest.kt`, where both add a rule.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/90
<!-- SECTION:FINAL_SUMMARY:END -->
