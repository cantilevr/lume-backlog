---
id: LUME-92
title: The tunnel
status: In Progress
assignee: []
created_date: '2026-12-05T02:07:02Z'
updated_date: '2026-12-06T23:18:00Z'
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
Slice 6: Cleanups and watching. A Cloudflare Tunnel replaces the load balancer, so nothing in the cluster accepts connections from outside except the Kubernetes API. This task carries the move's production check: signing in on app.lumeserve.com end to end.

Decided with the user on 2026-12-06: Oracle Cloud is dropped, because its Pay As You Go upgrade declined every card and a Free Tier tenancy allows no OKE cluster, NAT or service gateway (LUME-89's apply failed on those limits). While lume is in development it runs on one Hetzner Cloud CAX21 server (4 Arm vCPUs, 8 GB, 80 GB disk, about 11 euros a month) with k3s, instead of DigitalOcean (about $50 a month). Terraform uses the hcloud provider with the lume-infra secret HCLOUD_TOKEN, a read/write token of the Hetzner project `lume`, which the user makes by hand.

Agreed design: the tunnel and its configuration in Terraform, routing api.lumeserve.com to lume-api's Service on port 8080; the api record a proxied CNAME to the tunnel; cloudflared with 2 replicas, ready on its metrics port, its token a Secret Terraform writes. The CLOUDFLARE_API_TOKEN already has Account, Cloudflare Tunnel, Edit. The zone stays Full (strict), for app and files.

Built from: lume-infra docs/README.md; doc-5 System overview, which this move makes stale (Docs to update)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 https://api.lumeserve.com answers from the Hetzner cluster, and Console signs in through it
- [ ] #2 With one cloudflared pod deleted, the API keeps answering
- [ ] #3 The server has no inbound port open to the internet except the Kubernetes API
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
A Cloudflare Tunnel replaces DigitalOcean's load balancer: cloudflared, in the Hetzner cluster, connects out to Cloudflare, and `api.lumeserve.com` reaches `lume-api` through it. Agreed in chat on 2026-12-06, on top of the task's design.

- **Terraform, `cloudflare.tf`:** `cloudflare_zero_trust_tunnel_cloudflared` `lume-tunnel`, configured from Cloudflare (`config_src = "cloudflare"`); its configuration routes `api.lumeserve.com` to `http://lume-api.lume.svc.cluster.local:8080`, and anything else to `http_status:404`; the `api` record becomes a proxied CNAME to `<tunnel id>.cfargotunnel.com` (the type change replaces the record: a few seconds' gap, while the API is down anyway).
- **Terraform, `kubernetes.tf`:** the namespace `cloudflared`, and the Secret `cloudflared-token` holding the tunnel's token (the data source `cloudflare_zero_trust_tunnel_cloudflared_token`).
- **A chart, `charts/cloudflared`,** and an application, `cloudflared`: Cloudflare's own `cloudflare-tunnel-remote` chart only takes the token as a Helm value. Two replicas of `cloudflare/cloudflared:2026.12.0` (repository and tag in production's values, for Renovate), running `tunnel --no-autoupdate --metrics 0.0.0.0:2000 run` with `TUNNEL_TOKEN` from the Secret; readiness and liveness on `/ready`, port 2000; 20m CPU and 64 Mi requested, 128 Mi limit; non-root, read-only root filesystem, no capabilities.
- DigitalOcean's load balancer has no reader after this, and stays in Terraform until LUME-94. The zone stays Full (strict), for `app` and `files`.
- **Docs:** README's Hetzner section, platform pieces, Secrets and namespaces tables, the zone, and lume-api's configuration.
<!-- SECTION:PLAN:END -->
