---
id: DRAFT-3
title: Console's Pages build reads the packages token
status: Draft
assignee: []
created_date: '2026-12-01T23:42:31Z'
labels: []
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Cloudflare Pages' build of lume-console can't install `@cantilevr/lume-tokens` from GitHub Packages. pnpm 12 ignores environment variables in a repo's `.npmrc` credentials ("environment variables are not expanded in repository-controlled registry credentials"), so the `NODE_AUTH_TOKEN` that LUME-34 gives the build never reaches the install. pnpm's supported way is an environment variable on the Pages project, such as `pnpm_config__auth` = `{"https://npm.pkg.github.com":{"@cantilevr":{"authToken":"${NODE_AUTH_TOKEN}"}}}`, in lume-infra's `cloudflare_pages_project.console`, for production and preview. Found in LUME-35. Until it's fixed, fast-forwarding lume-console's `main` deploys nothing to app.lumeserve.com, and LUME-35's production checks can't run.
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
