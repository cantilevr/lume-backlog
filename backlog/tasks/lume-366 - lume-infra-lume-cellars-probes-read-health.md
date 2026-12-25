---
id: LUME-366
title: 'lume-infra: lume-cellar''s probes read /health'
status: Done
assignee: []
created_date: '2026-12-23T03:01:25Z'
updated_date: '2026-12-25T22:51:00Z'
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
- [x] #1 lume-cellar's pods become ready and stay ready on the image that serves /health
- [x] #2 The lume-cellar unreachable check passes against https://cellar.lumeserve.com/health
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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
- Production today, on 0.1.38, answers 404 on `/health` and 200 on `/_health`. Merging to `main` starts Terraform's apply and Argo CD's sync separately, so the uptime check can fail until both are done, and "lume-cellar unreachable" may page.
- The plan changes the check and its alert's summary in place. Its third change, the order of the R2 lifecycle rules, isn't from this task: this diff doesn't touch it.
- `chore/pre-commit-hooks` (0.1.41) and `chore/imports-by-alias` (0.1.42) record lume-cellar images built without LUME-365, which don't serve `/health`. Whichever branch lands later needs lume-cellar rebased and a new image released: keeping the higher tag when the line conflicts would stall the rollout.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/55
<!-- SECTION:FINAL_SUMMARY:END -->
