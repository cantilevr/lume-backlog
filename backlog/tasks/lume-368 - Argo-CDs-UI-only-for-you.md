---
id: LUME-368
title: Argo CD's UI, only for you
status: Done
assignee: []
created_date: '2026-12-21T03:10:36Z'
updated_date: '2026-12-25T19:35:00Z'
labels: []
dependencies: []
type: chore
project: lume-infra
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Argo CD has no address outside the cluster: seeing what it synced, an app's health, or why a sync failed means `kubectl port-forward` with the cluster's credentials. Its server already runs without TLS (`server.insecure: true`), and Dex and notifications are off. The tunnel serves `api.lumeserve.com` and `cellar.lumeserve.com`, and Cloudflare Access is not used yet.

How it works:
- The UI is at `argocd.lumeserve.com`, through the tunnel.
- Cloudflare Access stands in front and lets in only your email. Behind it, Argo CD's own admin login; Dex stays off.
- You may refresh and sync from it, which helps when a sync has used up its retries. Everything still syncs from `main`, so a change made in the UI is undone by the next sync.
- Only the UI: the `argocd` CLI doesn't reach it from outside the cluster.

Integration branch: chore/argo-cd-ui

Docs to update: lume-infra `docs/README.md`, Argo CD and the tunnel's hostnames; the Workspace document (doc-11) if it lists where to look at production.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Argo CD's UI opens at its hostname for you, after you sign in
- [x] #2 Anyone else is stopped at the edge and never reaches Argo CD
- [x] #3 The UI shows every application with its synced revision and its health
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `terraform/cloudflare.tf`: an emailed one-time PIN as Access's login method; an Access policy, `lume-argocd`, that allows only `argocd_email`; an Access application, `lume-argocd`, on `argocd.lumeserve.com`, with that policy and only that login method, and a session of 24 hours.
- The tunnel sends `argocd.lumeserve.com` to `http://argocd-server.argocd.svc.cluster.local:80`, before the 404. Its proxied DNS record is created only after the Access application, so the hostname never resolves unprotected.
- `argocd_email`, a sensitive variable, from a new GitHub Actions secret, `ARGOCD_EMAIL`, passed in the `terraform` workflow.
- `environments/production/argo-cd/values.yaml`: Argo CD's own address, `argocd.lumeserve.com`, instead of the chart's `argocd.example.com`. Dex stays off, and the admin login stays on.
- `docs/README.md`: Argo CD's UI, the tunnel's hostnames, the secret, the token's permissions, and the one-time steps.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: the emailed code rather than Cloudflare's login; a secret of its own rather than `ALERT_EMAIL`; a 24-hour session.
- New Zero Trust organisations offer Cloudflare's own login by default, so the application names the emailed code as its only login method.
- The Access policy and login method need the Zero Trust organisation, which is made once in the dashboard: the plan passes without it, and without `ARGOCD_EMAIL`, so a green plan doesn't show the steps below are done. If an Access resource fails to apply, the DNS record isn't created, since it depends on the Access application.
- Setting `global.domain` changes only `argocd-cm`'s `url` and the checksums that restart the pods reading it.
- From the review: the UI's delete removes what an application runs, and self-healing brings `lume-db` back empty, so the README says so.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/53
<!-- SECTION:FINAL_SUMMARY:END -->
