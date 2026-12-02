---
id: LUME-85
title: '`EventRetryTest` fails at random on CI'
status: To Do
assignee: []
created_date: '2026-12-02T12:41:42Z'
updated_date: '2026-12-02T13:37:01Z'
labels: []
milestone: m-0
dependencies:
  - LUME-84
type: bug
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
On LUME-40's pull request (lume-api #20, run 46880450780), CI's `check` failed three `EventRetryTest` cases from LUME-39: "a failed delivery is retried by the job once a minute has passed" (line 48: the delivery was already resubmitted before the clock moved), "after a second failure the job waits 2 minutes" (line 60) and "the 10th failed delivery is an error, the ones before it warnings" (line 103). Rerunning the job with no change passed, and they pass locally. LUME-40 doesn't touch events, but it added a Spring context (`IdentityApiTest`) that runs before the platform tests, which may change timing or which contexts exist; the job, the registry and the staleness check may not all read the same clock (each context has its own `TestClock`, Modulith may use its own time or the database's). `patterns/testing.md`: no retries, a flaky test is a bug, fixed or removed the same day.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `EventRetryTest` passes on every run, whatever other test classes run before it, checked by running the whole suite repeatedly (locally and on CI) and by running it after `IdentityApiTest` in one Gradle run
- [ ] #2 The cause is named in the pull request: which clock or which context made a delivery look due, or stuck, too early
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
