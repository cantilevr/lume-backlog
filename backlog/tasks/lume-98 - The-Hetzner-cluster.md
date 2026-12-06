---
id: LUME-98
title: The Hetzner cluster
status: Done
assignee: []
created_date: '2026-12-06T16:50:24Z'
updated_date: '2026-12-06T17:36:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-97
type: chore
project: lume-infra
ordinal: 76250
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. The server lume moves to, created next to DigitalOcean's, so nothing running changes yet.

Decided with the user on 2026-12-06: Oracle Cloud is dropped, because its Pay As You Go upgrade declined every card and a Free Tier tenancy allows no OKE cluster, NAT or service gateway (LUME-89's apply failed on those limits). While lume is in development it runs on one Hetzner Cloud CAX21 server (4 Arm vCPUs, 8 GB, 80 GB disk, about 11 euros a month) with k3s, instead of DigitalOcean (about $50 a month). Terraform uses the hcloud provider with the lume-infra secret HCLOUD_TOKEN, a read/write token of the Hetzner project `lume`, which the user makes by hand.

Agreed design: one CAX21 in fsn1, or nbg1 if fsn1 has no Arm capacity; Ubuntu 24.04; no Hetzner backups (the cluster is rebuilt from git and the data comes back from the R2 backups, LUME-93). A Hetzner firewall lets in only TCP 6443, the Kubernetes API, which CI reaches from GitHub's runners; SSH stays closed, though the user's public key is on the server, so opening 22 is a pull request. cloud-init installs k3s from its install script at a pinned release tag, with Traefik and servicelb disabled and local-path storage kept for Postgres; Terraform ignores later changes to the user data, so it never replaces the server. Terraform generates k3s's certificate authorities with the tls provider and hands them to k3s through cloud-init, and keeps an admin client certificate signed by them in its state, so CI reaches the cluster with no kubeconfig among its secrets; the authorities' keys are therefore readable by whoever holds HCLOUD_TOKEN. With Oracle's resources gone (LUME-97), the oci provider, its variable and CI's OCI_PRIVATE_KEY are removed here; the user then deletes the secret and closes the Oracle account. k3s upgrades (system-upgrade-controller with a pinned Plan) are a later draft; until then the version stays pinned.

Built from: lume-infra docs/README.md; doc-5 System overview, which this move makes stale (Docs to update)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 One Ready arm64 k3s node runs on a CAX21, without Traefik or servicelb
- [x] #2 From the internet only TCP 6443 reaches the server, and it refuses a client without a certificate Terraform made
- [x] #3 The plan changes no DigitalOcean resource
- [x] #4 Terraform has no Oracle provider, and CI no longer reads OCI_PRIVATE_KEY
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
A new `terraform/hetzner.tf`, next to DigitalOcean's resources, which stay untouched; and Oracle's provider goes, now that LUME-97 destroyed its resources.

- The `hetznercloud/hcloud` provider (~> 1.71), reading `HCLOUD_TOKEN` from CI's env.
- `hcloud_ssh_key` `lume-admin`: your public key, so Hetzner emails no root password; port 22 stays closed.
- `hcloud_firewall` `lume-firewall`: inbound only TCP 6443 from anywhere (IPv4 and IPv6); outbound unrestricted (Hetzner's default when no outbound rule is set).
- `hcloud_server` `lume-server`: `cax21`, `ubuntu-24.04`, `fsn1`, public IPv4 and IPv6, the firewall and the SSH key, delete and rebuild protection on, no Hetzner backups. `user_data`, `image` and `ssh_keys` are ignored after creation, so nothing replaces the server.
- k3s's certificate authorities, made by the `tls` provider: the five CAs k3s requires (`server-ca`, `client-ca`, `request-header-ca`, `etcd/peer-ca`, `etcd/server-ca`, ECDSA P-256, self-signed, 10 years) and `service.key` (RSA 2048). k3s's docs require all of them in `/var/lib/rancher/k3s/server/tls/` before its first start, or it generates its own.
- The CAs and `service.key` have `prevent_destroy`: a replaced one would never reach the server, whose user data is ignored, and Terraform would lock itself out.
- cloud-init writes them there (certificates 0644, keys 0600), installs `nftables` and enables `lume-metadata-block`, a unit loading an nftables table that drops forwarded traffic to `169.254.169.254`, so no pod can read the user data and its keys from Hetzner's metadata service. Then, stopping at the first failure, it downloads k3s's install script from its tag, `v1.37.3+k3s1` (the stable channel today), retrying, and runs it as `server --disable traefik --disable servicelb`. local-path storage and metrics-server stay.
- An admin client certificate, ECDSA, `O=system:masters`, signed by `client-ca`, valid 5 years and renewed by the first apply on `main` in its last year; with `server-ca`, it is what the Kubernetes provider will use (LUME-90). A sensitive output, `kubeconfig`, builds a kubeconfig from them for you to run `kubectl` and, in LUME-90, `bootstrap/apply.sh`.
- Oracle: `oracle.tf`, the `oci` provider and its lock entry, the `oci_private_key` variable and `TF_VAR_oci_private_key` in CI go. After this reaches `main`, you delete `OCI_PRIVATE_KEY` and close the Oracle account.
- `docs/README.md`: Layout, Credentials (`HCLOUD_TOKEN`, no `OCI_PRIVATE_KEY`), One-time steps (the Hetzner project and token), the flowchart, and a Hetzner section replacing Oracle's. `docs/conventions.md`: Providers.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- From the fresh review, agreed with you: Hetzner's metadata service serves the user data, CA keys included, at `169.254.169.254` for the server's life, and pods could reach it; the nftables block closes that (you chose it over a NetworkPolicy per namespace). The admin certificate is valid 5 years, renewed in its last year, rather than a year with a scheduled apply, since CI applies only on pushes to `main`.
- Also from the review: the CAs got `prevent_destroy`; the install stops at the first failure and retries its download, since `curl | sh` without `pipefail` would have failed silently at first boot, with no way to re-run it.
- Delete and rebuild protection are on, so neither a Terraform change nor the console removes the server without turning them off first.
- The lock file only adds hcloud 1.71.0 and drops oci; no other provider moved.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/21
<!-- SECTION:FINAL_SUMMARY:END -->
