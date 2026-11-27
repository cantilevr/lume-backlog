---
id: LUME-17
title: The first structural rules
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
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
- [ ] #1 Konsist and Spring Modulith's verification fail `./gradlew check` on: a module reached other than through its Api or events; a cycle between modules; one module using another's jOOQ classes; the domain importing application or adapter code, or the core importing Spring web or jOOQ
- [ ] #2 They also fail it on: an id or single value that isn't a value class; field injection; `Instant.now()` instead of the injected Clock; an id whose toString doesn't print its kind and UUID
- [ ] #3 A Clock bean is injected everywhere time is read
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
