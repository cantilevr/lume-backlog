---
id: LUME-94
title: DigitalOcean removed
status: In Progress
assignee: []
created_date: '2026-12-05T02:07:07Z'
updated_date: '2026-12-07T00:44:00Z'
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
- [ ] #1 No DigitalOcean resource or provider is left in Terraform, and the plan destroys only DigitalOcean's cluster, database, its users and firewall, and the load balancer
- [ ] #2 CI no longer reads DIGITALOCEAN_TOKEN
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
DigitalOcean goes in two pull requests under this task (agreed in chat on 2026-12-07): Terraform can only destroy DigitalOcean's resources while it still has the provider and `DIGITALOCEAN_TOKEN`.

1. **This pull request:** deletes `terraform/digitalocean.tf`. Merging it into `foundation/sign-in` changes nothing; your fast-forward of `main` is the go-ahead, and its apply destroys DigitalOcean's cluster (with its Argo CD and everything in it), its managed database with its database, users and firewall, and the load balancer. The provider stays, with nothing to manage. The docs stop describing DigitalOcean as running.
2. **A second pull request, after that apply:** removes the `digitalocean` provider from `versions.tf` and the lock file, and `DIGITALOCEAN_TOKEN` from `terraform.yml`, and from the docs (Providers, the CI secrets table). Its plan must show no change. Then you delete the `DIGITALOCEAN_TOKEN` secret and close the DigitalOcean account.
<!-- SECTION:PLAN:END -->
