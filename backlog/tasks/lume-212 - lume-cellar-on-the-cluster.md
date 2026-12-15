---
id: LUME-212
title: lume-cellar on the cluster
status: In Progress
assignee: []
created_date: '2026-12-15T00:43:33Z'
updated_date: '2026-12-15T15:26:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `charts/lume-cellar`, modelled on `charts/lume-api`:
  - A Deployment `lume-cellar` in `lume`: one replica, replaced without dropping to none (`maxSurge: 1`, `maxUnavailable: 0`), the image `ghcr.io/cantilevr/lume-cellar` at the tag `values.yaml` names (the chart fails without one), pulled with `ghcr-pull`, the existing pull secret in `lume`.
  - Probes on `/_health`, port 3000: startup, liveness (restarts the pod when it fails) and readiness.
  - Settings as plain environment variables from `values.yaml`'s `env` (`LUME_API_URL`, `SITE_URL`, `SENTRY_ENVIRONMENT`), and `SENTRY_DSN` from a Secret Terraform writes.
  - Runs as uid 1000, non-root, no privilege escalation, all capabilities dropped, read-only root filesystem with an `emptyDir` at `/app/.next/cache` for Next.js's image cache.
  - Asks for 50m of CPU and 256Mi, with 256Mi as its memory limit.
  - A Service `lume-cellar`, port 3000, for the tunnel in LUME-213.
- `environments/production/lume-cellar/values.yaml`: tag `0.1.0`; `LUME_API_URL` `http://lume-api.lume.svc.cluster.local:8080`, `SITE_URL` `https://cellar.lumeserve.com`, `SENTRY_ENVIRONMENT` `production`.
- `apps/templates/lume-cellar.yaml`: its Argo CD application, as `lume-api`'s, with the chart alone as its source, since it has no hand-made secrets.
- `terraform/kubernetes.tf`: the Secret `lume-cellar-terraform` in `lume`, with `SENTRY_DSN` from `sentry_key.cellar`.
- Logs: Alloy already reads every pod's logs, so lume-cellar's reach Loki with nothing added.
- `docs/README.md`: the layout, the platform table's Alloy row, Secrets, the `lume` namespace, and a "lume-cellar's configuration" section.
<!-- SECTION:PLAN:END -->
