---
id: LUME-94
title: DigitalOcean removed
status: Done
assignee: []
created_date: '2026-12-05T02:07:07Z'
updated_date: '2026-12-07T00:54:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-92
  - LUME-93
type: chore
project: lume-infra
ordinal: 76700
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. Once the API runs on Hetzner, DigitalOcean goes. Merging this task's pull request into foundation/sign-in changes nothing; the user's fast-forward of main destroys DigitalOcean's cluster, database and load balancer, and that fast-forward is their go-ahead. Afterwards the user closes the DigitalOcean account and deletes DIGITALOCEAN_TOKEN.

Its pull request's Docs to update: doc-5 System overview (cluster, database, ingress, infrastructure as code, monitoring, and the Database getting full or busy alert), doc-43 Target architecture (the Postgres container), and doc-20 Legal and compliance (DigitalOcean replaced by Hetzner, Germany), with an open question for the user: does Hetzner's data processing agreement, accepted in its console, need recording?

Built from: lume-infra docs/README.md; doc-5 System overview, which this move makes stale (Docs to update)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 No DigitalOcean resource or provider is left in Terraform, and the plan destroys only DigitalOcean's cluster, database, its users and firewall, and the load balancer
- [x] #2 CI no longer reads DIGITALOCEAN_TOKEN
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The second of LUME-94's two pull requests (the first was #26, agreed in chat on 2026-12-07). DigitalOcean's resources were destroyed by #26's apply: its cluster, managed database (database, users, firewall); the load balancer went when its `traefik` Service was deleted, before the apply. This removes what's left:

- the `digitalocean` provider from `terraform/versions.tf` and `.terraform.lock.hcl`;
- `DIGITALOCEAN_TOKEN` from `terraform.yml`;
- DigitalOcean from the docs: Providers, the CI secrets table, and the Hetzner section.

Its plan must have no DigitalOcean change. Then you delete the `DIGITALOCEAN_TOKEN` secret and close the DigitalOcean account.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- #26's apply destroyed 6 resources, not 7: deleting the `traefik` namespace on DigitalOcean's cluster had already removed `lume-lb` (id `f686ce1c…`), so Terraform's refresh dropped it from state.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/26
<!-- SECTION:FINAL_SUMMARY:END -->
