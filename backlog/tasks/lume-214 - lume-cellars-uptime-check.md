---
id: LUME-214
title: lume-cellar's uptime check
status: Done
assignee: []
created_date: '2026-12-15T00:43:39Z'
updated_date: '2026-12-15T15:49:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-213
type: chore
project: lume-infra
ordinal: 172000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-infra's uptime check `lume-api-health` (every minute from probes 21 and 22 today) and its "API unreachable" rule.

Decided 2026-12-15: lume-api and lume-cellar are checked every 2 minutes from Frankfurt and London, 43,200 runs a month each, 86,400 of the free 100,000. Console and lumeserve.com, on Cloudflare Pages, get no check: a Cloudflare outage shows on the API's check, a failed build never deploys, and Sentry catches a broken Console. A third check later (lume-guest) moves all to every 3 minutes.

Docs to update: doc-5, the uptime checks; lume-infra's Alerts table in this task's own PR.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 lume-cellar's health path is checked every 2 minutes from Frankfurt and London, and lume-api's moves to the same interval, both together within the free tier
- [x] #2 One run failing from both places alerts at level `urgent`, for lume-cellar and for lume-api
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- In `terraform/grafana.tf`, turn the one check `api_health` into a check per app from a map of the two: `lume-api-health` (`https://api.lumeserve.com/health`) and `lume-cellar-health` (`https://cellar.lumeserve.com/_health`, lume-cellar's health path), each every 2 minutes from Frankfurt (22) and London (21), failing on anything but a 2xx over TLS. A `moved` block keeps lume-api's check, so its history stays.
- Make the urgent unreachable rule per check from the same map: "API unreachable" stays, "lume-cellar unreachable" is added. Each fires when its check's latest run fails from both places, with no pending time, so one run failing from both alerts.
- Update the README's Alerts section: the uptime checks (two, every 2 minutes, 86,400 of the free 100,000 runs a month), the rules table, and synthetic monitoring's fixed use in "A free tier running out".
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- An unreachable rule counts the probes whose latest run failed, `count(max by (probe) (probe_success{job="…"}) < 1) > 1`, instead of `max(probe_success) < 1`. With `max`, a probe that stops reporting drops out of the query after 5 minutes, and one failed run from the other would page alone. Found in review.
- lume-api's rule used to wait 2 minutes (`for = 2m`); it now fires on one run, as criterion 2 asks.
- The new rule is named "lume-cellar unreachable", after "lume-cellar keeps restarting".
- The plan shows `grafana_synthetic_monitoring_check.health["API"]` moved from `api_health` and updated in place (frequency only), and `health["lume-cellar"]` created; 0 to destroy.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/44
<!-- SECTION:FINAL_SUMMARY:END -->
