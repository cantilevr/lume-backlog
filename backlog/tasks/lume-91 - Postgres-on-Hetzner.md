---
id: LUME-91
title: Postgres on Hetzner
status: To Do
assignee: []
created_date: '2026-12-05T02:06:59Z'
updated_date: '2026-12-06T16:50:51Z'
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
- [ ] #1 lume-api on the Hetzner cluster runs its migrations as lume_owner, V2's ICU collation included, and reports ready
- [ ] #2 lume_app cannot create objects, and no Secret holds a superuser credential
- [ ] #3 The grant Job and lume-db-admin are gone
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
