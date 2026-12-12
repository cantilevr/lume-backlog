---
id: DRAFT-5
title: 'lume-api: no fully qualified names in code, only imports'
status: Draft
assignee: []
created_date: '2026-12-12T13:41:00Z'
updated_date: '2026-12-12T13:41:00Z'
labels: []
dependencies: []
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Kotlin code in lume-api names some types by their fully qualified name instead of importing them. Outside the generated jOOQ code, 38 files do. Most are a use case's nested `Command` or `Query` that implements the platform's type of the same name, which the import would clash with:

```kotlin
data object Command : com.lumeserve.api.platform.command.Command<Int>
) : com.lumeserve.api.platform.command.Query<WineView>,
```

There are also a few in tests: `shouldThrow<com.lumeserve.api.platform.error.Refused>` in `PublishWineTest` and `ChangeWineTest`, and `java.lang.reflect.Modifier` in `ListingRulesTest`. Nothing stops new ones from appearing: neither ktlint nor detekt (`config/detekt/detekt.yml`) checks for them.

The user wants fully qualified names banned, and the check enforced in CI. What to decide:
- what replaces the clashing name: an import alias (`import com.lumeserve.api.platform.command.Command as PlatformCommand`), or renaming the nested type or the platform's;
- what enforces it: an existing ktlint or detekt rule, if one fits, or a custom detekt rule;
- what stays allowed: the generated jOOQ code, and the AspectJ pointcut strings in `InAccountAspect` and `CommandWrites` (`@annotation(org.springframework.transaction.annotation.Transactional)`), which have to name the annotation in full.

Type: chore, no change in behaviour: the existing tests should pass unchanged.
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
