---
id: LUME-212
title: lume-cellar on the cluster
status: Done
assignee: []
created_date: '2026-12-15T00:43:33Z'
updated_date: '2026-12-15T15:34:00Z'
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
- [x] #1 lume-cellar runs the version lume-infra's values name, one replica, and is restarted when its health check fails
- [x] #2 Every setting lume-cellar's conventions name reaches the pod: `LUME_API_URL` (the API inside the cluster), Sentry's DSN and environment, and the public base address
- [x] #3 lume-cellar's logs reach Grafana, as lume-api's do
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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
- `apps/templates/lume-cellar.yaml`: its Argo CD application, as `lume-api`'s, with the chart and a `ref: values` source with no path, as `lume-db`'s, since it has no hand-made secrets.
- `terraform/kubernetes.tf`: the Secret `lume-cellar-terraform` in `lume`, with `SENTRY_DSN` from `sentry_key.cellar`.
- Logs: Alloy already reads every pod's logs, so lume-cellar's reach Loki with nothing added.
- `docs/README.md`: the layout, the platform table's Alloy row, Secrets, the `lume` namespace, and a "lume-cellar's configuration" section.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with you: requests 50m and 256Mi, 256Mi limit; namespace `lume`, reusing `ghcr-pull`; read-only root with an `emptyDir` at `/app/.next/cache`; the Service in this task, so LUME-213 only adds the tunnel rule and its record.
- Checked `ghcr.io/cantilevr/lume-cellar:0.1.0` locally as the pod runs it (read-only root, uid 1000, all capabilities dropped, a writable `/app/.next/cache`, `HOSTNAME` set to a pod name): it starts, `/_health` answers 200, and it uses about 74 MiB.
- The application has a second source only as `ref: values`, with no path, since lume-cellar has no hand-made secrets to decrypt with ksops.
- The settings are plain environment variables (`env`), not Spring names like the API's `config`, since lume-cellar's conventions already name them as variables.
- `automountServiceAccountToken: false`: lume-cellar never calls Kubernetes.
- Logs need nothing new: Alloy's `podLogsViaLoki` reads every pod's files under `/var/log/pods`.
- 0.1.0 doesn't read its settings yet (lume-cellar's `process.env` reads come in later tasks); they reach the pod now, which is what AC #2 asks.
- The plan also updates `kubernetes_secret_v1.lume_api` in place: that comes from LUME-211, already on the integration branch, which changed the API's Sentry key rate limit. It isn't from this task.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/42
<!-- SECTION:FINAL_SUMMARY:END -->
