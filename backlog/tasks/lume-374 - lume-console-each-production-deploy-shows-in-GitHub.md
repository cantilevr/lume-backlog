---
id: LUME-374
title: 'lume-console: each production deploy shows in GitHub'
status: In Progress
assignee: []
created_date: '2026-12-24T01:51:59Z'
updated_date: '2026-12-25T23:09:00Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
ordinal: 295000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Cloudflare Pages builds and deploys lume-console on each push to `main`, and nothing in GitHub says which version runs in production or when it got there. A GitHub deployment, in an environment `production`, shows it on the repo's page, its commits and its pull requests, as LUME-367 does for lume-api and lume-cellar.

How it works:
- Cloudflare Pages goes on building it, and already posts a check, "Cloudflare Pages", on each commit.
- A workflow creates the deployment on a push to `main`, for the release's tag on that commit, and sets its state from that check. It needs no Cloudflare credential.

Integration branch: chore/deploys-in-github

Docs to update: lume-console `docs/conventions.md`, the new workflow.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 lume-console shows a production environment in GitHub with the version running in it
- [ ] #2 A deploy shows in progress from the push to main, then succeeded or failed as Cloudflare Pages' build does
- [ ] #3 Each deployment links to the release it deploys
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `release.yml` and `version.yml` stop skipping pull requests merged into `main`, so every version that reaches production has a release (agreed with Diogo).
- A new workflow, `deployment.yml`, runs `scripts/record-deployment.sh` on a push to `main`, as lume-site's does (LUME-375). It waits for the release's tag on the commit, creates a deployment of that tag in the environment `production`, in progress, and sets it to succeeded or failed from Cloudflare Pages' check.
- One commit carries several "Cloudflare Pages" checks: its integration branch's preview, the production build, and later previews of branches made from `main`. The script leaves out a build that started before the push and a success that names its branch.
- The script is run against this repo's real check history, with GitHub's writes stubbed, since it only runs for real once on `main`.
- `docs/conventions.md` describes both changes.
<!-- SECTION:PLAN:END -->
