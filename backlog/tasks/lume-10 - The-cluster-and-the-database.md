---
id: LUME-10
title: The cluster and the database
status: Done
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T10:57:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-9
type: chore
project: lume-infra
ordinal: 10000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-infra docs/README.md (The database, Secrets, One-time steps); lume-api docs/patterns/tenancy.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A DigitalOcean Kubernetes cluster in Frankfurt with one 4 GB node
- [x] #2 A managed Postgres with one node, the `lume` database and the users `lume_owner` and `lume_app`, accepting connections only from the cluster
- [x] #3 Terraform creates the `lume`, `traefik` and `monitoring` namespaces, and writes each user's credentials, and `doadmin`'s for the grant Job, into Kubernetes Secrets
- [x] #4 A plan after the apply shows no changes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From docs/README.md (Layout, Secrets, The database, lume-api's configuration), lume-api's `docs/configuration.md` and `patterns/tenancy.md`, and doc-5 (Cluster, Database). Agreed: Postgres 18, `db-s-1vcpu-1gb`, Kubernetes pinned to its minor.

1. `terraform/versions.tf` requires the DigitalOcean (`~> 2.109`) and Kubernetes (`~> 3.5`) providers; `.terraform.lock.hcl` pins them, for `linux_amd64` (CI) and `darwin_arm64`.
2. `terraform/digitalocean.tf`:
   - `lume-cluster`, in `fra1`: Kubernetes from the newest `1.37.` release, one `s-2vcpu-4gb` node in the pool `lume-pool`, patch releases applied by DigitalOcean (`auto_upgrade`, `surge_upgrade`).
   - `lume-db`: Postgres 18, one `db-s-1vcpu-1gb` node in `fra1`, in the cluster's VPC; the database `lume`, the users `lume_owner` and `lume_app` (their passwords made by DigitalOcean), and a firewall that lets in only the cluster.
3. `terraform/kubernetes.tf`: the provider configured from the cluster's own endpoint, token and CA (CI holds no kubeconfig); the namespaces `lume`, `traefik` and `monitoring`; in `lume`:
   - `lume-api-terraform`, with `SPRING_DATASOURCE_USERNAME`, `SPRING_DATASOURCE_PASSWORD` (`lume_app`), `SPRING_FLYWAY_USER` and `SPRING_FLYWAY_PASSWORD` (`lume_owner`): the settings' environment names, so the chart passes the Secret whole. LUME-14 and LUME-15 add the Sentry DSN and the R2 keys to it.
   - `lume-db-admin`, `doadmin`'s connection as libpq's variables (`PGHOST`, the private host, `PGPORT`, `PGDATABASE=lume`, `PGUSER`, `PGPASSWORD`, `PGSSLMODE=require`), so the grant Job runs `psql` with nothing else.
4. The workflow passes `DIGITALOCEAN_TOKEN`.
5. The README's "The database" gets the version and size.
6. Checks: this pull request's plan shows everything to create. The rest is checked in production once `foundation/sign-in` reaches `main`; the commands are in the acceptance criteria below.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed in the session: Postgres 18 (DigitalOcean's default and newest; lume-api's Testcontainers follows it), `db-s-1vcpu-1gb`, and Kubernetes pinned to its minor. The newest minor is 1.37 (1.37.2-do.0, 13 November 2026), so the prefix is `1.37.`.
- The cluster ignores changes to `version`: DigitalOcean's patch upgrades would otherwise show as a change in every plan. A minor upgrade is a pull request that changes the prefix, and is applied with `doctl` or the console's upgrade, since `version` is ignored. This is a choice to agree on review.
- The Kubernetes provider is configured from the cluster resource. The plan shows it can plan the namespaces and Secrets while the cluster doesn't exist yet, so one apply creates everything, as the dropped one-time step 3 assumed.
- The database sits in the cluster's VPC (`private_network_uuid`), and `lume-db-admin`'s `PGHOST` is its private host.
- The passwords and the Secrets' data show only as `(sensitive value)` in the plan comment.
- The lock file pins DigitalOcean 2.109.0 and Kubernetes 3.5.0 for `linux_amd64` and `darwin_arm64`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/2
<!-- SECTION:FINAL_SUMMARY:END -->
