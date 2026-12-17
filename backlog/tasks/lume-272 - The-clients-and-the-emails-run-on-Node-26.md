---
id: LUME-272
title: The clients and the emails run on Node 26
status: Done
assignee: []
created_date: '2026-12-17T16:43:11Z'
updated_date: '2026-12-17T18:32:00Z'
labels: []
dependencies: []
type: chore
project: lume-api
ordinal: 220000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/node-26

Node 26 entered LTS in October 2026 and is supported until April 2029, while Node 24 is in maintenance. Every repo names Node 24, yet the `">=24"` ranges let setup-node pick the newest Node, so CI already runs Node 26 while Cloudflare Pages builds on Node 24 (lume-infra's `NODE_VERSION`) and lume-cellar's image runs `node:24-slim`: a change that needs one or the other passes CI unnoticed. LUME-209 pinned lume-cellar to `24.x` for that reason; every repo now moves to Node 26 together, pinned the same way.

In lume-api, Node builds the clients (`clients/`) and the emails (`emails/`); CI and the release read each one's `engines`.

Not part of Cellar: Shared catalogue.

Built from lume-api `clients/package.json`, `emails/package.json`, `.github/workflows/check.yml`, `.github/workflows/release.yml`, `.github/actions/emails/action.yml`.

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
Merges into `cellar/shared-catalogue`, not the `chore/node-26` the task names: the user chose this branch.

- `clients/package.json` and `emails/package.json`: `engines.node` from `">=24"` to `"26.x"`, and `@types/node` from 24.19.4 to 26.6.12; both lockfiles regenerated.
- CI and the release already read each package's `engines` through `node-version-file` (`check.yml`'s clients job, `release.yml`'s publish, `.github/actions/emails`), so those workflows don't change: setup-node resolves `26.x`.
- `commitlint.yml` and `renovate-config.yml` run `npx` with no setup-node, so they got the runner's Node; each gains `actions/setup-node@v7` reading `clients/package.json`.
- Docs: `docs/modules/platform/web/openapi.md` (the clients' workspace) and `docs/modules/notification/emails.md` (how the emails build) name Node 26.
- Check: `pnpm --dir clients check`, `pnpm --dir emails check` and `build` on Node 26, then CI's setup-node logs.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The PR targets `cellar/shared-catalogue` at the user's request, though the task names `chore/node-26` and says it is not part of Cellar: Shared catalogue. The task's description in `lume-backlog` still names `chore/node-26`.
- Review found that `commitlint` and `renovate config` ran Node without setup-node, so they ran on whatever Node `ubuntu-latest` shipped. lume-api has no root `package.json`, so the user chose `node-version-file: clients/package.json` over a literal `26.x`: there is still one place to bump Node in CI.
- The lockfiles change only `@types/node` and its `undici-types` (7.24.6 → 8.9.0), plus a `deprecated:` note pnpm now records on `dts-resolver`.
- Locally on Node 26.14.0: clients check passes (125 tests), emails check and build pass.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/104
<!-- SECTION:FINAL_SUMMARY:END -->
