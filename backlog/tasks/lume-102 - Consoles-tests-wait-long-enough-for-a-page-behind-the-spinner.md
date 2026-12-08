---
id: LUME-102
title: Console's tests wait long enough for a page behind the spinner
status: To Do
assignee: []
created_date: '2026-12-08T14:04:54Z'
labels:
  - console
milestone: m-0
dependencies: []
priority: low
type: bug
project: lume-console
ordinal: 85000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Console's route tests wait for a page with Testing Library's default 1 second. An account's page shows a spinner once loading passes 300 ms and keeps it at least 500 ms (src/platform/loading/use-delayed-pending.ts), so on a slow CI runner, where the first test of a file runs about ten times slower than locally while Chromium starts for the ui project, the page can't appear before about 800 ms plus rendering, and the wait runs out: logo-field.test.tsx's first test failed at 1,054 ms and passed on a rerun at 1,464 ms. The tests' wait is raised to 3 seconds in the test setup, which leaves room for the spinner on a slow runner without slowing any passing test.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A test that waits for an account's page passes when the account takes more than 300 ms to load, so the spinner shows and holds for 500 ms; a test makes that slow load
- [ ] #2 The whole unit suite passes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
