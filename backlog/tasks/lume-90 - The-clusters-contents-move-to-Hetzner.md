---
id: LUME-90
title: The cluster's contents move to Hetzner
status: Done
assignee: []
created_date: '2026-12-05T02:06:57Z'
updated_date: '2026-12-06T18:02:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-98
type: chore
project: lume-infra
ordinal: 76300
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. Terraform's Kubernetes side (namespaces and Secrets) and Argo CD move to the Hetzner cluster (LUME-98).

Decided with the user on 2026-12-06: Oracle Cloud is dropped, because its Pay As You Go upgrade declined every card and a Free Tier tenancy allows no OKE cluster, NAT or service gateway (LUME-89's apply failed on those limits). While lume is in development it runs on one Hetzner Cloud CAX21 server (4 Arm vCPUs, 8 GB, 80 GB disk, about 11 euros a month) with k3s, instead of DigitalOcean (about $50 a month). Terraform uses the hcloud provider with the lume-infra secret HCLOUD_TOKEN, a read/write token of the Hetzner project `lume`, which the user makes by hand.

Agreed design: the Kubernetes provider authenticates with the admin client certificate Terraform made in LUME-98, so CI holds no kubeconfig. The user runs bootstrap/apply.sh once on the new cluster, with a kubeconfig built from Terraform's outputs. Traefik, its Service, the origin certificate, the Cloudflare IP allowlist and lume-api's Ingress are removed, because cloudflared will route each hostname straight to its Service (the tunnel task); so no load balancer is ever created. Agreed on 2026-12-06: since DigitalOcean's Argo CD also follows main, removing the Ingress takes the public API down from this task's fast-forward until the tunnel task's; there are no users yet.

Built from: lume-infra docs/README.md; doc-5 System overview, which this move makes stale (Docs to update)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 CI plans and applies against the Hetzner cluster with no kubeconfig among its secrets
- [x] #2 Argo CD on the Hetzner cluster syncs lume-root and argo-cd from main, lume-api's sync stops only at its database grant hook until LUME-91, and no load balancer exists in the Hetzner project
- [x] #3 Traefik, its Service and the origin certificate are gone from the repo and from Terraform
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Terraform's Kubernetes side and Argo CD move to the Hetzner cluster from LUME-98. Traefik, its Service, the origin certificate and lume-api's Ingress go, because cloudflared will route straight to Services (LUME-92).

- `terraform/kubernetes.tf`: the provider reaches `https://<lume-server's IPv4>:6443`, checks it against k3s's `server-ca`, and authenticates with the admin client certificate Terraform signed in LUME-98, so CI holds no kubeconfig and installs nothing new.
- Removed: the `traefik` namespace, `kubernetes_service_v1.traefik`, `kubernetes_secret_v1.origin_cert`, `cloudflare_origin_ca_certificate.lume`, its `tls_private_key` and `tls_cert_request`, and `data.cloudflare_ip_ranges`. The `api` record keeps pointing at DigitalOcean's load balancer until LUME-92. Terraform's copies on DigitalOcean's cluster are left behind and go with it in LUME-94.
- Removed: `apps/templates/traefik.yaml`, `environments/production/traefik/`, Traefik in `apps/values.yaml`, the Traefik step in the `charts` workflow, and `charts/lume-api/templates/ingress.yaml` (agreed: the API is down from this task's fast-forward until the tunnel, since DigitalOcean's Argo CD also prunes the Ingress).
- The Secrets Terraform writes still name DigitalOcean's database until LUME-91, and `lume-api`'s PreSync grant Job can't reach it from Hetzner, so `lume-api`'s sync fails at that hook until LUME-91 (agreed: AC #2 reworded on the task rather than taking the grant Job's removal from LUME-91).
- `charts/lume-api/values.yaml`: `host`, which only the Ingress read, goes.
- `docs/README.md`: the flowchart (both Argo CDs follow `main` until DigitalOcean goes), the platform pieces, the Secrets and namespaces tables, Credentials (no kubeconfig: Terraform's client certificate), the one-time step (`bootstrap/apply.sh` with `KUBECONFIG` at the Hetzner cluster), the Hetzner section, lume-api's Service, and the zone.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The branch first held an Oracle version (the provider took its token from `oci ce cluster generate-token`). After the switch to Hetzner, it took in `foundation/sign-in` and was rebuilt: the Traefik and Ingress removal is unchanged; the `oci` CLI step in CI is gone.
- When the provider moves, Terraform refreshes `lume`, `monitoring` and their Secrets against the Hetzner cluster, finds them missing and creates them there; destroying the Traefik Service and the origin certificate's Secret finds nothing on Hetzner and only drops them from state. The originals stay on DigitalOcean's cluster.
- The `tls` provider stays: LUME-98's k3s certificates use it.
- Destroying the origin certificate revokes it, while DigitalOcean's Traefik still serves it; Cloudflare's Full (strict) then answers 526 for `api`, which is already down once DigitalOcean's Argo CD prunes the Ingress. No other proxied hostname goes to DigitalOcean.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/19
<!-- SECTION:FINAL_SUMMARY:END -->
