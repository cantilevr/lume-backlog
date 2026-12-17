---
id: LUME-268
title: Cloudflare Pages builds on Node 26
status: Done
assignee: []
created_date: '2026-12-15T14:48:27Z'
updated_date: '2026-12-17T18:35:00Z'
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
- [x] #1 Console's and the site's Pages projects build with Node 26, in production and preview, as their build logs show
- [x] #2 lume-infra's docs name Node 26 for each Pages project
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- In `terraform/cloudflare.tf`, set `NODE_VERSION` to `26` in `console_env_vars` and `site_env_vars`. Both locals feed the production and the preview deployment configs, so one change covers all four builds.
- In `docs/README.md`, name Node 26 in Console's build-variable table (production and preview) and in the site's build variables.
- After CI applies on merge, check one production and one preview build log per project to confirm they install Node 26. Cloudflare only says "any version" for `NODE_VERSION` and doesn't list 26, so the log is the proof.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Branched from and merging into `cellar/shared-catalogue`, as the user asked, instead of the `chore/node-26` the task names. The task description needs updating to match (see Docs to update).
- CI applies only on push to `main`, so Pages keeps building on Node 24 until lume-infra's `cellar/shared-catalogue` lands on `main`, not when this PR merges. AC #1 is checked then.
- Ordering, found in review: the site's Pages project doesn't exist on `main` yet. This milestone creates it, and it is created with Node 26, so the site never builds Node 24 against lume-site's `26.x` pin (LUME-270). Console's project does exist. If LUME-269 pins `26.x` in lume-console before lume-infra's milestone lands, Console previews of those branches build on Node 24 and may fail. Land lume-infra's milestone first, or accept that.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/46
<!-- SECTION:FINAL_SUMMARY:END -->
