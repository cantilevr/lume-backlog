---
id: LUME-16
title: The Gradle project
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T14:32:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-4
type: chore
project: lume-api
ordinal: 16000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/conventions.md, patterns/metrics.md Addresses
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A Spring Boot 4 app on JDK 25 and Kotlin 2.x starts and answers 200 at /health
- [x] #2 The management port, 8081, answers /actuator/health/liveness and /actuator/health/readiness
- [x] #3 Spotless with ktlint (official style, 100 columns) and detekt with the rules in docs/conventions.md "Code style" run in `./gradlew check`, and a violation of each fails it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [ ] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-16, `docs/conventions.md` (the stack, Code style, CI) and `docs/patterns/metrics.md` (Addresses):

- One Gradle 9.9 project, Kotlin DSL, with the wrapper committed and its checksum pinned. Every version lives in `gradle/libs.versions.toml`: Spring Boot 4.2.0, Kotlin 2.4.21, JDK 25 through a toolchain (foojay resolves it). Maven Central is the only repository, set in `settings.gradle.kts`.
- The root package is `com.lumeserve.api`, with one `Application.kt`. The modules come in later tasks.
- Spring Boot Actuator:
  - The API listens on 8080 and the management server on 8081, which exposes `health` only for now. `prometheus` joins in LUME-30.
  - The liveness and readiness probes are on 8081.
  - `/health` on 8080 is a health group, `public`, served through `additional-path: server:/health`. It shows only the status. The database check joins it in LUME-24.
- Spotless runs ktlint 1.8 on `*.kt` and `*.kts`, with the official style and a 100-column limit, set in `.editorconfig`.
- detekt runs with its defaults and the Code style rules turned on, in `config/detekt/detekt.yml`. `check` depends on the type-resolution tasks (`detektMain`, `detektTest`, `detektBuildTest`), because several of the rules need type resolution.
- Tests:
  - `test`: `HealthTest` boots the app on random ports.
  - `buildTest`: a separate JVM test suite, so Gradle TestKit stays off Spring's classpath. `CheckTest` copies the real build files into a temp dir, adds one violating file, and runs `check`. `check` runs this suite too.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **detekt 2.0.0-alpha.6, not 1.23.8.** 1.23.8 can't run on JDK 25: its Kotlin 2.0.21 compiler refuses `--jvm-target 25`, and with the target lowered to 22 it still crashes parsing the JDK's version string (`25.0.5.1`). 2.0.0-alpha.6 is built on Kotlin 2.4.10 and works with type resolution. Agreed with the user; `conventions.md` now says so.
- **detekt's Kotlin pin.** Spring's dependency-management plugin forces every `org.jetbrains.kotlin` dependency to the project's Kotlin, including detekt's own classpath, and detekt refuses to run with a Kotlin it wasn't built with. `build.gradle.kts` pins the `detekt*` configurations back to `detekt-kotlin` from the catalog (2.4.10). Bump it with detekt.
- **The detekt rules:**
  - `UnsafeCallOnNullableType`, `VarCouldBeVal`, `TooGenericExceptionCaught` and `SwallowedException` are on by default, and are set explicitly anyway.
  - `ElseCaseInsteadOfExhaustiveWhen` and `LateinitUsage` are turned on. `LateinitUsage` excludes `test/` and `buildTest/`.
  - `ForbiddenMethodCall` lists `print` and `println`.
  - `FunctionNaming` also excludes `buildTest/`, so backticked test names pass there as they do in `test/`.
  - "Read-only collection types in every signature" had no detekt rule. Agreed with the user: Konsist enforces it (LUME-17).
- **`SpreadOperator`**, a detekt default, flags `runApplication<Application>(*args)`. It's suppressed on `main` alone.
- **JUnit 6.** Spring Boot 4.2 manages JUnit Jupiter 6.1.3. Agreed with the user; `conventions.md` now says JUnit 6.
- **The 8080 port.** Agreed with the user; `metrics.md` now names it.
- **`/health`'s body** is exactly `{"status":"UP"}`: the group hides components and details.
- **The nested build** in `CheckTest` uses the running Gradle installation and the real Gradle user home, so it reuses the dependency cache. The whole suite takes about 6s.
- **Warnings:** detekt 2.0.0-alpha.6's plugin uses two APIs Gradle 9.9 deprecates for Gradle 10 and 11 (`ReportingExtension.file`, `Configuration.setVisible`). They're warnings only, and come from the plugin.
- **No CI here yet.** lume-api has no workflows until LUME-18, so this pull request moves the task by hand (doc-6 Task status). `./gradlew check` passes locally on Temurin 25.0.5.1.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/1
<!-- SECTION:FINAL_SUMMARY:END -->
