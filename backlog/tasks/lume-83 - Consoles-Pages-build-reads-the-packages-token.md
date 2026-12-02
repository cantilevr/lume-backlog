---
id: LUME-83
title: Console's Pages build reads the packages token
status: To Do
assignee: []
created_date: '2026-12-01T23:42:31Z'
updated_date: '2026-12-02T01:12:31Z'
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
- [ ] #1 A Pages build of lume-console, production or preview, installs @cantilevr packages from GitHub Packages and succeeds
- [ ] #2 The token is in Pages only as a secret variable, never in plain text or in the repo
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
