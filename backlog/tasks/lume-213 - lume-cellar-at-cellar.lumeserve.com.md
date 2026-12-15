---
id: LUME-213
title: lume-cellar at cellar.lumeserve.com
status: Done
assignee: []
created_date: '2026-12-15T00:43:36Z'
updated_date: '2026-12-15T15:42:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-212
type: chore
project: lume-infra
ordinal: 171000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-infra's tunnel and alert rules (README, Alerts). The restart alert is at level `email`.

Docs to update: doc-5, Ingress and Edge (`cellar.lumeserve.com`), and the restart alert; lume-infra's Alerts table in this task's own PR.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `https://cellar.lumeserve.com` reaches lume-cellar through the Cloudflare Tunnel
- [x] #2 A lume-cellar that keeps restarting emails you, at level `email`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From lume-infra's README (The tunnel, Alerts) and the task:

- **The tunnel** (`terraform/cloudflare.tf`): a new ingress rule in `cloudflare_zero_trust_tunnel_cloudflared_config.lume`, before the 404, sending `cellar.lumeserve.com` to lume-cellar's Service, `http://lume-cellar.lume.svc.cluster.local:3000`; and a proxied CNAME `cellar` to `<tunnel id>.cfargotunnel.com`, as the README says a new public hostname is added.
- **The restart alert** (`terraform/grafana.tf`): a rule "lume-cellar keeps restarting" in `email_rules` (level `email`), reading `kube_pod_container_status_restarts_total{namespace="lume", container="lume-cellar"}`, firing at 3 restarts in 15 minutes, as "API keeps restarting" does.
- **Docs**: the README's tunnel, Hetzner Cloud and zone sections name `cellar` next to `api`; the Alerts table gets the new rule.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The restart rule copies "API keeps restarting"'s threshold (3 restarts in 15 minutes); the task names only its level.
- The plan also shows the integration branch's earlier, unapplied changes (site, email routing, lume-cellar's Sentry project and Secret), since `main` is behind it.
- The README's Sentry table still said lume-cellar's DSN reached no Secret, left over from LUME-212; it now names `SENTRY_DSN` in `lume-cellar-terraform`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/43
<!-- SECTION:FINAL_SUMMARY:END -->
