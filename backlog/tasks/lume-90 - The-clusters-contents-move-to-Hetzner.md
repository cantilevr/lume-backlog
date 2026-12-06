---
id: LUME-90
title: The cluster's contents move to Hetzner
status: In Progress
assignee: []
created_date: '2026-12-05T02:06:57Z'
updated_date: '2026-12-06T17:50:02Z'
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
- [ ] #1 CI plans and applies against the Hetzner cluster with no kubeconfig among its secrets
- [ ] #2 Argo CD on the Hetzner cluster syncs lume-root and argo-cd from main, lume-api's sync stops only at its database grant hook until LUME-91, and no load balancer exists in the Hetzner project
- [ ] #3 Traefik, its Service and the origin certificate are gone from the repo and from Terraform
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Terraform's Kubernetes side and Argo CD move to the Oracle cluster from LUME-89. Traefik, its Service, the origin certificate and lume-api's Ingress go, because cloudflared will route straight to Services (LUME-92).

- `terraform/kubernetes.tf`: the provider takes the host and CA from `oci_containerengine_cluster.lume` (its public endpoint and the cluster's kubeconfig, read with `oci_containerengine_cluster_kube_config`), and its token from an `exec` block running `oci ce cluster generate-token --cluster-id <id> --region eu-frankfurt-1`. The CLI gets the tenancy, user, fingerprint and region as `OCI_CLI_*` env vars, and the key from a file, so there's no config file and no kubeconfig.
- `.github/workflows/terraform.yml`: both jobs install a pinned `oci-cli` and write `OCI_PRIVATE_KEY` to a file in `$RUNNER_TEMP` (mode 600), named by `OCI_CLI_KEY_FILE`.
- Removed: the `traefik` namespace, `kubernetes_service_v1.traefik`, `kubernetes_secret_v1.origin_cert`, `cloudflare_origin_ca_certificate.lume`, the `tls_private_key`/`tls_cert_request` for it, `data.cloudflare_ip_ranges`, and the `tls` provider if nothing else uses it. The `api` record keeps pointing at DigitalOcean's load balancer until LUME-92. Terraform's copies on DigitalOcean's cluster are left behind and go with it in LUME-94.
- Removed: `apps/templates/traefik.yaml`, `environments/production/traefik/`, Traefik in `apps/values.yaml`, the Traefik step in the `charts` workflow, and `charts/lume-api/templates/ingress.yaml` (agreed: the API is down from this task's fast-forward until the tunnel, since DigitalOcean's Argo CD also prunes the Ingress).
- The secrets Terraform writes still name DigitalOcean's database until LUME-91, so lume-api on Oracle syncs but can't start before then.
- `docs/README.md`: the layout, the platform pieces, the Secrets and namespaces tables, Credentials (`OCI_PRIVATE_KEY` gives the cluster's token; no kubeconfig), the zone (no origin certificate yet), lume-api's Ingress, and the one-time step: get a kubeconfig for the Oracle cluster with your own API key (`oci ce cluster create-kubeconfig`) and run `bootstrap/apply.sh`. `docs/conventions.md`: drop `tls` from the providers if it goes.
<!-- SECTION:PLAN:END -->
