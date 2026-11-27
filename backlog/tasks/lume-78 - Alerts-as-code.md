---
id: LUME-78
title: Alerts as code
status: To Do
assignee: []
created_date: '2026-11-27T01:14:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-77
type: chore
project: lume-infra
ordinal: 78000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching.

Built from: doc-5 Monitoring; lume-infra docs/conventions.md Checking a task

This task closes the slice. Check, in production: the sweeps run once a day; scaling the API to zero fires the uptime alert.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every alert in doc-5's alert table, the uptime check on api.lumeserve.com and the contact points (Grafana IRM for urgent, ALERT_EMAIL for the rest) are in Terraform
- [ ] #2 Scaling the API to zero through a PR fires "API unreachable" to the phone, and scaling it back clears it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
