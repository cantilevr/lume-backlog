---
id: LUME-269
title: Console runs on Node 26
status: Done
assignee: []
created_date: '2026-12-17T16:43:03Z'
updated_date: '2026-12-17T19:32:00Z'
labels:
  - console
dependencies:
  - LUME-268
type: chore
project: lume-console
ordinal: 217000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/node-26

Node 26 entered LTS in October 2026 and is supported until April 2029, while Node 24 is in maintenance. Every repo names Node 24, yet the `">=24"` ranges let setup-node pick the newest Node, so CI already runs Node 26 while Cloudflare Pages builds on Node 24 (lume-infra's `NODE_VERSION`) and lume-cellar's image runs `node:24-slim`: a change that needs one or the other passes CI unnoticed. LUME-209 pinned lume-cellar to `24.x` for that reason; every repo now moves to Node 26 together, pinned the same way.

Not part of Cellar: Shared catalogue.

Built from lume-console `package.json`, `.github/workflows/check.yml`, `README.md`, `docs/conventions.md`.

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
Branched from and merging into `cellar/shared-catalogue`, as the user asked, instead of the `chore/node-26` the task names (as LUME-268 did).

- `package.json`: `engines.node` to `26.x`, `@types/node` to the latest 26; refresh `pnpm-lock.yaml`.
- `check.yml`'s `check` and `e2e` already read Node from `package.json` (`node-version-file`), so the pin moves them to 26.
- `commitlint.yml` and `renovate-config.yml` run `npx` on the runner's own Node: add `actions/setup-node` with `node-version-file: package.json`, as lume-site (LUME-270) and lume-cellar (LUME-271) did.
- `release.yml`, `version.yml` and `report-task-status.yml` run only bash and `gh`, never Node, so they need no setup-node.
- `README.md` and `docs/conventions.md` name Node 26.
- Run format, lint, type check, tests and build locally on Node 26, then check each job's setup-node log in CI.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Branched from and merging into `cellar/shared-catalogue`, as the user asked, instead of the `chore/node-26` the task names. The task description needs updating to match (see Docs to update).
- Console's Cloudflare Pages builds move to Node 26 only when lume-infra's `cellar/shared-catalogue` lands on `main` (LUME-268 sets `NODE_VERSION`). Until then Pages builds on Node 24. That build passes, since Pages doesn't enforce `engines`.
- `renovate-config.yml` runs only when `renovate.json` changes, so it didn't run on this PR. Its new setup-node step is the one `commitlint.yml` now has, and that job's log shows Node 26.
- Lockfile: only `@types/node` 24.19.4 → 26.6.12 and its `undici-types` changed.
- Review: one finding, the empty opening commit. It was settled as required by the process, and the squash merge drops it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/76
<!-- SECTION:FINAL_SUMMARY:END -->
