---
id: LUME-374
title: 'lume-console: each production deploy shows in GitHub'
status: Done
assignee: []
created_date: '2026-12-24T01:51:59Z'
updated_date: '2026-12-26T01:16:00Z'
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
- [x] #1 lume-console shows a production environment in GitHub with the version running in it
- [x] #2 A deploy shows in progress from the push to main, then succeeded or failed as Cloudflare Pages' build does
- [x] #3 Each deployment links to the release it deploys
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `release.yml` and `version.yml` stop skipping pull requests merged into `main`, so every version that reaches production has a release (agreed with Diogo).
- A new workflow, `deployment.yml`, runs `scripts/record-deployment.sh` on a push to `main`, as lume-site's does (LUME-375). It waits for the release's tag on the commit, creates a deployment of that tag in the environment `production`, in progress, and sets it to succeeded or failed from Cloudflare Pages' check.
- One commit carries several "Cloudflare Pages" checks: its integration branch's preview, the production build, and later previews of branches made from `main`. The script leaves out a success that names its branch and a failure that started before the push.
- The script is run against this repo's real check history, with GitHub's writes stubbed, since it only runs for real once on `main`.
- `docs/conventions.md` describes both changes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The last pull request merged straight into `main` with no release was #79 (`db673a8`). Such merges are released from now on.
- Ported from lume-site (LUME-375), with these differences, the last three from the review:
  - The in-progress state sends no `log_url`, where lume-site sends an empty one.
  - The deployment's link is the release's page, as LUME-367's is, not Console's address. The log link is Cloudflare's build.
  - Only a failure is compared with the push's time. A success that names no branch is always production's, so a late `pushed_at` can't drop it.
  - The docs say not to re-run an older version's workflow once a newer one is deployed: it would show as the latest.
- Cloudflare's failed checks don't name a branch, so a preview that starts after the push and fails before production's build ends is taken for it. Both builds are of the same commit.
- A success is preferred to a failure, so re-running the workflow after a build is retried in Cloudflare corrects the state.
- The deployment sets `production_environment: false`, since GitHub's `auto_inactive` only makes earlier deployments inactive in non-production environments. From GitHub's documentation, not tried: check it on the second deploy.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/92
<!-- SECTION:FINAL_SUMMARY:END -->
