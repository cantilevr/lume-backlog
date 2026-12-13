---
id: LUME-196
title: No fully qualified names in lume-api's code
status: To Do
assignee: []
created_date: '2026-12-12T13:41:00Z'
updated_date: '2026-12-13T17:06:44Z'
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
- [ ] #1 No Kotlin file under src names a type by its qualified name outside its package and import lines, string literals and comments
- [ ] #2 A file with such a name fails the architecture tests
- [ ] #3 Every existing test passes unchanged
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
