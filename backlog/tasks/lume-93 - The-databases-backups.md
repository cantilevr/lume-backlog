---
id: LUME-93
title: The database's backups
status: To Do
assignee: []
created_date: '2026-12-05T02:07:04Z'
updated_date: '2026-12-06T16:50:47Z'
labels: []
milestone: m-0
dependencies:
  - LUME-91
type: chore
project: lume-infra
ordinal: 76600
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. doc-20 requires 7 days of backups. Keeping them in R2 also puts them outside Hetzner, so losing the server or the Hetzner account does not lose them; the database lives on the server's own disk (LUME-91).

Decided with the user on 2026-12-06: Oracle Cloud is dropped, because its Pay As You Go upgrade declined every card and a Free Tier tenancy allows no OKE cluster, NAT or service gateway (LUME-89's apply failed on those limits). While lume is in development it runs on one Hetzner Cloud CAX21 server (4 Arm vCPUs, 8 GB, 80 GB disk, about 11 euros a month) with k3s, instead of DigitalOcean (about $50 a month). Terraform uses the hcloud provider with the lume-infra secret HCLOUD_TOKEN, a read/write token of the Hetzner project `lume`, which the user makes by hand.

Agreed design: CloudNativePG's Barman Cloud plugin; continuous WAL and a nightly base backup to a new R2 bucket, `lume-db-backups`, in R2's EU jurisdiction, with its own token allowed only that bucket; 7 days' retention.

Built from: doc-20 Legal and compliance; lume-infra docs/README.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 WAL and a nightly base backup reach lume-db-backups, and nothing older than 7 days is kept
- [ ] #2 A temporary cluster restored from the backups holds the same rows as lume-db, and is deleted afterwards
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
