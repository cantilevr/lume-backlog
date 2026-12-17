---
id: LUME-271
title: lume-cellar runs on Node 26
status: Done
assignee: []
created_date: '2026-12-17T16:43:08Z'
updated_date: '2026-12-17T18:26:00Z'
labels:
  - cellar
dependencies: []
type: chore
project: lume-cellar
ordinal: 219000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/node-26

Node 26 entered LTS in October 2026 and is supported until April 2029, while Node 24 is in maintenance. Every repo names Node 24, yet the `">=24"` ranges let setup-node pick the newest Node, so CI already runs Node 26 while Cloudflare Pages builds on Node 24 (lume-infra's `NODE_VERSION`) and lume-cellar's image runs `node:24-slim`: a change that needs one or the other passes CI unnoticed. LUME-209 pinned lume-cellar to `24.x` for that reason; every repo now moves to Node 26 together, pinned the same way.

lume-cellar's image also moves, from `node:24-slim` to `node:26-slim`.

Not part of Cellar: Shared catalogue.

Built from lume-cellar `package.json`, `.github/workflows/check.yml`, `Dockerfile`, `README.md`, `docs/conventions.md`.

Docs to update: none; the repo's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every CI job, and every release job, runs Node 26, as its setup-node log shows
- [x] #2 `engines` names Node 26 alone, `26.x`, and `@types/node` is 26
- [x] #3 The repo's docs name Node 26
- [x] #4 lume-cellar's image builds and runs on `node:26-slim`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `package.json`: `engines.node` `24.x` → `26.x`; `@types/node` 24 → 26 (26.6.12), and the lockfile with it. CI's setup-node reads `node-version-file: package.json`, so every job in `check.yml` takes Node 26 from `engines`.
- `Dockerfile`: both stages `node:24-slim` → `node:26-slim`. The release job builds the image, so it builds and runs on Node 26.
- `README.md` and `docs/conventions.md` (Tools, and the `Dockerfile` under Deploys): name Node 26.
- Checks: typecheck, lint and tests locally on Node 26; the image builds and serves a page on `node:26-slim`; the setup-node logs in CI show 26.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: the task branches from and merges into `cellar/shared-catalogue`, not `chore/node-26`, so it deploys with that milestone.
- Node 26 ships no Corepack (removed from Node's distribution from 25), so `corepack enable` fails on `node:26-slim` with exit 127. Agreed with the user: the `Dockerfile` installs Corepack from npm, pinned (`npm install -g corepack@0.37.0 && corepack enable`), so pnpm still comes from Corepack at `packageManager`'s version. `docs/conventions.md` (Deploys) says so.
- Renovate does not update that pin: its regex manager covers only `.githooks/` and the workflows. Left as it is; raised with the user as a possible follow-up.
- `commitlint.yml` had no setup-node, so its `npx` ran on the runner's preinstalled Node, not 26. It, and `renovate-config.yml`'s `validate` (found in review), now take Node from `package.json` like `check` and `e2e` (AC #1); `docs/conventions.md` (CI and versions) says every job that runs Node takes it from `engines`. `version.yml` and the release workflow's own steps run no Node; the release job's Node is the image's.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/27
<!-- SECTION:FINAL_SUMMARY:END -->
