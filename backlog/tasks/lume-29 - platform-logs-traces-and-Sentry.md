---
id: LUME-29
title: 'platform: logs, traces and Sentry'
status: In Review
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T21:39:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-28
type: feature
project: lume-api
ordinal: 29000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/patterns/logging.md, tracing.md; modules/platform/observability/logging.md, tracing.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every request logs one line with its route, status, refusal code and trace id; emails and phone numbers in a line are masked
- [ ] #2 Every response carries the trace id header, and a 5xx's body shows it as the reference
- [ ] #3 An unexpected error reaches Sentry with personal data masked
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `patterns/logging.md`, `patterns/tracing.md`, `patterns/requests.md`, `modules/platform/observability/logging.md` and `tracing.md`, `modules/platform/error/errors.md`, `modules/platform/jobs/jobs.md`, `modules/platform/command/dispatcher.md`, `modules/platform/security/actors.md`, `docs/configuration.md`, and Console's `patterns/errors.md` (the reference).

**Dependencies.** Spring Boot's Micrometer Tracing for OpenTelemetry, the OTel bridge and the OTLP exporter; Sentry's Spring Boot 4 starter and its Logback appender, 8.65.0.

**Log context.**
- `LogField`, an enum of the context fields and their snake_case keys; `LogContext.with(fields) { }` puts them in the MDC and restores the MDC as it found it; `LogContext.put` adds one for the rest of the current scope.
- `CallFilter` puts `actor` (`person:...`, `admin`, `system`, `anonymous`). The dispatcher puts `use_case`, `command_id` and `account_id` around each use case. `Jobs` puts `actor=system` and `job`.

**The request's line** (agreed: outside security, replacing "after `CallFilter`").
- `RequestLogFilter` runs before Spring Security, opens a `LogContext` scope, and once the response is done writes one INFO line: `method`, `route` (the matched pattern; left out when none matched), `status`, `code` when refused, `duration_ms`. It skips the health address.
- `ProblemStamp`, a `ResponseBodyAdvice`, and `CallFilter`'s own answers leave the refusal's code as a request attribute (`Problems.stamp`).

**Traces.**
- Every request traced (sampling 1.0), health not traced, an incoming `traceparent` ignored (propagation consumes nothing). Spans go to `management.otlp.tracing.endpoint` when set; it stays unset until Alloy exists (LUME-77).
- `TraceIdFilter` sets `Lume-Trace-Id` on every response, before anything else can answer.
- Agreed: every 5xx problem body carries `traceId`, the reference Console shows.
- `UseCaseObservations` wraps each use case the dispatcher runs in an observation, `lume.use_case`, contextual name its permission key: its span, and the timer LUME-30 builds on.
- `Jobs` starts each run in a span with no parent, so a run is a trace of its own.

**Jobs' line** (agreed: a job may return its count).
- `Jobs` writes one INFO line per run: `outcome`, `count` when the job returns an `Int?`, `duration_ms`; ERROR with the failure when it throws, still rethrown for the metrics. The scheduler's own error logging is turned off, so a failure is reported once. `DeleteOldCommands` returns the rows it deleted.

**Personal data.**
- `PersonalDataMask`, the one rule (agreed for phones: an optional `+`, then 9–15 digits with single spaces, dots or dashes between groups, not touching a letter or digit; and anything shaped like an email).
- `LogMasking`, a `StructuredLoggingJsonMembersCustomizer`, masks `message` and `stack_trace`; configuration drops `@version` and `level_value` and names the MDC's trace fields `trace_id`/`span_id`.
- `SentryMasking`, `beforeSend`: masks the event's message, exceptions and breadcrumbs, and drops the request's body, headers, cookies, query string and the user's IP.

**Sentry.**
- Every ERROR line becomes an event through the Logback appender; INFO and WARN before it become breadcrumbs; the MDC fields and `trace_id` become tags. Sentry's own web exception capture and tracing off; `send-default-pii` off. Without a DSN nothing is sent.
- `release` is the image's commit: the Dockerfile takes it as a build arg into `SENTRY_RELEASE`, which `release.yml` passes.
- JSON logs in the image: `LOGGING_STRUCTURED_FORMAT_CONSOLE=logstash` in the Dockerfile; locally, plain text.

**Deferred.** `OutsideCalls` comes with the first adapter (R2, LUME-31); the event header's `traceparent` and `Listening`'s fields with events (LUME-39).

**Tests.**
- `RequestLogTest` (web, structured logs on, output captured): a done request's line with route, status, actor and trace id; a refusal's line with its code; a 400 answered by `CallFilter` still has its line; an email and a phone number in a line are masked; health writes no line.
- `TraceIdTest`: every response carries `Lume-Trace-Id`, equal to the line's `trace_id`; an incoming `traceparent` isn't continued; a 500's body has `traceId` equal to the header.
- `SentryTest`: an unexpected exception reaches Sentry once (a captured transport), with personal data masked in its message and exception, no request headers or body, and `trace_id` as a tag.
- `PersonalDataMaskTest`: what is masked and what isn't (UUIDs, short numbers, dates).
- `JobLogTest`: a run's line with outcome and count, its own trace, and `job`/`actor` in the line; a failed run logs ERROR once.
- `LogContextTest`: the use case's fields are in its lines and gone after it.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before starting: `traceId` on every 5xx body; `RequestLogFilter` outside security; the phone rule above; a job returns its count.
- Sentry 8.65.0, the newest release at least two weeks old (8.66.0 is from 25 November).
- Spring Boot's `spring-boot-starter-opentelemetry` also brings `micrometer-registry-otlp`, which would push metrics over OTLP to `localhost:4318`. Only the tracing parts are added (`spring-boot-micrometer-tracing-opentelemetry`, `micrometer-tracing-bridge-otel`, `opentelemetry-exporter-otlp`), and OTLP log export is off; metrics stay LUME-30's.
- Boot 4 removed `management.otlp.tracing.endpoint` (an error-level deprecation): the setting is now `management.opentelemetry.tracing.export.otlp.endpoint`. `configuration.md` says so; lume-infra's README still names the old one (see Docs to update).
- Without an endpoint, Boot makes no OTLP exporter, so nothing tries to send spans until Alloy runs (LUME-77).
- `management.tracing.mdc.trace-id-key` and `span-id-key` name the MDC fields `trace_id` and `span_id` directly, so no renaming is needed in `LogMasking`.
- Sentry's own `SentryExceptionResolver` sits after Spring's `@ExceptionHandler` resolver; `ProblemHandler` answers every exception, so it never fires. `SentryTest` checks an unexpected error makes exactly one event.
- `sentry.context-tags` turns the context fields and `trace_id` into the event's tags. Sentry's Logback appender gives INFO and up as breadcrumbs, ERROR as events (its defaults, written out).
- ShedLock can't lock a method that returns a primitive (a skipped run returns `null`), so a job's count is `Int?`.
- `CallFilter` wrote its problem with `json.writeValue(outputStream)`, which closes the stream: the client had its answer before `RequestLogFilter` wrote the line. It now writes the bytes without closing, so the response completes when the filters return, as for every other answer.
- `Jobs` starts its span straight from the `Tracer`, not as an observation, which would have added a second timer (`lume.job`) beside `lume.job.run`. Spring's own scheduled-task observation, when the scheduler runs a job, is the span's neighbour, not its parent, so a run is still its own trace.
- detekt: `ProblemStamp` and `UseCaseObservations` are their own classes, since `ProblemHandler` and `Dispatcher` went over 11 functions; `Dispatcher`'s constructor now takes 7 dependencies, under `@Suppress("LongParameterList")`, as it already suppresses `ThrowsCount`.
- The new test contexts ran Postgres out of its 100 connections (each context's pools keep 10 idle). The new web tests share `ProblemHandlerTest`'s context, `JobLogTest` shares `JobsTest`'s, and the test task sets `spring.datasource.hikari.minimum-idle=2`.
- Test output is now the cluster's JSON (`logging.structured.format.console=logstash` on the test task), so the log tests read the real format.
<!-- SECTION:NOTES:END -->
