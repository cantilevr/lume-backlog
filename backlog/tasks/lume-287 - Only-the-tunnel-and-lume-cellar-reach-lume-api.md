---
id: LUME-287
title: Only the tunnel and lume-cellar reach lume-api
status: To Do
assignee: []
created_date: '2026-12-18T23:00:04Z'
labels:
  - agents
milestone: m-4
dependencies: []
type: chore
project: lume-infra
ordinal: 232000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

lume-api trusts `CF-Connecting-IP` (lume-api `limits.md`), so nothing but cloudflared, which carries
Cloudflare's header, and lume-cellar, which calls without it, may reach its port. k3s enforces network
policies (nothing disables kube-router's controller); traffic from the pod's own node, the kubelet's
probes, is always allowed.

Docs to update: doc-5, the cluster: the API's network policy.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 lume-api's chart has a `NetworkPolicy`: port 8080 only from the `cloudflared` namespace and lume-cellar's pods, port 8081 only from the `monitoring` namespace
- [ ] #2 The rendered chart's policy allows exactly that: 8080 from the `cloudflared` namespace and lume-cellar's pods, 8081 from the `monitoring` namespace, and nothing else
- [ ] #3 `docs/README.md`'s lume-api section says who may reach the API
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
