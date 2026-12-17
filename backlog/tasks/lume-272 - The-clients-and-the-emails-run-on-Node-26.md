---
id: LUME-272
title: The clients and the emails run on Node 26
status: In Progress
assignee: []
created_date: '2026-12-17T16:43:11Z'
updated_date: '2026-12-17T18:21:00Z'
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
- [ ] #1 Every CI job, and every release job, runs Node 26, as its setup-node log shows
- [ ] #2 `engines` names Node 26 alone, `26.x`, and `@types/node` is 26
- [ ] #3 The repo's docs name Node 26
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Merges into `cellar/shared-catalogue`, not the `chore/node-26` the task names: the user chose this branch.

- `clients/package.json` and `emails/package.json`: `engines.node` from `">=24"` to `"26.x"`, and `@types/node` from 24.19.4 to 26.6.12; both lockfiles regenerated.
- CI and the release already read each package's `engines` through `node-version-file` (`check.yml`'s clients job, `release.yml`'s publish, `.github/actions/emails`), so the workflows don't change: setup-node resolves `26.x`.
- Docs: `docs/modules/platform/web/openapi.md` (the clients' workspace) and `docs/modules/notification/emails.md` (building them locally) name Node 26.
- Check: `pnpm --dir clients check` and `pnpm --dir emails check` and `build` on Node 26, then CI's setup-node logs.
<!-- SECTION:PLAN:END -->
