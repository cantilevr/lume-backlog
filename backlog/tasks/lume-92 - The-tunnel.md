---
id: LUME-92
title: The tunnel
status: To Do
assignee: []
created_date: '2026-12-05T02:07:02Z'
labels: []
milestone: m-0
dependencies:
  - LUME-91
type: chore
project: lume-infra
ordinal: 76500
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. A Cloudflare Tunnel replaces the load balancer, so nothing in the cluster accepts connections from outside. This task carries the move's production check: signing in on app.lumeserve.com end to end.

Decided with the user on 2026-12-05: while lume is in development it runs on Oracle Cloud's Always Free allowance instead of DigitalOcean (about $50 a month). The tenancy is Pay As You Go, home region eu-frankfurt-1; Hetzner with k3s is the fallback if Oracle fails. Terraform authenticates as the Default identity domain's user `terraform` (group `terraform`, a tenancy-wide manage policy); its private key is the lume-infra secret `OCI_PRIVATE_KEY`. Not secret, so in code: tenancy ocid1.tenancy.oc1..aaaaaaaaybgz52l6znsorkdflr7xa22d3vnkvpal26bbctgutivnr2r7rfla, user ocid1.user.oc1..aaaaaaaakvzhczzafpym2s2arxgyc43t45qjapux76m274rvybylvhaygi5q, fingerprint 8c:d8:78:e2:77:8e:be:59:91:7a:85:5b:3a:ce:7c:1e.

Agreed design: the tunnel and its configuration in Terraform, routing api.lumeserve.com to lume-api's Service on port 8080; the api record a proxied CNAME to the tunnel; cloudflared with 2 replicas, ready on its metrics port, its token a Secret Terraform writes. The CLOUDFLARE_API_TOKEN already has Account, Cloudflare Tunnel, Edit. The zone stays Full (strict), for app and files.

Built from: lume-infra docs/README.md; doc-5 System overview, which this move makes stale (Docs to update)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 https://api.lumeserve.com answers from the Oracle cluster, and Console signs in through it
- [ ] #2 With one cloudflared pod deleted, the API keeps answering
- [ ] #3 The node has no inbound port open to the internet
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
