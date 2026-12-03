---
id: LUME-86
title: Detekt sees the test base classes as final
status: Done
assignee: []
created_date: '2026-12-02T18:25:20Z'
updated_date: '2026-12-03T13:02:00Z'
labels: []
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
detektTest prints "There were 22 compiler errors found during analysis. This affects accuracy of reporting." All 22 are "this type is final, so it cannot be extended", at the declaration of the lume-api test classes that extend platform's test base classes, UseCaseTest and WebTest (HealthTest, DispatcherTest, EventRetryTest, AdminKeyTest, InviteOwnerWebTest and the rest). detektMain and detektBuildTest are clean.

Those base classes are plain classes that the Kotlin Spring plugin opens at compile time, because they carry @SpringBootTest. Detekt's analysis (detekt 2.0.0-alpha.6, Kotlin Analysis API) doesn't load compiler plugins, so it sees them as final, and its type-based rules may miss findings in those files. The build doesn't fail and the tests run.

Found while building LUME-44; the errors show in CI too. To see them, set detekt { debug = true } in build.gradle.kts and run detektTest; Gradle may need more metaspace (-Dorg.gradle.jvmargs="-Xmx4g -XX:MaxMetaspaceSize=2g").
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `./gradlew detektTest` reports no compiler errors during analysis
- [x] #2 detekt still reports findings in the test classes that extend the test base classes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Declare `UseCaseTest` and `WebTest` `open`, so detekt's analysis, which doesn't load the Spring compiler plugin that opens them at compile time, stops seeing the 22 tests that extend them as extending a final class. Agreed with the user over `abstract`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `abstract` was tried first: it clears the compiler errors, but detekt then fails the build with `AbstractClassCanBeConcreteClass` on both (no abstract members), so it needs a suppression. The user chose `open`.
- The proper fix, detekt loading compiler plugins, isn't in any detekt release yet (detekt/detekt#7531, open; alpha.7 doesn't add it).
- `testing.md`'s diagram had `WebTest` as `<<abstract>>`, which it wasn't; both are `<<open>>` now, with a line saying why.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/32
<!-- SECTION:FINAL_SUMMARY:END -->
