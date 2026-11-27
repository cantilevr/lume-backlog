---
id: LUME-82
title: Only Cloudflare reaches the load balancer
status: To Do
assignee: []
created_date: '2026-11-27T12:41:18Z'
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
- [ ] #1 Traefik's load balancer accepts connections only from Cloudflare's IPv4 and IPv6 ranges, which Terraform reads from Cloudflare, so a change to them shows in the next plan
- [ ] #2 A request straight to the load balancer's IP gets no answer, while https://api.lumeserve.com still reaches Traefik
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
