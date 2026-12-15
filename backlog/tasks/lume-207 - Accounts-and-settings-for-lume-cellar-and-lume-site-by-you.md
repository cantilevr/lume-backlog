---
id: LUME-207
title: Accounts and settings for lume-cellar and lume-site, by you
status: To Do
assignee: []
created_date: '2026-12-15T00:43:20Z'
labels:
  - cellar
  - site
milestone: m-3
dependencies: []
type: chore
project: lume-infra
ordinal: 165000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Manual steps the rest of the milestone needs, done by you in the providers' and GitHub's own pages. The land workflow picks lume-site up by itself, since it lists the org's `lume-*` repos.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Cloudflare's CI token, the one lume-infra's Terraform uses, can write cache rules, redirect rules and Email Routing
- [ ] #2 Cloudflare Pages' GitHub app is installed on lume-site
- [ ] #3 lume-cellar and lume-site each hold the secrets `LUME_BOT_CLIENT_ID`, `LUME_BOT_PRIVATE_KEY` and `PACKAGES_READ_TOKEN`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
