---
id: LUME-22
title: Deploy lume-api
status: In Progress
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T18:10:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-22, lume-infra `docs/README.md` (Layout, Secrets, The database, lume-api's configuration) and `docs/conventions.md`, and lume-api `docs/configuration.md` and `docs/patterns/metrics.md`.

Agreed with the user before starting:

- Both hand-made Secrets go in one `secrets.sops.yaml`, and `check-sops.sh` learns to check every document in a file.
- The pod asks for 250m CPU and 768Mi, with a 768Mi memory limit, one replica, and rolling updates that never drop to zero.
- The grant Job is an Argo CD PreSync hook in the lume-api chart.

**`charts/lume-api`:**

- **A Deployment:**
  - It runs `ghcr.io/cantilevr/lume-api:<image.tag>` with the `ghcr-pull` pull secret.
  - Ports: `http` 8080 and `management` 8081.
  - Startup, liveness and readiness probes on `/actuator/health/liveness` and `/actuator/health/readiness`, on the management port.
  - It runs as uid 10001 with a read-only root filesystem, an emptyDir at `/tmp`, and `JAVA_TOOL_OPTIONS=-XX:MaxRAMPercentage=75`.
- **Settings:**
  - Each one in values.yaml's `config` is written by its Spring name, as configuration.md lists it, and the chart turns it into Spring's environment variable: `lume.web.sign-in-url` becomes `LUME_WEB_SIGNINURL`.
  - The Secrets `lume-api-terraform` and `lume-api-sops` come in through `envFrom`.
- **A Service** on 8080, and **an Ingress** for `api.lumeserve.com` on Traefik's `websecure` entrypoint, served with the origin certificate Traefik already defaults to. The management port isn't routed.
- **The grant Job,** an Argo CD PreSync hook deleted before each new run:
  - `postgres:18-alpine` runs `GRANT CREATE ON DATABASE lume TO lume_owner` with `lume-db-admin`'s `PG*` environment.
  - GRANT changes nothing once granted.

**`environments/production/lume-api/`:**

- `values.yaml` holds `image.tag: 0.1.0`, set by hand here; LUME-23 makes CI write it. It also holds every setting that has a value now:
  - `spring.datasource.url`: the database's private address, with `sslmode=require`;
  - `lume.email.sender` and `lume.email.from`;
  - `lume.web.sign-in-url`, `lume.web.allowed-origin` and `lume.web.cookie-domain`;
  - `sentry.environment`.
- `secrets.sops.yaml` holds `lume-api-sops` (`LUME_EMAIL_RESENDAPIKEY`, `LUME_ADMIN_APIKEYHASH`) and `ghcr-pull`.
  - It's written by a new `bootstrap/make-api-secrets.sh`, which you run (One-time steps 4).
  - It takes the Resend key, your admin key, whose SHA-256 it computes, and a `read:packages` token.
  - It never prints them.
- `kustomization.yaml` and `secret-generator.yaml` for ksops, as Argo CD's own.
- Settings that wait for their tasks:
  - `lume.files.*` comes with LUME-15;
  - `sentry.dsn` with LUME-14;
  - `management.otlp.tracing.endpoint` with LUME-77.

**`apps/templates/lume-api.yaml`:** an Argo CD Application into the `lume` namespace, with two sources: the chart with production's values, and the folder built by kustomize with ksops.

**CI:**

- `charts.yml` lints `charts/lume-api` and renders it with production's values.
- `check-sops.sh` checks every document in each file.

**Checks:** after the integration branch reaches `main`, `https://api.lumeserve.com/health` should answer 200 through Cloudflare. The PR will list the commands.
<!-- SECTION:PLAN:END -->
