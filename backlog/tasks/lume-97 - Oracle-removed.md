---
id: LUME-97
title: Oracle removed
status: Done
assignee: []
created_date: '2026-12-06T16:50:15Z'
updated_date: '2026-12-06T17:01:00Z'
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
- [x] #1 No Oracle resource is left in Terraform or in the tenancy, and the apply on main succeeds
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Oracle is dropped for Hetzner (LUME-98): the tenancy never left Free Tier, whose limits refuse the OKE cluster, the NAT gateway and the service gateway, so every apply on `main` fails. This task destroys what LUME-89's apply did create.

- `terraform/oracle.tf` keeps only the `oci` provider block and the tenancy, user, fingerprint and region it needs: Terraform needs the provider's configuration, and so `OCI_PRIVATE_KEY`, to destroy the resources still in state. Every resource, data source and local goes. LUME-98 removes the provider, its variable and the secret once this apply has run.
- The apply on `main` destroys what's in state: the budget and its alert rule, the compartment `lume`, the VCN, the internet gateway, both security lists, the public route table and the endpoint subnet (the NAT and service gateways, the private route table, the node subnet, the cluster and the node pool were never created).
- `ALERT_EMAIL` and the `alert_email` variable stay: LUME-78 emails alerts to it.
- `docs/README.md`: the Oracle Cloud section becomes a note that only the provider remains, until LUME-98; the layout, the flowchart and the credentials say so. `docs/conventions.md` keeps Oracle among the providers until LUME-98.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- LUME-89's apply created only what's in state: the NAT gateway, service gateway and cluster were refused at once, and the private route table, node subnet and node pool were never attempted, so nothing outside state can keep the compartment from being deleted.
- Oracle deletes a compartment asynchronously and refuses while it still counts resources it has just terminated; if the apply on `main` fails only at `oci_identity_compartment.lume`, re-run the workflow.
- `alert_email` has no reader until LUME-78 now that the budget's alert rule is gone; it stays, as agreed on the task.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/20
<!-- SECTION:FINAL_SUMMARY:END -->
