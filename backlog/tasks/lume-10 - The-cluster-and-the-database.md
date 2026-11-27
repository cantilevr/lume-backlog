---
id: LUME-10
title: The cluster and the database
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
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
- [ ] #1 A DigitalOcean Kubernetes cluster in Frankfurt with one 4 GB node, created by your first `terraform apply` from your machine, from this task's branch before it merges (One-time steps 3)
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
