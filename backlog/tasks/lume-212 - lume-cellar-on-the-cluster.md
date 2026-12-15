---
id: LUME-212
title: lume-cellar on the cluster
status: To Do
assignee: []
created_date: '2026-12-15T00:43:33Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-210
  - LUME-211
type: chore
project: lume-infra
ordinal: 170000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-cellar `docs/conventions.md` (Running: `LUME_API_URL`, `SITE_URL`, `SENTRY_DSN`, `SENTRY_ENVIRONMENT`; the health path) and lume-infra's lume-api chart as the model.

Docs to update: doc-5, Deployables and the cluster: lume-cellar runs on k3s, its logs go to Grafana.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 lume-cellar runs the version lume-infra's values name, one replica, and is restarted when its health check fails
- [ ] #2 Every setting lume-cellar's conventions name reaches the pod: `LUME_API_URL` (the API inside the cluster), Sentry's DSN and environment, and the public base address
- [ ] #3 lume-cellar's logs reach Grafana, as lume-api's do
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
