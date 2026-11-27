---
id: LUME-22
title: Deploy lume-api
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T12:41:20Z'
labels: []
milestone: m-0
dependencies:
  - LUME-13
  - LUME-14
  - LUME-15
  - LUME-21
  - LUME-82
type: chore
project: lume-infra
ordinal: 22000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-infra docs/README.md (lume-api's configuration, The database); lume-api docs/configuration.md, patterns/metrics.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The lume-api chart runs the version in `environments/production/lume-api/values.yaml` (the first set by hand in this PR), pulling from GHCR with the pull secret, with the liveness and readiness probes on the management port
- [ ] #2 It passes, from the sources lume-infra's docs/README.md gives, the datasource and Flyway settings, `lume.admin.api-key-hash`, `lume.email.*`, `lume.web.*`, `lume.files.*` and `sentry.*` (every setting in docs/README.md's lume-api table that has a value by then), from values.yaml and the Secrets `lume-api-terraform` and `lume-api-sops`; you encrypt the hand-made secrets (One-time steps 5)
- [ ] #3 The grant Job gives `lume_owner` CREATE on the `lume` database on every sync, changing nothing once granted
- [ ] #4 CI runs `helm lint` and `helm template` with production's values on every PR
- [ ] #5 https://api.lumeserve.com/health answers 200 through Cloudflare
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
