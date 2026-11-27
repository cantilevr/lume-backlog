---
id: LUME-13
title: The load balancer, Traefik and the origin certificate
status: In Progress
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T11:32:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from lume-infra `docs/README.md` (Platform pieces, Secrets, The zone) and doc-5 (Edge, Ingress), with the choices agreed on the task:

- **Load balancer:** `digitalocean_loadbalancer` `lume-lb` in `fra1`, in the cluster's VPC, with one TCP 443 rule. DigitalOcean's cloud controller takes over its rules, health check and targets once Traefik's Service adopts it, so Terraform ignores those changes.
- **Traefik's Service, in Terraform:** `kubernetes_service_v1` `traefik` in `traefik`, of type LoadBalancer. It carries `kubernetes.digitalocean.com/load-balancer-id` set to the load balancer's id, and `service.beta.kubernetes.io/do-loadbalancer-name` set to its name, so the cloud controller adopts it rather than making its own. It exposes 443 to Traefik's `websecure` port, with the chart's pod selector. The chart's own Service is off.
- **Origin certificate:** a `tls_private_key` and `tls_cert_request` (the `hashicorp/tls` provider is new), and a `cloudflare_origin_ca_certificate` for `lumeserve.com` and `*.lumeserve.com`, RSA, 15 years. Terraform writes them into the TLS Secret `origin-cert` in `traefik`.
- **The `api` record:** an A record on `api.lumeserve.com`, proxied, with the load balancer's IP as its content.
- **Traefik:** an application in `apps/` from Traefik's upstream chart, pinned, with `environments/production/traefik/values.yaml`. The chart's Service is off, and `origin-cert` is the default certificate of the default TLSStore. There's no dashboard route.
<!-- SECTION:PLAN:END -->
