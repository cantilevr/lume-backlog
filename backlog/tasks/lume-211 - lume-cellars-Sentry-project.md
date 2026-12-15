---
id: LUME-211
title: lume-cellar's Sentry project
status: To Do
assignee: []
created_date: '2026-12-15T00:43:31Z'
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
- [ ] #1 Terraform makes lume-cellar's Sentry project in the EU region, and a new error in it sends one email
- [ ] #2 The daily error limits are lume-api 100, Console 40 and lume-cellar 20
- [ ] #3 The project keeps no IP address: Sentry's own setting if the provider has it, otherwise a step by you, noted in the PR
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
