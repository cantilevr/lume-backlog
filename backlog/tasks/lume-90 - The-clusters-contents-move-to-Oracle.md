---
id: LUME-90
title: The cluster's contents move to Oracle
status: To Do
assignee: []
created_date: '2026-12-05T02:06:57Z'
labels: []
milestone: m-0
dependencies:
  - LUME-89
type: chore
project: lume-infra
ordinal: 76300
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. Terraform's Kubernetes side (namespaces and Secrets) and Argo CD move to the Oracle cluster.

Decided with the user on 2026-12-05: while lume is in development it runs on Oracle Cloud's Always Free allowance instead of DigitalOcean (about $50 a month). The tenancy is Pay As You Go, home region eu-frankfurt-1; Hetzner with k3s is the fallback if Oracle fails. Terraform authenticates as the Default identity domain's user `terraform` (group `terraform`, a tenancy-wide manage policy); its private key is the lume-infra secret `OCI_PRIVATE_KEY`. Not secret, so in code: tenancy ocid1.tenancy.oc1..aaaaaaaaybgz52l6znsorkdflr7xa22d3vnkvpal26bbctgutivnr2r7rfla, user ocid1.user.oc1..aaaaaaaakvzhczzafpym2s2arxgyc43t45qjapux76m274rvybylvhaygi5q, fingerprint 8c:d8:78:e2:77:8e:be:59:91:7a:85:5b:3a:ce:7c:1e.

Agreed design: the Kubernetes provider gets its token from `oci ce cluster generate-token`, so CI installs the oci CLI and writes OCI_PRIVATE_KEY to a file. The user runs bootstrap/apply.sh once on the new cluster, with their own API key. Traefik, its Service, the origin certificate and the Cloudflare IP allowlist are removed, because cloudflared will route each hostname straight to its Service (the tunnel task); so no Oracle load balancer is ever created. The api record keeps pointing at DigitalOcean's load balancer until the tunnel task; the public API is expected to be down between the Postgres task's fast-forward and the tunnel task's, since there are no users yet.

Built from: lume-infra docs/README.md; doc-5 System overview, which this move makes stale (Docs to update)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 CI plans and applies against the Oracle cluster with no kubeconfig among its secrets
- [ ] #2 Argo CD on the Oracle cluster syncs every application from main, and no load balancer exists in the tenancy
- [ ] #3 Traefik, its Service and the origin certificate are gone from the repo and from Terraform
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
