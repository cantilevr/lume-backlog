---
id: LUME-13
title: The load balancer, Traefik and the origin certificate
status: Done
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T11:38:00Z'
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
- [x] #1 Terraform creates the load balancer, and Traefik's Service adopts it through the `kubernetes.digitalocean.com/load-balancer-id` annotation
- [x] #2 Traefik serves Cloudflare's origin certificate, which Terraform writes as a TLS Secret
- [x] #3 The `api` record, proxied, takes the load balancer's address from Terraform, and https://api.lumeserve.com reaches Traefik under Full (strict)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Selector:** Traefik's pods are labelled `app.kubernetes.io/name: traefik` and `app.kubernetes.io/instance: traefik-traefik` (release `traefik`, namespace `traefik`), from `helm template` of chart 43.0.0. Terraform's Service selects them and targets the named port `websecure` (8443), so a change to the chart's port numbers doesn't break it.
- **Load balancer drift:** Terraform ignores the attributes DigitalOcean's cloud controller manages once it adopts the load balancer (rules, health check, targets, proxy protocol and so on). `terraform validate` accepted every one of them against provider 2.109.
- **No waiting:** `wait_for_load_balancer = false` on the Service, because the `api` record reads the IP from the load balancer resource, not from the Service.
- **CRDs:** the Traefik Application has `SkipDryRunOnMissingResource=true`, so the default `TLSStore` syncs together with the CRDs that define it.
- **Lock file:** `tls` 4.4.2 is now in `.terraform.lock.hcl`, with hashes for linux and darwin, amd64 and arm64. It was generated with `hashicorp/terraform:1.17.2` in Docker, since Terraform isn't installed locally.
- **First apply:** nothing is applied yet, so the plan creates all 25 resources, these included, when `foundation/sign-in` reaches `main`.
- **Out of scope:** the load balancer accepts 443 from anywhere, not only Cloudflare's IPs. Locking that down isn't in the docs; it can be a draft task if you want it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/5
<!-- SECTION:FINAL_SUMMARY:END -->
