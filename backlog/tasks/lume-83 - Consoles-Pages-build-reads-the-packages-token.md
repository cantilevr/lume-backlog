---
id: LUME-83
title: Console's Pages build reads the packages token
status: Done
assignee: []
created_date: '2026-12-01T23:42:31Z'
updated_date: '2026-12-02T01:20:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-34
type: chore
project: lume-infra
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Cloudflare Pages' build of lume-console can't install `@cantilevr/lume-tokens` from GitHub Packages: pnpm 12 ignores environment variables in a repo's `.npmrc` credentials ("environment variables are not expanded in repository-controlled registry credentials"), so the `NODE_AUTH_TOKEN` that LUME-34 gives the build never reaches the install. Found in LUME-35.

Terraform writes the token itself (`var.packages_read_token`) into a `secret_text` variable `pnpm_config__auth` on `cloudflare_pages_project.console`, for production and preview, in the form pnpm 12 reads registry auth from the environment (pnpm's docs; the draft's shape was `{"https://npm.pkg.github.com":{"@cantilevr":{"authToken":"<token>"}}}`). `NODE_AUTH_TOKEN`, read by nothing once this lands, is removed.

Terraform applies only from lume-infra's `main` (doc-6, Until staging exists), so criterion #1 is checked after `main` is fast-forwarded: the Pages deployment log of lume-console's `main`. Until then, app.lumeserve.com serves nothing and Slice 0 can't close.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A Pages build of lume-console, production or preview, installs @cantilevr packages from GitHub Packages and succeeds
- [x] #2 The token is in Pages only as a secret variable, never in plain text or in the repo
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- In `terraform/cloudflare.tf`, `local.console_env_vars` (production and preview): replace `NODE_AUTH_TOKEN` with `pnpm_config__auth`, a `secret_text` whose value is `jsonencode({ "https://npm.pkg.github.com" = { "@cantilevr" = { authToken = var.packages_read_token } } })`. Terraform writes the token itself, so nothing depends on pnpm expanding `${...}`.
- `docs/README.md`, the Pages build variables table: the row follows.
- `terraform fmt` and `validate` locally; CI's plan shows the change.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- pnpm reads `_auth` only from the environment or global config (since 11.10), as `pnpm_config__auth`; its entries also route `@cantilevr/*` to that registry. Console pins pnpm 12.23.0.
- A `${...}` inside `_auth` wasn't expanded in some releases (pnpm#12828); Terraform writing the literal token avoids depending on that fix.
- `@cantilevr:registry=` in Console's `.npmrc` is a literal URL, so pnpm still honours it; Console needs no change.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/17
<!-- SECTION:FINAL_SUMMARY:END -->
