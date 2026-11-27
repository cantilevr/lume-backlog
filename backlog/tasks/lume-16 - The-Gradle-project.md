---
id: LUME-16
title: The Gradle project
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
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
- [ ] #1 A Spring Boot 4 app on JDK 25 and Kotlin 2.x starts and answers 200 at /health
- [ ] #2 The management port, 8081, answers /actuator/health/liveness and /actuator/health/readiness
- [ ] #3 Spotless with ktlint (official style, 100 columns) and detekt with the rules in docs/conventions.md "Code style" run in `./gradlew check`, and a violation of each fails it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
