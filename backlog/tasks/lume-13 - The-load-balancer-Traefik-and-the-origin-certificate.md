---
id: LUME-13
title: The load balancer, Traefik and the origin certificate
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-12
  - LUME-11
type: chore
project: lume-infra
ordinal: 13000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-infra docs/README.md (platform pieces); doc-5 Edge, Ingress
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Terraform creates the load balancer, and Traefik's Service adopts it through the `kubernetes.digitalocean.com/load-balancer-id` annotation
- [ ] #2 Traefik serves Cloudflare's origin certificate, which Terraform writes as a TLS Secret
- [ ] #3 The `api` record, proxied, takes the load balancer's address from Terraform, and https://api.lumeserve.com reaches Traefik under Full (strict)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
