---
id: LUME-86
title: Detekt sees the test base classes as final
status: To Do
assignee: []
created_date: '2026-12-02T18:25:20Z'
updated_date: '2026-12-03T12:43:14Z'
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
- [ ] #1 `./gradlew detektTest` reports no compiler errors during analysis
- [ ] #2 detekt still reports findings in the test classes that extend the test base classes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
