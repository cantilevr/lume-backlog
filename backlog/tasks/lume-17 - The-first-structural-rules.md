---
id: LUME-17
title: The first structural rules
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T15:04:19Z'
labels: []
milestone: m-0
dependencies:
  - LUME-16
type: chore
project: lume-api
ordinal: 17000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

The other structural rules arrive with what they check: Module entries with LUME-44, the committed spec with LUME-19, @InAccount and LockSpace with LUME-27, use cases' permission with LUME-25, MetricTagGuard with LUME-30.

Built from: lume-api docs/conventions.md "The structural rules"; patterns/modules.md; patterns/time.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Konsist and Spring Modulith's verification fail `./gradlew check` on: a module reached other than through its Api or events; a cycle between modules; one module using another's jOOQ classes; the domain importing application or adapter code, or the core importing Spring web or jOOQ
- [x] #2 They also fail it on: an id or single value that isn't a value class; field injection; `Instant.now()` instead of the injected Clock; an id whose toString doesn't print its kind and UUID
- [x] #3 A Clock bean is injected everywhere time is read
- [x] #4 They also fail it on a mutable collection type in a signature
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [ ] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-17, `docs/conventions.md` (The structural rules, Code style), `docs/patterns/modules.md`, `docs/patterns/time.md`, `docs/patterns/logging.md` (Ids), `docs/modules/shared/values.md` and `docs/modules/platform/jobs/jobs.md` (the clock):

- **Dependencies, test only:** Konsist 0.18.1 and Spring Modulith's test starter, from its 2.2.0 BOM. The main code needs nothing from Modulith yet.
- **The clock:** `platform.jobs.ClockConfig` makes the one real `Clock`, `Clock.systemUTC()`, as a bean. `ClockConfigTest` checks that the context injects it.
- **Spring Modulith:** `ModulesTest` runs `ApplicationModules.of(Application::class.java).verify()` on the real code. It also runs over compiled fixtures in the test sources, under `fixture.modulith.*`, outside `com.lumeserve.api` so the app never scans them:
  - `reach`: one module reaches into another's `internal`. This must fail.
  - `cycle`: two modules depend on each other. This must fail.
  - `clean`: one module uses another's `Api` only. This must pass.
- **Konsist:** each rule in `StructuralRules` is a function from a `KoScope` to its violations. `StructuralRulesTest` runs each one over the production scope, where it must find nothing.

  A module is the package segment after `com.lumeserve.api`. The rules:
  - **jOOQ:** no file outside module X imports from `com.lumeserve.api.X.internal.adapter.persistence.jooq`.
  - **The domain:** files in `..internal.core.domain..` import nothing from `..internal.core.application..` or `..internal.adapter..`.
  - **The core:** files in `..internal.core..` import nothing from `org.springframework.web..`, `org.springframework.http..` or `org.jooq..`.
  - **Value classes:** a class named `*Id` is a `value class`. So is a class with exactly one constructor property, in `shared` or a module's `internal/core/domain/`. Enums, annotations, abstract or sealed classes, classes with a superclass, and classes whose one property is a `var` aren't checked: none of them can be a value class.
  - **Field injection:** no property is annotated `@Autowired` or `@Inject`.
  - **The system clock:** no call to a `java.time` type's `now()` with no arguments, `System.currentTimeMillis()`, `Clock.system*()` or `Date()`. The exception is `platform.jobs.ClockConfig`. `now(clock)` and `System.nanoTime()` are fine.
  - **Ids' `toString()`:** every `*Id` class overrides `toString()` to print `"<kind>:$value"`. The kind is the name without `Id`, in kebab-case.
  - **Read-only collections**, the rule agreed in LUME-16: no non-private function parameter or return type, non-private property, or constructor parameter has a `Mutable*`, `ArrayList`, `HashMap`, `HashSet`, `LinkedHashMap` or `LinkedHashSet` type.
- **Out of scope:** "only adapters import the adapter libraries" comes once those libraries exist.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Choices agreed with the user:**
  - A single value is a class with one constructor property, in `shared` or a module's domain.
  - jOOQ generates each module's classes into `<module>.internal.adapter.persistence.jooq`.
  - Before building, I checked the single-value rule against every class drawn in the domain and shared docs. Every one-property class there is already a value class, so the rule flags nothing it shouldn't. The `var` and superclass exclusions came from that check: they're the shapes Kotlin can't make a value class.
- **How the rules were proven:** while building, each Konsist rule ran over a fixture of deliberately wrong code under `src/test/resources/konsist/`. It had to find exactly the violations listed there, and nothing the fixture included as allowed, such as `now(clock)`, a module's own jOOQ import, or the excluded single-value shapes. All eight passed. The fixtures and that test were then removed at the user's request, as not worth keeping. They're in this PR's first commit, `3fedb27`.
- **A superclass is spotted by its constructor call.** Konsist's `hasParentClass()` only counts parents it can resolve inside the scope. It missed `NameTaken : Refusal()` and would miss JDK superclasses. In Kotlin, only a superclass is written with `()`, so the rule checks for that instead. The fixture's `NameTaken : Refusal()` showed this.
- **Constructor properties are counted once.** Konsist's `properties()` already includes constructor `val`s, so the collections rule only adds constructor parameters that aren't properties.
- **Modulith and test classes:** `ApplicationModules.of(package)` skips test classes by default. The fixtures are test classes, so `ModulesTest` passes an `ImportOption` that keeps everything. The production check uses the default.
- **Constructor injection in tests:** `src/test/resources/junit-platform.properties` sets `spring.test.constructor.autowire.mode=all`, so a test takes its beans through its constructor, as `ClockConfigTest` does. The alternative was `@Autowired`, which this PR's own rule only allows on constructors.
- **The production scope is really checked:** a planted `Instant.now()` in `src/main` failed "time comes from the injected clock"; I removed it before committing.
- **Not here yet:** conventions.md's "commands, queries, views and events are data classes" has no rule yet. None of those types exist, and LUME-17's description doesn't name the task it arrives with.
- **No CI here yet:** lume-api gets its workflows in LUME-18. `./gradlew check` passes locally: 19 tests (HealthTest 4, ModulesTest 4, StructuralRulesTest 8, ClockConfigTest 1, CheckTest 2).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/2
<!-- SECTION:FINAL_SUMMARY:END -->
