---
id: LUME-9
title: Terraform's root and CI
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T04:04:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-1
  - LUME-4
type: chore
project: lume-infra
ordinal: 9000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-infra docs/README.md, docs/conventions.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Terraform's state is in the R2 bucket `lume-terraform-state` through the S3 backend, with `use_lockfile`
- [ ] #2 A PR runs fmt, validate, the SOPS check and plan, posting the plan as a comment; every push to main or to an integration branch applies it, whoever pushed, as docs/conventions.md CI says
- [ ] #3 commitlint in a commit-msg hook in `.githooks/`, a PR template with "Plan", "Implementation notes" and "Docs to update", Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`, task status through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
