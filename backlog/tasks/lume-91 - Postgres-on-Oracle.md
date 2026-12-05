---
id: LUME-91
title: Postgres on Oracle
status: To Do
assignee: []
created_date: '2026-12-05T02:06:59Z'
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

Decided with the user on 2026-12-05: while lume is in development it runs on Oracle Cloud's Always Free allowance instead of DigitalOcean (about $50 a month). The tenancy is Pay As You Go, home region eu-frankfurt-1; Hetzner with k3s is the fallback if Oracle fails. Terraform authenticates as the Default identity domain's user `terraform` (group `terraform`, a tenancy-wide manage policy); its private key is the lume-infra secret `OCI_PRIVATE_KEY`. Not secret, so in code: tenancy ocid1.tenancy.oc1..aaaaaaaaybgz52l6znsorkdflr7xa22d3vnkvpal26bbctgutivnr2r7rfla, user ocid1.user.oc1..aaaaaaaakvzhczzafpym2s2arxgyc43t45qjapux76m274rvybylvhaygi5q, fingerprint 8c:d8:78:e2:77:8e:be:59:91:7a:85:5b:3a:ce:7c:1e.

Agreed design: CloudNativePG's operator from its upstream chart; the database in its own Argo CD application, `lume-db`; one Postgres 18 instance on a 50 GB volume (Oracle's smallest), with fixed memory requests; Terraform generates the passwords of `lume_owner` and `lume_app` into Secrets that CloudNativePG's managed roles read; `lume_owner` owns the `lume` database, so the grant Job and `lume-db-admin` go; superuser access off; the API connects to `lume-db-rw` with sslmode=require; the image tag is pinned so Renovate proposes upgrades. V2's migration creates an ICU collation, which CloudNativePG's images should support.

Built from: lume-infra docs/README.md; doc-5 System overview, which this move makes stale (Docs to update)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 lume-api on the Oracle cluster runs its migrations as lume_owner, V2's ICU collation included, and reports ready
- [ ] #2 lume_app cannot create objects, and no Secret holds a superuser credential
- [ ] #3 The grant Job and lume-db-admin are gone
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
