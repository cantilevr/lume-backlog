---
id: DRAFT-3
title: Detekt sees the test base classes as final
status: Draft
assignee: []
created_date: '2026-12-02T18:25:20Z'
labels: []
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
detektTest reports 19 "this type is final, so it cannot be extended" compiler errors, and warns that they affect the accuracy of its report ("There were 19 compiler errors found during analysis"). They are in the 19 lume-api test classes that extend platform's test base classes, UseCaseTest and WebTest (HealthTest, DispatcherTest, JobsTest, CurrentCallTest and the rest).

Those base classes are plain classes that the Kotlin Spring plugin opens at compile time, because they carry @SpringBootTest. Detekt's type resolution doesn't run compiler plugins, so it sees them as final, and its type-based rules may miss findings in those files. The build doesn't fail and the tests run.

Declaring the base classes abstract (or open) says in the code what the plugin does, and removes the errors. Found while building LUME-44; the errors show in LUME-43's CI too. To see them, run detektTest with detekt { debug = true }; Gradle needs more metaspace for it (-Dorg.gradle.jvmargs="-Xmx4g -XX:MaxMetaspaceSize=2g").
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
