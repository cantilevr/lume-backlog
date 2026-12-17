---
id: LUME-268
title: Cloudflare Pages builds on Node 26
status: To Do
assignee: []
created_date: '2026-12-15T14:48:27Z'
updated_date: '2026-12-17T16:43:03Z'
labels: []
dependencies: []
type: chore
project: lume-infra
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/node-26

Node 26 entered LTS in October 2026 and is supported until April 2029, while Node 24 is in maintenance. Every repo names Node 24, yet the `">=24"` ranges let setup-node pick the newest Node, so CI already runs Node 26 while Cloudflare Pages builds on Node 24 (lume-infra's `NODE_VERSION`) and lume-cellar's image runs `node:24-slim`: a change that needs one or the other passes CI unnoticed. LUME-209 pinned lume-cellar to `24.x` for that reason; every repo now moves to Node 26 together, pinned the same way.

The first of the move: Console's and the site's Pages projects build with `NODE_VERSION`; their own tasks depend on this one, and their `">=24"` already accepts Node 26, so it goes first. Cloudflare lists Node as any version through `NODE_VERSION`, without naming 26, so the build log is the check.

Not part of Cellar: Shared catalogue.

Built from lume-infra `terraform/cloudflare.tf` (`console_env_vars`, `site_env_vars`) and `docs/README.md`.

Docs to update: none; lume-infra's README changes in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Console's and the site's Pages projects build with Node 26, in production and preview, as their build logs show
- [ ] #2 lume-infra's docs name Node 26 for each Pages project
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
