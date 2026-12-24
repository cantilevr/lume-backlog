---
id: LUME-366
title: 'lume-infra: lume-cellar''s probes read /health'
status: To Do
assignee: []
created_date: '2026-12-23T03:01:25Z'
updated_date: '2026-12-24T01:52:07Z'
labels:
  - cellar
dependencies:
  - LUME-365
type: chore
project: lume-infra
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-cellar serves its health path as `/health` instead of `/_health` (LUME-365). The liveness, readiness and startup probes in `charts/lume-cellar/templates/deployment.yaml`, and Grafana's uptime check in `terraform/grafana.tf`, move to it.

Integration branch: chore/plain-health-and-fail-paths

lume-cellar's release records its new image tag on this branch, so the image and the probes land in production in one merge. Until Terraform applies, Grafana's check still reads `/_health` and fails: apply it as part of landing.

Docs to update: lume-infra `docs/README.md`, lume-cellar's probes and its uptime check.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 lume-cellar's pods become ready and stay ready on the image that serves /health
- [ ] #2 The lume-cellar unreachable check passes against https://cellar.lumeserve.com/health
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
