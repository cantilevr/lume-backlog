---
id: LUME-91
title: Postgres on Hetzner
status: Done
assignee: []
created_date: '2026-12-05T02:06:59Z'
updated_date: '2026-12-06T23:04:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-88
  - LUME-90
type: chore
project: lume-infra
ordinal: 76400
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. DigitalOcean's managed Postgres is replaced by Postgres in the cluster; nothing in the old database is kept.

Decided with the user on 2026-12-06: Oracle Cloud is dropped, because its Pay As You Go upgrade declined every card and a Free Tier tenancy allows no OKE cluster, NAT or service gateway (LUME-89's apply failed on those limits). While lume is in development it runs on one Hetzner Cloud CAX21 server (4 Arm vCPUs, 8 GB, 80 GB disk, about 11 euros a month) with k3s, instead of DigitalOcean (about $50 a month). Terraform uses the hcloud provider with the lume-infra secret HCLOUD_TOKEN, a read/write token of the Hetzner project `lume`, which the user makes by hand.

Agreed design: CloudNativePG's operator from its upstream chart; the database in its own Argo CD application, `lume-db`; one Postgres 18 instance on a k3s local-path volume on the server's own disk (agreed 2026-12-06: no Hetzner volume; if the server is lost, the data comes back from the R2 backups, LUME-93), with fixed memory requests; Terraform generates the passwords of `lume_owner` and `lume_app` into Secrets that CloudNativePG's managed roles read; `lume_owner` owns the `lume` database, so the grant Job and `lume-db-admin` go; superuser access off; the API connects to `lume-db-rw` with sslmode=require; the image tag is pinned so Renovate proposes upgrades. V2's migration creates an ICU collation, which CloudNativePG's images should support.

Built from: lume-infra docs/README.md; doc-5 System overview, which this move makes stale (Docs to update)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 lume-api on the Hetzner cluster runs its migrations as lume_owner, V2's ICU collation included, and reports ready
- [x] #2 lume_app cannot create objects, and no Secret holds a superuser credential
- [x] #3 The grant Job and lume-db-admin are gone
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
DigitalOcean's managed Postgres is replaced by Postgres in the Hetzner cluster, run by CloudNativePG; nothing in the old database is kept. Agreed in chat on 2026-12-06, on top of the task's design.

- **The operator:** an Argo CD application, `cloudnative-pg`, from the upstream chart `cloudnative-pg` 0.29.2 (operator 1.30.2), in `cnpg-system` (created by Argo CD), with server-side apply for its CRDs. Its values in `environments/production/cloudnative-pg/values.yaml`; the `charts` workflow renders it like Argo CD's.
- **The database:** a chart, `charts/lume-db`, and an application, `lume-db`, in `lume`, with `SkipDryRunOnMissingResource` so its first sync waits for the CRDs. One `Cluster`, `lume-db`:
  - one instance, `ghcr.io/cloudnative-pg/postgresql:18.7-standard-trixie` (arm64; PGDG's Postgres, built with ICU, which V2's collation needs; `standard` adds every glibc locale), its `repository` and `tag` in `environments/production/lume-db/values.yaml`, where Renovate's Helm values manager finds them;
  - 20 Gi on k3s's `local-path`; 1 Gi of memory requested and limited, 250m CPU; `shared_buffers` 256 MB;
  - `enableSuperuserAccess: false`; `enablePDB: false`, since one instance's PodDisruptionBudget would block draining the node;
  - `initdb` creates `lume`, owned by `lume_owner`, from the Secret `lume-db-owner`; a managed role, `lume_app`, can log in, from `lume-db-lume-app` (not `lume-db-app`, the name CloudNativePG gives its own generated owner Secret).
- **Terraform:** the `random` provider; `random_password` for both users; `lume-db-owner` and `lume-db-lume-app` as `kubernetes.io/basic-auth` Secrets labelled `cnpg.io/reload`; `lume-api-terraform` takes the same users and passwords. `lume-db-admin` goes. DigitalOcean's database and users stay, unused, until LUME-94.
- **lume-api:** `spring.datasource.url` is `jdbc:postgresql://lume-db-rw:5432/lume?sslmode=require`; the grant Job goes from the chart.
- **Docs:** README's platform pieces, Secrets and namespaces tables, The database, lume-api's configuration and the Hetzner section.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- CloudNativePG generates `<cluster>-app` only when `bootstrap.initdb.secret` isn't given, so no `lume-db-app` appears; the managed role's Secret is `lume-db-lume-app` anyway, to keep the names apart.
- With `enableSuperuserAccess: false`, the operator makes no `lume-db-superuser` Secret and `postgres` has no password; it is reachable only by local peer authentication inside the Postgres pod, which is how #2 is checked.
- On Postgres 15 and later, `public` belongs to the database's owner, `lume_owner`, and PUBLIC can't create in it, so `lume_app` can create nothing but temporary tables, which `lume-api`'s `patterns/tenancy.md` keeps.
- DigitalOcean's Argo CD also follows `main`: it installs the operator there, but its `lume-db` never starts (no `local-path`, no Secrets) and its `lume-api` can't reach a database. The public API is already down until the tunnel, so nothing changes for anyone; it all goes with DigitalOcean (LUME-94). Said in the README.
- `lume-api` may start before the database is up and restart until it is; it converges without help.
- The README's Alloy rows still say the database's metrics come from DigitalOcean; Alloy isn't deployed yet, and LUME-77, which deploys it, reads them from CloudNativePG.
- From the fresh review: the production values hold the image's `repository` as well as its `tag`, since Renovate's Helm values manager only finds an image with both in one map. `apps/values.yaml`'s chart versions (Argo CD's, and now CloudNativePG's) are still tracked by no Renovate manager, as before this PR.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/23
<!-- SECTION:FINAL_SUMMARY:END -->
