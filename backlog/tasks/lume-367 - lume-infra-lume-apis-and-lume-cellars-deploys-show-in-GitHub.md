---
id: LUME-367
title: 'lume-infra: lume-api''s and lume-cellar''s deploys show in GitHub'
status: Done
assignee: []
created_date: '2026-12-21T03:10:36Z'
updated_date: '2026-12-25T22:46:00Z'
labels: []
dependencies: []
type: chore
project: lume-infra
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A release of lume-api or lume-cellar records its version in lume-infra (`scripts/record-version.sh`), and Argo CD syncs it to the cluster. Nothing in GitHub says which version runs in production, when it got there, or that a sync failed: that is only visible in the cluster (see LUME-368). GitHub Deployments, in an environment `production`, show it on the repo's page, its commits and its pull requests.

How it works:
- The deployment is in the code repo whose version it is: lume-api or lume-cellar.
- lume-api and lume-cellar: Argo CD's notifications create it and set its state, as lume-bot, which needs the deployments permission. A release workflow can't: it ends when the version is recorded on lume-infra's integration branch, and production moves only when that branch lands on `main`.
- Argo CD's applications deploy from lume-infra, so the notification names the code repo (`repoURLPath`) and the version's tag, `v<version>` (`revisionPath`), instead. It takes any repo lume-bot is installed on. It finds the deployment by that tag and the environment, so each later state updates the same deployment; leave `reference` out, so that it is created and found by the same tag.
- The version comes from the image in the sync's own result (`app.status.operationState.syncResult.resources[].images`), which is the one being deployed. `app.status.summary.images` is what already runs, so it is the old one while a sync is in progress. `GetAppDetails` can't be used: it doesn't read values from an application's second source.
- A chart that doesn't render never starts a sync, so it makes no deployment: GitHub goes on showing the version that runs.
- All of this is read from the code of Argo CD 3.6.3, the version deployed on 2026-12-24, not tried on the cluster.

LUME-374 and LUME-375 do the same for lume-console and lume-site, which Cloudflare Pages deploys.

Integration branch: chore/deploys-in-github

Docs to update: lume-infra `docs/README.md`, how a version reaches production.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 lume-api and lume-cellar each show a production environment in GitHub with the version running in it
- [x] #2 A deploy of lume-api or lume-cellar shows in progress once its version is on lume-infra's main and Argo CD starts syncing it, succeeded once it is synced and healthy, and failed when the sync fails or it does not become healthy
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
- `environments/production/argo-cd/values.yaml`: turn on Argo CD's notifications controller, with a `github` service that signs in as `lume-bot`, one template that writes a GitHub deployment, and one trigger, `on-deploy`, with a condition per state: in progress, success, failure.
- No new secret: the controller reads `lume-bot`'s App id, installation id and key from `lume-infra-repo`, the Secret that already holds them.
- The deployment is in `cantilevr/<application>`, on the tag `v<version>`, with the version read from the image in the sync's result. It links to that tag's release.
- `apps/templates/lume-api.yaml` and `lume-cellar.yaml`: each application subscribes to `on-deploy`.
- `docs/README.md`: how a version's deploy shows in GitHub, `lume-bot`'s new permission, and the one-time step that grants it.
- Check it by running Argo CD 3.6.3's own `argocd admin notifications` on the rendered configuration, against a stand-in for GitHub's API.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **No new secret.** The notifications controller takes the name of the Secret it reads, and the chart limits its access to that one, so it uses `lume-infra-repo` as it is.
- **In progress covers the rollout too.** A sync with one wave and no hooks records its images only once it has succeeded, so while it runs the version usually isn't known. In progress is also sent once it has synced and its pod isn't ready yet, which is where it will usually come from.
- **Health can be stale just after a sync.** If the old pod's health is read first, success is sent early, then in progress, then the real outcome. In progress is sent once per sync, so a pod restarting later doesn't look like a deploy.
- **Only in progress has a `oncePer`.** From the review: the engine never retries a failed send whose condition has one, so an outcome GitHub didn't take would have been lost until the next deploy. Without one, it is tried again at the application's next update.
- **`requiredContexts: []`** is needed: without it GitHub refuses the deployment unless every check on the tag's commit passed.
- **Limits:** a sync that fails before it reaches the Deployment has no image in its result, so it shows nothing in GitHub. Going back to an earlier version updates that version's old deployment, so the newer version's stays the latest one in GitHub (from the review; now in the README).
- **If the notifications controller is down for a whole deploy** (sync and rollout), a success after a success isn't sent, and GitHub shows the previous version until the next deploy or change of health.
- **To watch on the second deploy:** Argo CD can't set `production_environment: false`, as lume-site does so that GitHub makes earlier deployments inactive. By GitHub's documentation, earlier versions here may go on showing as active, below the latest.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/54
<!-- SECTION:FINAL_SUMMARY:END -->
