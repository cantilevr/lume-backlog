---
id: LUME-207
title: Accounts and settings for lume-cellar and lume-site, by you
status: Done
assignee: []
created_date: '2026-12-15T00:43:20Z'
updated_date: '2026-12-15T13:33:12Z'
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
- [x] #1 Cloudflare's CI token, the one lume-infra's Terraform uses, can write cache rules, redirect rules and Email Routing
- [x] #2 Cloudflare Pages' GitHub app is installed on lume-site
- [x] #3 lume-cellar and lume-site each hold the secrets `LUME_BOT_CLIENT_ID`, `LUME_BOT_PRIVATE_KEY` and `PACKAGES_READ_TOKEN`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Done by the user, 2026-12-15. Checked: lume-cellar and lume-site each hold LUME_BOT_CLIENT_ID, LUME_BOT_PRIVATE_KEY and PACKAGES_READ_TOKEN. Reported by the user, not checked (the token can't be read, and the app's repository list needs a GitHub sign-in): Cloudflare's CI token gained Cache Rules, Single Redirect and Email Routing Rules edit on lumeserve.com and Email Routing Addresses edit on the account; Cloudflare Pages' GitHub app has lume-site. Both show for real in LUME-221 and LUME-238's Terraform applies.
<!-- SECTION:FINAL_SUMMARY:END -->
