---
id: LUME-10
title: The cluster and the database
status: In Progress
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T10:48:00Z'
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
- [ ] #1 A DigitalOcean Kubernetes cluster in Frankfurt with one 4 GB node
- [ ] #2 A managed Postgres with one node, the `lume` database and the users `lume_owner` and `lume_app`, accepting connections only from the cluster
- [ ] #3 Terraform creates the `lume`, `traefik` and `monitoring` namespaces, and writes each user's credentials, and `doadmin`'s for the grant Job, into Kubernetes Secrets
- [ ] #4 A plan after the apply shows no changes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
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
