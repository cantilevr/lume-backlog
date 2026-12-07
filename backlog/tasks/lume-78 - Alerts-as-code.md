---
id: LUME-78
title: Alerts as code
status: To Do
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-07T10:27:25Z'
labels: []
milestone: m-0
dependencies:
  - LUME-77
  - LUME-99
type: chore
project: lume-infra
ordinal: 78000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching.

Built from: doc-5 Monitoring; lume-infra docs/conventions.md Checking a task

This task closes the slice. Check, in production: the sweeps run once a day; scaling the API to zero fires the uptime alert.

Agreed in chat (2026-12-07):
- Grafana Cloud stays; nothing is self-hosted on the Hetzner node, since monitoring on the one node can't report that node's failure.
- Terraform makes a stack service account and its token for an aliased `grafana.stack` provider (rules, contact points, IRM), and a synthetic monitoring installation. `GRAFANA_CLOUD_TOKEN` already has the scopes.
- The uptime check calls `https://api.lumeserve.com/health` every minute from Frankfurt and London (about 89,000 of the free 100,000 runs a month).
- "A free tier running out" covers metrics series, logs and traces, from the `grafanacloud_org_*` usage and included series, read over the last 7 days; synthetic monitoring is left out, as its use is fixed.
- A new email alert, "Telemetry stopped": no node metrics for 10 minutes. Other rules treat no data as OK. A new row in doc-5's table.
- "Database getting full or busy": the root filesystem above 80% (k3s's local-path volume is the root disk), or postgres's CPU above 80% of the node's 4 vCPUs for 30 minutes.
- "A job stopped running" compares `lume_job_last_success_seconds`, by its sample's timestamp, against twice `lume_job_interval_seconds` (LUME-99).
- "Errors rising" uses a 5-minute rate with a 15-minute pending period.
- "A new error": Sentry's default alerts (workflows 1549899 and 1549900, Sentry's new Monitors and Alerts) are imported as `sentry_alert` (provider 0.18) and trigger on a new issue, as doc-5 says, not Sentry's default high-priority triggers.
- Grafana IRM's integration, escalation chain and route are in Terraform; your phone's own notification rules stay in the app. Urgent alerts are also emailed.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every alert in doc-5's alert table, the uptime check on api.lumeserve.com and the contact points (Grafana IRM for urgent, ALERT_EMAIL for the rest) are in Terraform
- [ ] #2 Scaling the API to zero through a PR fires "API unreachable" to the phone, and scaling it back clears it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
