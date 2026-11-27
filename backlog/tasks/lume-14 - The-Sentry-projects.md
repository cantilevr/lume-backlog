---
id: LUME-14
title: The Sentry projects
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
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
