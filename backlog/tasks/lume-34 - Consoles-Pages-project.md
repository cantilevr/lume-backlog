---
id: LUME-34
title: Console's Pages project
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T23:06:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-11
  - LUME-14
  - LUME-15
  - LUME-32
type: chore
project: lume-infra
ordinal: 34000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-console docs/conventions.md Deploys; lume-infra docs/README.md (Files)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A Cloudflare Pages project in Terraform builds lume-console with `main` as its production branch, served at app.lumeserve.com
- [x] #2 Its build gets VITE_API_URL=https://api.lumeserve.com, Console's Sentry DSN, UPLOAD_ORIGIN (R2's S3 address, a Terraform output), FILES_ORIGIN=https://files.lumeserve.com, the environment `production`, and a read:packages token
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- In `terraform/cloudflare.tf`, add a `cloudflare_pages_project` `lume-console`, built from GitHub `cantilevr/lume-console`, with `main` as its production branch, `pnpm run build` into `dist`, build image v3 and `NODE_VERSION=24`.
- Production build variables: `VITE_API_URL=https://api.lumeserve.com`, `VITE_SENTRY_DSN` from `sentry_key.console`, `UPLOAD_ORIGIN` (R2's S3 address, the value of the output `r2_endpoint`), `FILES_ORIGIN=https://files.lumeserve.com`, `VITE_SENTRY_ENVIRONMENT=production`, and `NODE_AUTH_TOKEN`, the `read:packages` token, as a secret. Sentry's release is Pages' own `CF_PAGES_COMMIT_SHA`.
- Preview builds get the same variables except the Sentry DSN, with `VITE_SENTRY_ENVIRONMENT=preview`.
- The token comes from a new sensitive variable `packages_read_token`, which the `terraform` workflow sets from the `PACKAGES_READ_TOKEN` secret.
- `app.lumeserve.com`: a `cloudflare_pages_domain` and a proxied CNAME to the project's `pages.dev` address.
- README: a Console section, the new variable, and a one-time step: install Cloudflare's GitHub app on `cantilevr` with access to `lume-console`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: production branch is `main` (the AC and doc-6), not the integration branch that lume-console's Deploys table names; variable names `VITE_SENTRY_ENVIRONMENT` and `NODE_AUTH_TOKEN`; previews get everything but the Sentry DSN, with environment `preview`.
- `r2_endpoint` became a local, so the output and `UPLOAD_ORIGIN` share one value.
- The CNAME targets the project's `subdomain` attribute instead of a typed `lume-console.pages.dev`, since Cloudflare adds a suffix when that name is taken.
- Terraform can't connect Pages to GitHub: Cloudflare's GitHub app must be installed on `cantilevr` with access to `lume-console` before this applies, or creating the project fails. Added as one-time step 6.
- Console's `.npmrc` names only the registry. Its Pages build can install `@cantilevr` packages only once it also reads the token: `//npm.pkg.github.com/:_authToken=${NODE_AUTH_TOKEN}`. That is a `lume-console` change, not made here.
- The plan also shows an in-place change to `cloudflare_r2_bucket_lifecycle.files`, which swaps the two rules' order. This task didn't cause it: the empty first commit's plan shows it too. It looks like R2 returns the rules in a different order than the config lists them.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/16
<!-- SECTION:FINAL_SUMMARY:END -->
