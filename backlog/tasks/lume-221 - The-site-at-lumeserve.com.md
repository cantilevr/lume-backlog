---
id: LUME-221
title: The site at lumeserve.com
status: To Do
assignee: []
created_date: '2026-12-15T00:43:57Z'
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
- [ ] #1 A Cloudflare Pages project in Terraform builds lume-site and serves it at `https://lumeserve.com`
- [ ] #2 `www.lumeserve.com` redirects 301 to the same path on `lumeserve.com`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
