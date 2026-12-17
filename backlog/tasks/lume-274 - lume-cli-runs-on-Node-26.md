---
id: LUME-274
title: lume-cli runs on Node 26
status: Done
assignee: []
created_date: '2026-12-17T16:43:18Z'
updated_date: '2026-12-17T18:26:00Z'
labels:
  - cli
dependencies: []
type: chore
project: lume-cli
ordinal: 222000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/node-26

Node 26 entered LTS in October 2026 and is supported until April 2029, while Node 24 is in maintenance. Every repo names Node 24, yet the `">=24"` ranges let setup-node pick the newest Node, so CI already runs Node 26 while Cloudflare Pages builds on Node 24 (lume-infra's `NODE_VERSION`) and lume-cellar's image runs `node:24-slim`: a change that needs one or the other passes CI unnoticed. LUME-209 pinned lume-cellar to `24.x` for that reason; every repo now moves to Node 26 together, pinned the same way.

Not part of Cellar: Shared catalogue.

Built from lume-cli `package.json`, `.github/workflows/check.yml`, `release.yml`, `version.yml`, `docs/conventions.md`.

Docs to update: none; the repo's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every CI job, and every release job, runs Node 26, as its setup-node log shows
- [x] #2 `engines` names Node 26 alone, `26.x`, and `@types/node` is 26
- [x] #3 The repo's docs name Node 26
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `package.json`: `engines.node` from `">=24"` to `"26.x"`, so setup-node can only pick Node 26; `@types/node` from 24 to the latest 26, with the lockfile.
- `.github/workflows/check.yml`, `release.yml` and `version.yml` set Node through `node-version-file: package.json`, so they follow `engines` with no change of their own. `commitlint.yml` and `renovate-config.yml` run `npx` with no setup-node step, so they get the same step, as in lume-cellar.
- `docs/conventions.md`: the runtime row names Node 26 LTS, pinned as `26.x` in `engines`, which every workflow reads.
- Run `pnpm build && pnpm check` locally on Node 26, and verify from the CI run's setup-node log that it resolves Node 26.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Merges into `cellar/shared-catalogue`, at the user's request, instead of the task's `chore/node-26`, as LUME-270 to LUME-273 do. lume-cli had no `cellar/shared-catalogue` yet, so it was created from `main`.
- Review found that `commitlint` and `renovate config` ran on the runner's default Node; both now set it from `package.json`. The conventions row says "every workflow that runs Node", since `report task status` runs none of its own.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/18
<!-- SECTION:FINAL_SUMMARY:END -->
