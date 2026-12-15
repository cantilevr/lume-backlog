---
id: LUME-211
title: lume-cellar's Sentry project
status: Done
assignee: []
created_date: '2026-12-15T00:43:31Z'
updated_date: '2026-12-15T15:16:00Z'
labels:
  - cellar
milestone: m-3
dependencies: []
type: chore
project: lume-infra
ordinal: 169000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-cellar `docs/conventions.md` (Sentry: no IP, cookie or header) and lume-infra `terraform/sentry.tf`.

Its new-error alert is a `sentry_alert` of its own, and Sentry's default alert on the new project is removed, so a new error sends one email. The daily limits are lume-api 100, Console 40 and lume-cellar 20 errors: 160 a day, 4,960 a month, under the free plan's 5,000.

Docs to update: doc-5, lume-cellar's errors go to Sentry.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Terraform makes lume-cellar's Sentry project in the EU region, and a new error in it sends one email
- [x] #2 The daily error limits are lume-api 100, Console 40 and lume-cellar 20
- [x] #3 The project keeps no IP address: Sentry's own setting if the provider has it, otherwise a step by you, noted in the PR
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
In `terraform/sentry.tf`, from lume-cellar's `docs/conventions.md` (Sentry: no IP, cookie or header):

- A `sentry_project` `lume-cellar`, platform `javascript-nextjs`, team `cantilevr`, in the EU region (the provider's `de.sentry.io`), with `default_key = false`, `default_rules = false` (so Sentry makes no default alert) and `scrub_ip_addresses = true` (the provider has the setting, so no hand step).
- A `sentry_key` `lume-cellar`, 20 events a day; `lume-api`'s key goes from 120 to 100, Console stays 40: 160 a day.
- Its own `A new error in lume-cellar` `sentry_alert`, as the other two: the projects' map gains `cellar`, and the imports only cover the two alerts that were Sentry's defaults.
- The DSN's way to the pod is LUME-212's; nothing here writes it.
- `docs/README.md`'s Sentry section: the new row, the limits, the alert and the IP setting.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The provider (jianyuan/sentry 0.18.0) has both settings the task needs on `sentry_project`: `default_rules` (no default alert at creation) and `scrub_ip_addresses` ("Prevent storing of IP addresses"). No hand step is needed.
- `data.sentry_project_error_monitor` was read at plan, because the project's slug is known from config, and the plan failed with a 404 before the project existed. It now reads the project's `id`. The id is the slug, but it is unknown until the project exists, so only a new project's monitor is read at apply. `depends_on` would have deferred all three and made the other two alerts show as changing (raised in review).
- The plan also shows Cloudflare, R2 and `lume-api`'s Secret changing. Those come from other work already on the integration branch, not from this task.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/40
<!-- SECTION:FINAL_SUMMARY:END -->
