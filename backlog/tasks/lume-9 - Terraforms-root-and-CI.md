---
id: LUME-9
title: Terraform's root and CI
status: Done
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T10:44:00Z'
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
- [x] #1 Terraform's state is in the R2 bucket `lume-terraform-state` through the S3 backend, with `use_lockfile`
- [x] #2 A PR runs fmt, validate, the SOPS check and plan, posting the plan as a comment; only a push to `main` applies it, whoever pushed, as docs/conventions.md CI says
- [x] #3 commitlint in a commit-msg hook in `.githooks/`, a PR template with "Plan", "Implementation notes" and "Docs to update", Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`, task status through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From docs/README.md (Terraform's state, Credentials) and docs/conventions.md (Rules, CI), and the setup LUME-5 copied into lume-designs:

1. `.github/workflows/report-task-status.yml`, first, so this pull request's own opening reports `started`.
2. commitlint (`commitlint.config.mjs`, `.githooks/commit-msg`, `.github/workflows/commitlint.yml`), the PR template, `renovate.json` and its `renovate-config-validator --strict` workflow: unchanged copies of `lume-designs`'. The README gets the Setup line for `core.hooksPath`.
3. `terraform/`, the root module: `versions.tf` with `required_version` on the current 1.x (1.17) and the S3 backend for the R2 bucket `lume-terraform-state` (the account's R2 endpoint, `region = "auto"`, the AWS-only checks skipped, `use_path_style`, `use_lockfile = true`). The backend reads `R2_ACCESS_KEY_ID` and `R2_SECRET_ACCESS_KEY` as `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY`. No provider and no resource yet: each later task adds the provider it needs, with its version pinned in `.terraform.lock.hcl`, and its token in the workflow.
4. `scripts/check-sops.sh`: every `secrets.sops.yaml` has SOPS metadata (`sops.mac`) and no value outside `sops` that isn't `ENC[...]`.
5. `.github/workflows/terraform.yml`:
   - On every pull request: `terraform fmt -check -recursive`, `init`, `validate`, the SOPS check, then `plan` against production's state, posted by `lume-bot` as one comment that each run updates.
   - On a push to `main` only: `terraform apply -auto-approve`, whoever pushed. Applies never run at the same time (a concurrency group), and the lock file guards the state.
6. Checks: this pull request's own run shows the plan comment (no changes) and the lock file working against R2. Apply can't run until this reaches `main`, so the pull request describes the check to run then.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The integration branch `foundation/sign-in` is created here from `main`, as this milestone's first task in the repo.
- `lume-terraform-state` is in R2's EU jurisdiction, so the backend's endpoint is `https://<account>.eu.r2.cloudflarestorage.com`; the default address answers `AccessDenied`. The README's "Terraform's state" says so. The Cloudflare account ID is committed in `terraform/versions.tf` (agreed: not a secret, and a local `terraform init` needs nothing more).
- The first R2 keys in the repo's secrets were refused (401); they were replaced with a new token's Access Key ID and Secret Access Key.
- R2 takes S3's lock file: the plan's output ends with "Releasing state lock".
- The workflow passes only the R2 keys. Each task that adds a provider adds its token (README, Credentials) to the workflow's `env`, and the provider's pin to `.terraform.lock.hcl`, which doesn't exist until then.
- The plan comment is found by a marker (``) and edited in place; a rerun of the job left one comment.
- `scripts/check-sops.sh` reads YAML with `yq`, which the Ubuntu runner has. With no arguments it checks every `secrets.sops.yaml` git knows of; there are none yet, so it passes with 0 files. It was tried locally on an encrypted file (passes) and on files with no metadata, a plain string, a plain number and a plain list item (each fails); it has no test in the repo.
- Copied unchanged from `lume-designs`' `foundation/sign-in`: `commitlint.config.mjs` (its comment then dropped here and in the other copies, `LUME-0` commits in `lume-backlog` and `lume-designs`), `.githooks/commit-msg`, `commitlint.yml`, `renovate-config.yml`, `renovate.json`, `pull_request_template.md`, `report-task-status.yml`, and the README's Setup line.
- Before this task, production was made `main` only (`LUME-0: make main the only branch production follows`, on `main` here and in `lume-backlog`), so apply runs only on a push to `main`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/1
<!-- SECTION:FINAL_SUMMARY:END -->
