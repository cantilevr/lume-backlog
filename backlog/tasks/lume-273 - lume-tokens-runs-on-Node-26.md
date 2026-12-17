---
id: LUME-273
title: lume-tokens runs on Node 26
status: Done
assignee: []
created_date: '2026-12-17T16:43:15Z'
updated_date: '2026-12-17T18:27:00Z'
labels: []
dependencies: []
type: chore
project: lume-tokens
ordinal: 221000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/node-26

Node 26 entered LTS in October 2026 and is supported until April 2029, while Node 24 is in maintenance. Every repo names Node 24, yet the `">=24"` ranges let setup-node pick the newest Node, so CI already runs Node 26 while Cloudflare Pages builds on Node 24 (lume-infra's `NODE_VERSION`) and lume-cellar's image runs `node:24-slim`: a change that needs one or the other passes CI unnoticed. LUME-209 pinned lume-cellar to `24.x` for that reason; every repo now moves to Node 26 together, pinned the same way.

Not part of Cellar: Shared catalogue.

Built from lume-tokens `package.json`, `.github/workflows/check.yml`, `.github/workflows/release.yml`, `docs/README.md`.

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
- `package.json`: `engines.node` from `">=24"` to `"26.x"`, so setup-node can only pick Node 26. `@types/node` is already 26 (26.6.11), so it stays.
- `.github/workflows/check.yml` and `release.yml` both set Node through `node-version-file: package.json`, so they follow `engines` with no change of their own.
- `commitlint.yml` and `renovate-config.yml` ran `npx` on the runner's own Node; each gets the same `actions/setup-node` step, as in lume-cellar.
- `docs/README.md`: a "Runtime" row in "How it's built" naming Node 26 (`26.x`), since no doc names Node today.
- Verify from the CI run's setup-node log that it resolves Node 26.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Merges into `cellar/shared-catalogue`, at the user's request, instead of the task's `chore/node-26`.
- `@types/node` was already 26.6.11 on the base branch, so it is not in the diff.
- The review found commitlint and the Renovate config check running without setup-node; fixed in its own commit. `renovate@45.3.0` and `@commitlint/cli@21.2.4` both accept Node 26.
- The repo's ruleset for integration branches also allows merge and rebase merges; this PR's empty first commit lands only if it is not squash-merged.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-tokens/pull/9
<!-- SECTION:FINAL_SUMMARY:END -->
