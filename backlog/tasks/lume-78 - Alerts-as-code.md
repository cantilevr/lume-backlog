---
id: LUME-78
title: Alerts as code
status: Done
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-07T11:18:00Z'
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
- [x] #1 Every alert in doc-5's alert table, the uptime check on api.lumeserve.com and the contact points (Grafana IRM for urgent, ALERT_EMAIL for the rest) are in Terraform
- [x] #2 Scaling the API to zero through a PR fires "API unreachable" to the phone, and scaling it back clears it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
All in Terraform; nothing is set by hand except your phone's own notification rules in the IRM app.

- **Grafana access** (`grafana.tf`): a stack service account `lume-terraform` (Admin, as the provider's docs use for alerting and IRM together) and its token, made through the cloud provider with `GRAFANA_CLOUD_TOKEN`; a second provider, `grafana.stack`, uses them. Synthetic monitoring: an access policy `lume-synthetic-monitoring` (metrics, logs and traces write, stacks read) and its token, a `grafana_synthetic_monitoring_installation`, and its access token on `grafana.stack`.
- **Uptime check**: an HTTP check `lume-api-health` on `https://api.lumeserve.com/health`, every minute, from Frankfurt (probe 22) and London (21).
- **Contact points**: `lume-email` to `ALERT_EMAIL`; `lume-urgent` to Grafana IRM.
- **IRM**: an integration `lume-urgent` (Grafana Alerting), an escalation chain `lume-urgent` whose one step notifies you with your important notification rule, and the integration's default route to it.
- **Notification policy**: every alert by email; `level=urgent` also to IRM.
- **Alert rules**, in a folder `lume-alerts`, evaluated every minute, in two groups, `lume-urgent` and `lume-email`, as agreed on LUME-78 (doc-5's table, plus "Telemetry stopped"). Rules treat no data as OK, except where noted.
- **Sentry**: provider 0.17 to 0.18 for `sentry_alert`. Sentry's two default alerts (`1549899`, `1549900`) are imported and trigger on a new issue (`first_seen_event`), emailing as before.
- **Docs**: the README's Monitoring, Sentry, Credentials and One-time steps.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Contact points** use `grafana_apps_notifications_receiver_v1beta1`: `grafana_contact_point` is deprecated (the legacy provisioning API, due to go in Grafana 14).
- **No data sources on `grafana.stack`**: its token and synthetic monitoring's are made in the same apply, so the plan can't read anything through it. The probe ids (Frankfurt 22, London 21), your IRM user (`U33DV7P8XPVA8`) and the data source uids (`grafanacloud-prom`, `grafanacloud-usage`) were read from the stack in Chrome and are fixed in `locals`.
- **"Database getting full or busy"** is two rules, "Database getting full" and "Database busy", since one fires at once and the other after 30 minutes.
- **"A job failed"** also catches a job's first failure since the API started: its `failed` series is new then, which `increase()` can't see. Each series is either new in the last 10 minutes or has increased, joined per series before summing by job, so the new series isn't hidden once `increase()` returns 0 for it (found by the fresh review).
- **Credentials to check before landing** (found by the fresh review; the plan only reads, so CI can't prove them): `GRAFANA_CLOUD_TOKEN` needs `stack-service-accounts:write` and access policy write, and `SENTRY_AUTH_TOKEN` needs `alerts:write` to update Sentry's alerts. The README's Credentials table now says so.
- A query error on an urgent rule raises its `DatasourceError` with the rule's labels, so it pages too; the README says so.
- The `import` blocks in `sentry.tf` do nothing once the alerts are in state; they can go in a later change.
- **"A job stopped running"** takes the newest success per job across pods (only the lock holder's moves), measured by the sample's own timestamp so the scrape's delay doesn't count, against twice LUME-99's `lume_job_interval_seconds`.
- **Sentry**: the imports matched `1549899` to `lume-api` and `1549900` to `lume-console`. Each alert moves from the project's issue stream monitor to its error monitor, as doc-5 speaks of errors; the high-priority triggers go, and `first_seen_event` comes in.
- **The stack is on a Pro trial** that ends soon; nothing here needs more than the free tier (IRM, synthetic monitoring and alerting are all in it).
- The plan also shows LUME-77's Alloy resources and Secret, not yet applied, and the files bucket's lifecycle rule order, which drifts on every plan.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/29
<!-- SECTION:FINAL_SUMMARY:END -->
