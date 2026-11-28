---
id: LUME-14
title: The Sentry projects
status: Done
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-28T11:38:00Z'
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
- [x] #1 Sentry projects for lume-api and lume-console, EU region, with their rate limit, are in Terraform
- [x] #2 Terraform writes the API's DSN into a Kubernetes Secret, and outputs Console's for its build
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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
5. README: a Sentry section with the projects, keys and limits, in this pull request.

Checked by the plan in CI, and in production after the fast-forward (see Acceptance criteria).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: the organisation's slug is `cantilevr`, and the limits are 120 a day for the API and 40 for Console.
- **The organisation, read with the Sentry CLI:** `cantilevr`, on the Developer plan, with its region at `de.sentry.io`. It has one team, `cantilevr`, made with the organisation, and no projects yet.
- **The team:** the projects use `cantilevr`, passed by its slug. Terraform doesn't manage it, since the CI token's scopes (`project:admin`, `org:read`) can't create a team.
- **Keys:** `default_key = false`, so each project has only Terraform's key, the one with the limit.
- **Alerts:** `default_rules` stays on. Sentry's default rule emails a new issue, which is doc-5's "A new error".
- **Console's output** is `nonsensitive`: a browser DSN ships in Console's JavaScript. The API's DSN goes into the Secret as Sentry's public DSN, the form an SDK takes.
- **The lock file** adds only `jianyuan/sentry` 0.17.0, hashed for Linux and macOS. `init -upgrade` had also moved the kubernetes provider to 3.6.0, which I reverted, so this pull request changes no other provider.
- **What the plan can't show:** whether the token may create projects in the team, and whether the Developer plan allows per-key rate limits. Some of Sentry's docs say per-key rate limits need a paid plan. No project existed to check, so the user checks after the apply. If the apply on `main` fails on either point, the fix is another pull request. Resources that failed aren't saved in the state, so the next apply creates them.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/14
<!-- SECTION:FINAL_SUMMARY:END -->
