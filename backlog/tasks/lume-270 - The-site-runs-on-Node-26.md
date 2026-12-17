---
id: LUME-270
title: The site runs on Node 26
status: Done
assignee: []
created_date: '2026-12-17T16:43:06Z'
updated_date: '2026-12-17T18:27:00Z'
labels:
  - site
dependencies:
  - LUME-268
type: chore
project: lume-site
ordinal: 218000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/node-26

Node 26 entered LTS in October 2026 and is supported until April 2029, while Node 24 is in maintenance. Every repo names Node 24, yet the `">=24"` ranges let setup-node pick the newest Node, so CI already runs Node 26 while Cloudflare Pages builds on Node 24 (lume-infra's `NODE_VERSION`) and lume-cellar's image runs `node:24-slim`: a change that needs one or the other passes CI unnoticed. LUME-209 pinned lume-cellar to `24.x` for that reason; every repo now moves to Node 26 together, pinned the same way.

Not part of Cellar: Shared catalogue.

Built from lume-site `package.json`, `.github/workflows/check.yml`, `docs/conventions.md`.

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
- `package.json`: `engines.node` from `">=24"` to `"26.x"`, as lume-cellar has it (LUME-209), and `@types/node` to the latest 26 release; refresh `pnpm-lock.yaml`.
- `.github/workflows/check.yml`'s jobs read `node-version-file: package.json`, so the pinned range pins them to Node 26. `commitlint.yml` and `renovate-config.yml` ran `npx` on the runner's own Node: each gets a setup-node step reading `package.json`, as lume-cellar's `commitlint.yml` has. `release.yml` and `version.yml` run only bash and `gh`, no Node.
- `README.md` (Setup) and `docs/conventions.md` (stack table) name Node 26 LTS.
- Run format, lint, typecheck, test, build locally on Node 26; check each CI job's setup-node log for Node 26.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The review found that `commitlint.yml` and `renovate-config.yml` had no setup-node step; both now set up Node from `package.json`.
- On the user's instruction, this merges into `cellar/shared-catalogue`, not the `chore/node-26` that the task's description names.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/11
<!-- SECTION:FINAL_SUMMARY:END -->
