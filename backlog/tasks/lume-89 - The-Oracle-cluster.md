---
id: LUME-89
title: The Oracle cluster
status: To Do
assignee: []
created_date: '2026-12-05T02:06:47Z'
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
- [ ] #1 A basic OKE cluster in eu-frankfurt-1 has one Ready arm64 node with 2 OCPUs and 12 GB, which nothing on the internet can reach
- [ ] #2 A budget emails ALERT_EMAIL as soon as the tenancy's monthly cost goes above 1 euro
- [ ] #3 The plan changes no DigitalOcean resource
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
