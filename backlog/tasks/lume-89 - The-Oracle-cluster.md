---
id: LUME-89
title: The Oracle cluster
status: Done
assignee: []
created_date: '2026-12-05T02:06:47Z'
updated_date: '2026-12-06T16:01:00Z'
labels: []
milestone: m-0
dependencies: []
type: chore
project: lume-infra
ordinal: 76200
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. The cluster lume moves to, created next to DigitalOcean's, so nothing running changes yet.

Decided with the user on 2026-12-05: while lume is in development it runs on Oracle Cloud's Always Free allowance instead of DigitalOcean (about $50 a month). The tenancy is Pay As You Go, home region eu-frankfurt-1; Hetzner with k3s is the fallback if Oracle fails. Terraform authenticates as the Default identity domain's user `terraform` (group `terraform`, a tenancy-wide manage policy); its private key is the lume-infra secret `OCI_PRIVATE_KEY`. Not secret, so in code: tenancy ocid1.tenancy.oc1..aaaaaaaaybgz52l6znsorkdflr7xa22d3vnkvpal26bbctgutivnr2r7rfla, user ocid1.user.oc1..aaaaaaaakvzhczzafpym2s2arxgyc43t45qjapux76m274rvybylvhaygi5q, fingerprint 8c:d8:78:e2:77:8e:be:59:91:7a:85:5b:3a:ce:7c:1e.

Agreed design: one VCN; the node in a private subnet with a NAT gateway and nothing allowed in (if a NAT gateway is not free on Pay As You Go, a public IP with every inbound port closed); a basic OKE cluster, which has no control-plane fee, with a public Kubernetes API endpoint because CI reaches it from GitHub's runners; the Kubernetes version pinned, and upgraded by pull request since a basic cluster does not upgrade itself; one VM.Standard.A1.Flex node with 2 OCPUs, 12 GB and a 50 GB boot volume. The Always Free allowance is 2 OCPUs, 12 GB and 200 GB of volumes in all. If Oracle has no capacity, the apply is retried.

Built from: lume-infra docs/README.md; doc-5 System overview, which this move makes stale (Docs to update)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A basic OKE cluster in eu-frankfurt-1 has one Ready arm64 node with 2 OCPUs and 12 GB, which nothing on the internet can reach
- [x] #2 A budget emails ALERT_EMAIL as soon as the tenancy's monthly cost goes above 1 euro
- [x] #3 The plan changes no DigitalOcean resource
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
A new `terraform/oracle.tf`, next to DigitalOcean's resources, which stay untouched.

- The `oracle/oci` provider, with the tenancy, user, fingerprint and region (`eu-frankfurt-1`) in code; the private key from `TF_VAR_oci_private_key`, which CI fills from the `OCI_PRIVATE_KEY` secret.
- A compartment, `lume`, for every Oracle resource.
- One VCN, `lume-vcn` (10.0.0.0/16), with:
  - an API endpoint subnet, public (10.0.0.0/28), whose security list lets 6443 in from anywhere, and the nodes' traffic on 6443 and 12250;
  - a node subnet, private (10.0.10.0/24), with no public IPs, whose security list lets in only traffic from inside the VCN;
  - a NAT gateway and a service gateway (all Oracle services in Frankfurt) for the node's outbound traffic; no internet gateway route from the node subnet.
- A basic OKE cluster, `lume-cluster`, Kubernetes 1.37.1 pinned, flannel overlay, public API endpoint.
- One node pool, `lume-pool`: one `VM.Standard.A1.Flex` node, 2 OCPUs, 12 GB, 50 GB boot volume, no SSH key, placeable in any of Frankfurt's three availability domains, its OKE aarch64 image, `Oracle-Linux-9.8-aarch64-2026.10.16-0-OKE-1.37.1-2067`, pinned by name next to the version and looked up by a data source.
- A budget on the tenancy, EUR 1 a month, with one rule on actual spend at 100%, emailing `ALERT_EMAIL` (`TF_VAR_alert_email`, sensitive, from the GitHub Actions secret `ALERT_EMAIL`).
- If Oracle has no A1 capacity, the apply fails and the workflow is re-run by hand.
- lume-infra's README (Layout, Credentials, a section on Oracle) and conventions.md (Providers) updated.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- OKE offers v1.37.1, and for it Oracle Linux 8.10 and 9.8 aarch64 images, read from `oci_containerengine_node_pool_option` in this PR's plan; the newest 9.8 image is pinned. The data source reads from the tenancy, since the `lume` compartment doesn't exist until apply.
- The endpoint subnet routes through an internet gateway, which the public API endpoint needs; the node subnet has no route to it.
- The plan also updates `cloudflare_r2_bucket_lifecycle.files` in place: Cloudflare returns its two rules in the other order. That drift was there before this branch; applying it changes nothing.
- This repo is public. The first plans printed `ALERT_EMAIL` in the plan comment and in the runs' `env` blocks, since it was a variable. Agreed with the user: `alert_email` is sensitive, `ALERT_EMAIL` is now a repo secret (masked in logs), and the earlier runs' logs and the old plan comment were deleted. The `ALERT_EMAIL` variable can go.
- From the fresh review: the node subnet also admits ICMP 3/4 from anywhere (Oracle's OKE rules, for path MTU discovery through the NAT gateway; it opens no connection); the node pool has a precondition that names the missing image if OKE stops offering it; the README says the budget's email comes hours after the cost and that the first apply may need a re-run while Oracle's IAM catches up with the new compartment.
- The tenancy bills in euros (confirmed by the user), so the budget's amount is 1.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/18
<!-- SECTION:FINAL_SUMMARY:END -->
