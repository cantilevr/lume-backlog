---
id: LUME-30
title: 'platform: metrics'
status: In Progress
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T23:16:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-29
type: feature
project: lume-api
ordinal: 30000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/patterns/metrics.md, modules/platform/observability/metrics.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The management port's /actuator/prometheus exposes the request and lume.use_case meters in patterns/metrics.md; readiness is DOWN without the database
- [ ] #2 A metric tag ending in `_id` stops the app at startup (MetricTagGuard)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Agreed with the user before any code.

- **Prometheus:** add `micrometer-registry-prometheus`; expose `health, prometheus` on the management port (8081) only. `/actuator` is already left untimed by `ObservabilityConfig`.
- **Readiness:** the readiness group checks `readinessState, db`. Flyway runs before the app is ready and a failed migration stops it, so "has migrated" needs no check of its own.
- **`lume.use_case` outcome:** `UseCaseObservations` tags `outcome`: `done` when the work returns, `refused` on a `Refusal`, `failed` on anything else. Spans keep recording both throws as errors, as today.
- **`error` tag stripped:** Micrometer's observation handler adds `error` to every observation timer; a filter removes it from `lume.use_case` only, since `outcome` says the same and each exception class would add series.
- **`MetricTagGuard`:** a `MeterFilter` bean in `platform.observability` whose `map(id)` throws when a tag key ends in `_id`. A meter registered at startup stops the app; a lazy one throws on first use, so tests catch it.
- **No histograms:** Spring's default; checked by a test.
- **Tests:**
  - `MetricsTest`: after a use case that succeeds and one that's refused, the scrape has `http_server_requests_seconds`, `lume_use_case_seconds` with each outcome and without `error`, `jvm_`, `hikaricp_`, `logback_events`, and no `_bucket` lines.
  - `HealthTest`: readiness is DOWN (503) without the database.
  - `MetricTagGuardTest`: a context with a meter tagged `account_id` fails to start.
<!-- SECTION:PLAN:END -->
