---
id: LUME-82
title: Only Cloudflare reaches the load balancer
status: Done
assignee: []
created_date: '2026-11-27T12:41:18Z'
updated_date: '2026-11-27T12:59:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-13
type: chore
project: lume-infra
ordinal: 13500
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty. LUME-13's check showed that a request to the load balancer's IP reaches Traefik without Cloudflare, skipping its protections and letting a caller set the client IP headers itself.

Built from: doc-5 Edge; lume-infra docs/README.md (Traefik)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Traefik's load balancer accepts connections only from Cloudflare's IPv4 and IPv6 ranges, which Terraform reads from Cloudflare, so a change to them shows in the next plan
- [x] #2 A request straight to the load balancer's IP gets no answer, while https://api.lumeserve.com still reaches Traefik
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-82, lume-infra `docs/README.md` (Traefik) and doc-5 (Edge):

- Terraform reads Cloudflare's ranges with the `cloudflare_ip_ranges` data source.
- Traefik's Service, which Terraform owns, sets `load_balancer_source_ranges` to their IPv4 and IPv6 CIDRs. DigitalOcean's cloud controller turns that into the load balancer's firewall allow list.
- Because the ranges are read on every plan, a change Cloudflare makes to them shows up as a change to the Service.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Why on the Service:** DigitalOcean's cloud controller rebuilds the load balancer's firewall from the Service on every sync (`buildFirewall` in `digitalocean-cloud-controller-manager`). A `firewall` block on the Terraform load balancer would be wiped, and the load balancer already ignores those changes.
- **Why `loadBalancerSourceRanges`:** DigitalOcean's annotations doc calls it "the preferred way to enter allow rules", over the `do-loadbalancer-allow-rules` annotation, and it takes precedence over that annotation. It's also the standard Kubernetes field.
- **IPv6:** DigitalOcean's docs don't say whether a load balancer's firewall takes IPv6 CIDRs. I checked with `kubectl apply --dry-run=server`, which runs DigitalOcean's admission webhook (`sideEffects: None`). The webhook does a validate-only update of the load balancer, and it accepted all of Cloudflare's current ranges, IPv4 and IPv6. Nothing was changed.
- **Only Cloudflare's IPv4 ranges strictly matter:** the `api` record is an A record, so Cloudflare reaches the origin over IPv4. The IPv6 ranges are there because the load balancer also has an IPv6 address, and an allow list blocks every source it doesn't list.
- `terraform validate` and `fmt -check` pass, run locally in `hashicorp/terraform:1.17.2`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/11
<!-- SECTION:FINAL_SUMMARY:END -->
