---
id: LUME-9
title: Terraform's root and CI
status: In Progress
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T10:17:00Z'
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
- [ ] #2 A PR runs fmt, validate, the SOPS check and plan, posting the plan as a comment; only a push to `main` applies it, whoever pushed, as docs/conventions.md CI says
- [ ] #3 commitlint in a commit-msg hook in `.githooks/`, a PR template with "Plan", "Implementation notes" and "Docs to update", Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`, task status through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From docs/README.md (Terraform's state, Credentials) and docs/conventions.md (Rules, CI), and the setup LUME-5 copied into lume-designs:

1. `.github/workflows/report-task-status.yml`, first, so this pull request's own opening reports `started`.
2. commitlint (`commitlint.config.mjs`, `.githooks/commit-msg`, `.github/workflows/commitlint.yml`), the PR template, `renovate.json` and its `renovate-config-validator --strict` workflow: unchanged copies of `lume-designs`'. The README gets the Setup line for `core.hooksPath`.
3. `terraform/`, the root module: `versions.tf` with `required_version` on the current 1.x (1.17) and the S3 backend for the R2 bucket `lume-terraform-state` (the account's R2 endpoint, `region = "auto"`, the AWS-only checks skipped, `use_path_style`, `use_lockfile = true`). The backend reads `R2_ACCESS_KEY_ID` and `R2_SECRET_ACCESS_KEY` as `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY`. No provider and no resource yet: each later task adds the provider it needs, with its version pinned in `.terraform.lock.hcl`, and its token in the workflow.
4. `scripts/check-sops.sh`: every `secrets.sops.yaml` has SOPS metadata (`sops.mac`) and no value outside `sops` that isn't `ENC[...]`. A small test runs it against good and bad fixtures.
5. `.github/workflows/terraform.yml`:
   - On every pull request: `terraform fmt -check -recursive`, `init`, `validate`, the SOPS check and its test, then `plan` against production's state, posted by `lume-bot` as one comment that each push updates.
   - On a push to `main` only: `terraform apply -auto-approve`, whoever pushed. Applies never run at the same time (a concurrency group), and the lock file guards the state.
6. Checks: this pull request's own run shows the plan comment (no changes) and the lock file working against R2. Apply can't run until this reaches `main`, so the pull request describes the check to run then.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The integration branch `foundation/sign-in` is created here from `main`, as this milestone's first task in the repo.
<!-- SECTION:NOTES:END -->
