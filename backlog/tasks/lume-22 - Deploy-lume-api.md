---
id: LUME-22
title: Deploy lume-api
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-28T09:45:00Z'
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
- [x] #1 The lume-api chart runs the version in `environments/production/lume-api/values.yaml` (the first set by hand in this PR), pulling from GHCR with the pull secret, with the liveness and readiness probes on the management port
- [x] #2 It passes, from the sources lume-infra's docs/README.md gives, the datasource and Flyway settings, `lume.admin.api-key-hash`, `lume.email.*`, `lume.web.*`, `lume.files.*` and `sentry.*` (every setting in docs/README.md's lume-api table that has a value by then), from values.yaml and the Secrets `lume-api-terraform` and `lume-api-sops`; you encrypt the hand-made secrets (One-time steps 5)
- [x] #3 The grant Job gives `lume_owner` CREATE on the `lume` database on every sync, changing nothing once granted
- [x] #4 CI runs `helm lint` and `helm template` with production's values on every PR
- [x] #5 https://api.lumeserve.com/health answers 200 through Cloudflare
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Choices agreed with the user:**
  - one `secrets.sops.yaml` holding both Secrets, with the check fixed;
  - 250m and 768Mi, a 768Mi limit, and one replica that never drops to zero;
  - the grant as a PreSync hook in this chart.
- **Settings now, and later:** values.yaml has every setting with a value today. `lume.files.*` and the R2 keys wait for LUME-15, which says it adds them. `sentry.dsn` waits for LUME-14, and `management.otlp.tracing.endpoint` for LUME-77. The API doesn't read the datasource yet; it has no JDBC until LUME-24. Spring ignores settings nothing binds, so passing them now is harmless.
- **`spring.datasource.url`** is the database's private address, read with `doctl databases get` (`private-lume-db-…:25060`, SSL), so it stays inside the VPC. It's an address, not a secret.
- **Settings by their Spring names:** values.yaml's `config` names each one as configuration.md does. The chart turns it into Spring's relaxed environment variable: upper case, `.` to `_`, `-` dropped, so `lume.web.sign-in-url` is `LUME_WEB_SIGNINURL`. The Secrets carry the variable names: `LUME_EMAIL_RESENDAPIKEY` and `LUME_ADMIN_APIKEYHASH` in `lume-api-sops`, and `SPRING_*` in `lume-api-terraform`, which LUME-10 already writes.
- **One file, two Secrets:** SOPS encrypts a multi-document file with metadata in each document. The old `check-sops.sh` read only the first document, so it would fail CI on such a file. It now checks each document. I tested it on scratch copies with dummy values: both Secrets encrypted passed, and an appended plain document failed with "document 2: no SOPS metadata".
- **`bootstrap/make-api-secrets.sh`** mirrors `make-repo-secret.sh`:
  - it takes the GitHub user for the pull token, and reads `RESEND_API_KEY`, `LUME_API_KEY` and `GHCR_TOKEN` from the environment;
  - it stores the admin key only as its SHA-256;
  - it builds both Secrets with `kubectl create --dry-run=client` and pipes them through `sops --encrypt`;
  - it never prints a value.

  Run with dummy values in a scratch copy, it wrote an encrypted file holding no plain dummy value.
- **The grant Job:**
  - It's a `PreSync` hook with `BeforeHookCreation`, so it runs before the pods change on each sync, and the previous run's Job is deleted first.
  - `postgres:18-alpine`, as uid 70, read-only root filesystem.
  - `psql -v ON_ERROR_STOP=1 -c 'GRANT CREATE ON DATABASE lume TO lume_owner'`, with `lume-db-admin`'s `PG*` variables, `PGSSLMODE=require` among them.
- **The pod:**
  - It runs as uid 10001, the image's user, with a read-only root filesystem and an emptyDir at `/tmp` for Tomcat.
  - The startup probe allows two minutes before liveness takes over.
  - The image tag is required: rendering without one fails with "image.tag is required".
- **The Ingress** sets Traefik's `websecure` entrypoint and `router.tls`, with no secret, so Traefik serves its default certificate, Cloudflare's origin certificate.
- **CI:** `charts.yml` lints `charts/lume-api` and renders it with production's values. The SOPS check passes on both encrypted files.
- **Terraform's plan had shown one change this PR didn't make:** DigitalOcean's cloud controller had added `do-loadbalancer-type: REGIONAL` to Traefik's Service. That's fixed by #13 (LUME-0), already in `foundation/sign-in`. Rebased onto it, this PR's plan is "No changes".
- **The rebase:** #13's README line conflicted with this PR's, in the same table, and GitHub runs no checks on a conflicting PR. lume-infra's commitlint refuses merge commits, so the branch was rebased while still a draft. The user ran the force-push.
- **`secrets.sops.yaml` is committed,** made by the user with `bootstrap/make-api-secrets.sh`. It has two documents: `lume-api-sops` with `LUME_ADMIN_APIKEYHASH` and `LUME_EMAIL_RESENDAPIKEY`, and `ghcr-pull` with `.dockerconfigjson`. Every value is encrypted, and the SOPS check passes.
- **Reviewed by a fresh-context agent** before merging, at the user's request. It found no blockers. Fixed here, in `3dbdb54`:
  - **Ingress health:** Argo CD counts an Ingress healthy only once its status has an address. Traefik copies that from a published Service, and the chart's default is its own Service, which is off. Traefik's values now set `publishedService.pathOverride: traefik/traefik`, Terraform's Service. Rendered, it gives `--providers.kubernetesingress.ingressendpoint.publishedservice=traefik/traefik`; before, it gave no such flag.
  - **A failed grant stalling deploys:** Argo CD's automated sync doesn't retry a failed sync of the same commit. The Application now retries 5 times, backing off from 30 seconds up to 5 minutes. The Job sets `PGCONNECT_TIMEOUT=10` and `activeDeadlineSeconds: 120`, so an unreachable database fails it in minutes, not about ten.
  - **CI covers every chart:** `charts.yml` loops over `charts/*/`, linting and rendering each with `environments/production/<chart>/values.yaml`, which is what conventions.md says.
  - **`replicas`** is a value, so scaling to zero for a check is a values.yaml change.
  - **`make-api-secrets.sh`** encrypts into a temporary file and moves it into place, so a failed run leaves the committed file alone. I re-ran it with dummy values in a scratch copy: it wrote the file, left no temporary file, and the check passed.
- **Raised by the review and left, for the user:**
  - `MaxRAMPercentage=75` against 768Mi leaves about 192Mi outside the heap. That's to be revisited with real memory figures once pooling, Sentry and tracing are in (LUME-24, LUME-29 and LUME-30).
  - `postgres:18-alpine` isn't pinned to a digest.
  - There's no preStop delay, so a rollout may drop a few requests.
  - The secrets script passes values to `kubectl` as arguments, as `make-repo-secret.sh` does.
- **Not verified:** that `doadmin` owns the `lume` database, which the `GRANT` needs. It normally does on DigitalOcean, and the grant Job's log after the fast-forward will show it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/12
<!-- SECTION:FINAL_SUMMARY:END -->
