---
id: LUME-97
title: Oracle removed
status: To Do
assignee: []
created_date: '2026-12-06T16:50:15Z'
updated_date: '2026-12-06T16:54:33Z'
labels: []
milestone: m-0
dependencies:
  - LUME-89
type: chore
project: lume-infra
ordinal: 76210
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. LUME-89's Oracle resources are on main, and every apply on main fails on the tenancy's limits; this task takes Oracle's resources out so main applies again.

Decided with the user on 2026-12-06: Oracle Cloud is dropped, because its Pay As You Go upgrade declined every card and a Free Tier tenancy allows no OKE cluster, NAT or service gateway (LUME-89's apply failed on those limits). While lume is in development it runs on one Hetzner Cloud CAX21 server (4 Arm vCPUs, 8 GB, 80 GB disk, about 11 euros a month) with k3s, instead of DigitalOcean (about $50 a month). Terraform uses the hcloud provider with the lume-infra secret HCLOUD_TOKEN, a read/write token of the Hetzner project `lume`, which the user makes by hand.

Agreed on 2026-12-06: Terraform needs the oci provider's configuration, and so OCI_PRIVATE_KEY, to destroy what LUME-89 created, so the provider stays here and LUME-98 removes it; then the user deletes OCI_PRIVATE_KEY and closes the Oracle account. ALERT_EMAIL and the alert_email variable stay, since LUME-78 emails alerts to it.

Built from: lume-infra docs/README.md and docs/conventions.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No Oracle resource is left in Terraform or in the tenancy, and the apply on main succeeds
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
