---
id: LUME-366
title: 'lume-infra: lume-cellar''s probes read /health'
status: In Progress
assignee: []
created_date: '2026-12-23T03:01:25Z'
updated_date: '2026-12-25T22:47:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/README.md` (lume-cellar's configuration; Alerts):

- `charts/lume-cellar/templates/deployment.yaml`: the startup, liveness and readiness probes read `/health`.
- `terraform/grafana.tf`: `lume-cellar-health`'s target becomes `https://cellar.lumeserve.com/health`. Its job name stays, so the "lume-cellar unreachable" rule still reads the same series.
- `docs/README.md`: both places that name the path.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The image that serves `/health`, 0.1.39 (LUME-365), is already recorded on this branch, so the probes and the image reach `main` in one merge.
<!-- SECTION:NOTES:END -->
