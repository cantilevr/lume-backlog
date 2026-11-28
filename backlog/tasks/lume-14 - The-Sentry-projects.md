---
id: LUME-14
title: The Sentry projects
status: In Progress
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-28T11:27:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-12
type: chore
project: lume-infra
ordinal: 14000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty. The API and Console report errors from slice 0, so their DSNs are needed first.

Built from: doc-5 Errors, Monitoring configuration
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Sentry projects for lume-api and lume-console, EU region, with their rate limit, are in Terraform
- [ ] #2 Terraform writes the API's DSN into a Kubernetes Secret, and outputs Console's for its build
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. `versions.tf`: add the Sentry provider, `jianyuan/sentry` `~> 0.17`, with its hashes in `.terraform.lock.hcl` for Linux and macOS.
2. `sentry.tf`, one file per provider:
   - The provider at Sentry's EU address, `https://de.sentry.io/api/`, with its token from `SENTRY_AUTH_TOKEN`.
   - The organisation `cantilevr`, and its existing team `cantilevr`, which Sentry made with the organisation. The projects need a team, and the CI token can't create one (`project:admin`, `org:read`).
   - `sentry_project` `lume-api` (`java-spring-boot`) and `lume-console` (`javascript-react`), with `default_key = false`, and Sentry's default alert rule kept. That rule emails new issues, which is doc-5's "A new error".
   - One `sentry_key` per project, rate-limited per day: 120 a day for the API and 40 for Console. Even with both looping all month that's 4,960 events, under the free tier's 5,000.
   - An output, `console_sentry_dsn`, with Console's public DSN for its build (LUME-34).
3. `kubernetes.tf`: add `SENTRY_DSN`, the API's public DSN, to `lume-api-terraform`.
4. `terraform.yml`: pass `SENTRY_AUTH_TOKEN` to Terraform.
5. README: a Sentry section with the projects, keys and limits.

Checked by the plan in CI, and in production after the fast-forward (see Acceptance criteria).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: the organisation's slug is `cantilevr`, and the limits are 120 a day for the API and 40 for Console.
- The organisation is on Sentry's Developer plan. Some of Sentry's docs say per-key rate limits need a paid plan. No project existed to check, so the user checks after the apply.
<!-- SECTION:NOTES:END -->
