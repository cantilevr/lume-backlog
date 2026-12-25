---
id: LUME-375
title: 'lume-site: each production deploy shows in GitHub'
status: In Progress
assignee: []
created_date: '2026-12-24T01:52:02Z'
updated_date: '2026-12-25T19:34:00Z'
labels:
  - site
dependencies: []
type: chore
project: lume-site
ordinal: 296000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Cloudflare Pages builds and deploys lume-site on each push to `main`, and nothing in GitHub says which version runs in production or when it got there. A GitHub deployment, in an environment `production`, shows it on the repo's page, its commits and its pull requests, as LUME-367 does for lume-api and lume-cellar.

How it works:
- Cloudflare Pages goes on building it, and already posts a check, "Cloudflare Pages", on each commit.
- A workflow creates the deployment on a push to `main`, for the release's tag on that commit, and sets its state from that check. It needs no Cloudflare credential.

Integration branch: chore/deploys-in-github

Docs to update: lume-site `docs/conventions.md`, the new workflow.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 lume-site shows a production environment in GitHub with the version running in it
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
- `release.yml` and `version.yml` stop skipping pull requests merged into `main`, so every commit that reaches production has a release (agreed with Diogo).
- A new workflow, `deployment.yml`, runs on a push to `main`, with a script in `scripts/`. It waits for the release's tag on the commit, creates a deployment of that tag in the environment `production`, in progress, and sets it to succeeded or failed from Cloudflare Pages' check.
- One commit carries several "Cloudflare Pages" checks: its integration branch's preview, the production build, and later previews of branches made from `main`. The script takes only a build that started after the push and is not a branch preview.
- The script is run against real check history from this repo, with GitHub's writes stubbed, since it only runs for real once on `main`.
- `docs/conventions.md` describes both changes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
In progress.
<!-- SECTION:NOTES:END -->
