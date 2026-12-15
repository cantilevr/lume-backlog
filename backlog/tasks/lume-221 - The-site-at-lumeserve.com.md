---
id: LUME-221
title: The site at lumeserve.com
status: Done
assignee: []
created_date: '2026-12-15T00:43:57Z'
updated_date: '2026-12-15T15:05:00Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-220
type: chore
project: lume-infra
ordinal: 179000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `docs/conventions.md` (Deploys: the Pages project `lume-site`, `www` redirecting with 301) and lume-infra's Console Pages project as the model. The Pages build gets `pnpm_config__auth` from `packages_read_token`, as Console's does (LUME-83).

Docs to update: doc-5, the Deployables table and diagram, Addresses, Edge (`lumeserve.com`, `www`) and the site's hosting.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A Cloudflare Pages project in Terraform builds lume-site and serves it at `https://lumeserve.com`
- [x] #2 `www.lumeserve.com` redirects 301 to the same path on `lumeserve.com`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From lume-site `docs/conventions.md` (Deploys), with Console's Pages project in `terraform/cloudflare.tf` as the model.

- `cloudflare_pages_project.site`, `lume-site`, from `cantilevr/lume-site` through Cloudflare's GitHub app, production branch `main`, previews for every branch and pull request, PR comments on. Build: `pnpm run build` into `dist`, root `""` (so `functions/` is picked up), build image v3.
- Build variables, the same in production and preview: `NODE_VERSION` `24`, and `pnpm_config__auth` as a secret from `packages_read_token`, built the same way as Console's (shared in one local rather than written twice). No Sentry variables: the site has none.
- `lumeserve.com` as the project's custom domain (`cloudflare_pages_domain`), with a proxied CNAME at the apex to the project's `pages.dev` address (Cloudflare flattens it).
- `www.lumeserve.com`: a proxied CNAME to `lumeserve.com`, and a `cloudflare_ruleset` in the zone's `http_request_dynamic_redirect` phase, `lume-redirects`: host `www.lumeserve.com` → `concat("https://lumeserve.com", http.request.uri.path)`, 301, query string kept. Agreed with the user: the CNAME to the apex, and keeping the query string.
- lume-infra's README: a "Site" section next to "Console", the zone's SSL row naming the site, the Layout/one-time steps where Pages' GitHub app is mentioned, and the token's permissions in Credentials (Single Redirect, given in LUME-207).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Before this task the apex and `www` had no DNS records, so neither new record replaces one.
- Console's `pnpm_config__auth` moved into `local.pnpm_auth`, which both projects use; the plan shows no change to `lume-console`'s project.
- The plan also updates `cloudflare_r2_bucket_lifecycle.files` in place: LUME-114's known rule-order drift, not this task.
- Cloudflare allows one zone ruleset per phase: if a redirect rule was ever made for the zone in the dashboard, creating `lume-redirects` fails at apply. The plan can't show it; none is known.
- The README's token row names only the permission this task uses (Single Redirect); the others LUME-207 gave are documented by the tasks that use them.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/39
<!-- SECTION:FINAL_SUMMARY:END -->
