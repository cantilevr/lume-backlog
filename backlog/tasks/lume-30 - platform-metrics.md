---
id: LUME-30
title: 'platform: metrics'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T23:43:00Z'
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
- [x] #1 The management port's /actuator/prometheus exposes the request and lume.use_case meters in patterns/metrics.md; readiness is DOWN without the database
- [x] #2 A metric tag ending in `_id` stops the app at startup (MetricTagGuard)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Outcome without catching `Throwable`:** detekt refuses a generic catch, so `UseCaseObservations` wraps the work in `runCatching` and sets `outcome` from success, a `Refusal`, or anything else, as `Jobs` does. The observation is started by hand rather than with `observe()`, because `outcome` is only known once the work ends.
- **The `error` filter** is a `MeterFilter` bean in `ObservabilityConfig`, matching `lume.use_case` by name. `http.server.requests` keeps Spring's own `error` and `exception` tags.
- **Readiness check proven:** with the `readiness` group removed, `HealthTest` › readiness answers DOWN fails; with it, it passes.
- **Fixture:** `FailingUseCase` (`FailingQuery`, `account:widgets:break`) throws a plain error, to give `lume.use_case` a `failed` outcome. Added to `TestUseCases` and to the testing doc's diagram.
- **After a fresh-context review** (agreed with the user):
  - **Id-like tags:** the guard now refuses keys ending in `_id`, `.id`, `-id` or `Id`, not only `_id`; a bare `id` (JVM meters use it) and words like `valid` pass.
  - **A lazy trip, documented:** if a meter made on first use trips the guard, the call that made it fails: a use case answers 500 after its command committed, and its span is never ended, because the metrics handler throws before the tracing handler stops. Kept, since tests reach every use case; written in the module's `metrics.md`.
  - **`patterns/metrics.md`'s Addresses row** said the management port shows Actuator's other endpoints; only `health` and `prometheus` are exposed, and the row now says so.
  - **Lazy path tested**, and the given/when/then markers added to the new tests.
- **Guard test:** `MetricTagGuardTest` starts a small context with Boot's metrics auto-configuration and the guard. Boot applies every `MeterFilter` bean to the registry, as in the app.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/15
<!-- SECTION:FINAL_SUMMARY:END -->
