---
id: LUME-77
title: Telemetry to Grafana Cloud
status: To Do
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-05T02:07:19Z'
labels: []
milestone: m-0
dependencies:
  - LUME-76
  - LUME-91
type: chore
project: lume-infra
ordinal: 77000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching.

Built from: doc-5 Monitoring; lume-infra docs/README.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Grafana Alloy, from Grafana's Kubernetes monitoring chart, ships the node's and the API's logs, metrics and traces, and the database's metrics from CloudNativePG's exporter, to Grafana Cloud's EU region, with a memory limit
- [ ] #2 Terraform writes Alloy's Grafana tokens into `grafana-cloud`; values.yaml sets the API's `management.otlp.tracing.endpoint` to Alloy, and its traces reach Grafana
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
