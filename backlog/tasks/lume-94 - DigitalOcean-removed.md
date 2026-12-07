---
id: LUME-94
title: DigitalOcean removed
status: Done
assignee: []
created_date: '2026-12-05T02:07:07Z'
updated_date: '2026-12-07T00:51:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-92
  - LUME-93
type: chore
project: lume-infra
ordinal: 76700
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. Once the API runs on Hetzner, DigitalOcean goes. Merging this task's pull request into foundation/sign-in changes nothing; the user's fast-forward of main destroys DigitalOcean's cluster, database and load balancer, and that fast-forward is their go-ahead. Afterwards the user closes the DigitalOcean account and deletes DIGITALOCEAN_TOKEN.

Its pull request's Docs to update: doc-5 System overview (cluster, database, ingress, infrastructure as code, monitoring, and the Database getting full or busy alert), doc-43 Target architecture (the Postgres container), and doc-20 Legal and compliance (DigitalOcean replaced by Hetzner, Germany), with an open question for the user: does Hetzner's data processing agreement, accepted in its console, need recording?

Built from: lume-infra docs/README.md; doc-5 System overview, which this move makes stale (Docs to update)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 No DigitalOcean resource or provider is left in Terraform, and the plan destroys only DigitalOcean's cluster, database, its users and firewall, and the load balancer
- [x] #2 CI no longer reads DIGITALOCEAN_TOKEN
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
DigitalOcean goes in two pull requests under this task (agreed in chat on 2026-12-07): Terraform can only destroy DigitalOcean's resources while it still has the provider and `DIGITALOCEAN_TOKEN`.

1. **This pull request:** deletes `terraform/digitalocean.tf`. Merging it into `foundation/sign-in` changes nothing; your fast-forward of `main` is the go-ahead, and its apply destroys DigitalOcean's cluster (with its Argo CD and everything in it), its managed database with its database, users and firewall, and the load balancer. The provider stays, with nothing to manage. The docs stop describing DigitalOcean as running.
2. **A second pull request, after that apply:** removes the `digitalocean` provider from `versions.tf` and the lock file, and `DIGITALOCEAN_TOKEN` from `terraform.yml`, and from the docs (Providers, the CI secrets table). Its plan must show no change. Then you delete the `DIGITALOCEAN_TOKEN` secret and close the DigitalOcean account.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Before the fast-forward, you delete the `traefik` namespace on DigitalOcean's cluster** (with your DigitalOcean kubeconfig: `kubectl delete namespace traefik`). Its LoadBalancer Service, which Terraform stopped managing in LUME-90 and Argo CD never did, is still there, and DigitalOcean's cloud controller would make a new load balancer if it re-synced it between Terraform deleting `lume-lb` and the cluster going. The cluster is deleted without its associated resources, so that one would stay and keep costing.
- The plan's one change, `cloudflare_r2_bucket_lifecycle.files`, is the known drift (Cloudflare returns its two rules in the other order); every apply has it.
- **After the apply,** DigitalOcean's console shows no Kubernetes cluster, database, load balancer or volume; then the account can close.

- **Before the fast-forward, you delete Traefik's Service on DigitalOcean's cluster** (`kubectl -n traefik delete service traefik`, with DigitalOcean's kubeconfig). LUME-90 only dropped it from Terraform's state, so it still exists, a `LoadBalancer` DigitalOcean's cloud controller manages. If it is still there when Terraform deletes the load balancer, the controller can create a new one before the cluster goes, and the cluster is deleted without its associated resources, so that one would stay and keep costing money.
- **After the apply, you check DigitalOcean's console** (or `doctl`): no Kubernetes cluster, database, load balancer or volume left. DigitalOcean won't close an account that still has resources. No volumes are expected: DigitalOcean's `lume-db` asked for `local-path`, so its claim never bound.
- The plan also changes `cloudflare_r2_bucket_lifecycle.files`: the known drift where Cloudflare returns its two rules in another order (DRAFT-8's neighbour, in every plan since #23); harmless.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/26
<!-- SECTION:FINAL_SUMMARY:END -->
