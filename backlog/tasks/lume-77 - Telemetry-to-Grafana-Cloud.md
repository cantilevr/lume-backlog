---
id: LUME-77
title: Telemetry to Grafana Cloud
status: In Progress
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-07T09:25:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Terraform, `grafana.tf`: the Grafana provider authenticated with `GRAFANA_CLOUD_TOKEN`. It reads the stack `vividcow650` through `data.grafana_cloud_stack`, then creates the access policy `lume-alloy`, which can only write metrics, logs and traces in that stack, and a token for it. `kubernetes.tf` writes the Secret `grafana-cloud` into `monitoring`, holding the Prometheus, Loki and OTLP addresses, each one's user, and the token.
- Argo CD application `k8s-monitoring`: Grafana's `k8s-monitoring` chart, 4.6.2, in `monitoring`, with its values in `environments/production/k8s-monitoring/values.yaml`:
  - One collector, `alloy`: a DaemonSet with presets `daemonset`, `filesystem-log-reader` and `otel-receiver`. It asks for 128Mi and is limited to 512Mi.
  - Features: cluster metrics (kubelet, cAdvisor, kube-state-metrics) and host metrics (node-exporter), using the chart's default allowlists. Pod logs from every namespace, the k3s journal, annotation autodiscovery, and application observability receiving OTLP over HTTP.
  - Destinations: Prometheus remote write, Loki, and OTLP for traces only. Their addresses and credentials come from the `grafana-cloud` Secret.
- Scraping by annotations:
  - The `lume-api` chart annotates its pods with `k8s.grafana.com/scrape`, port 8081 and path `/actuator/prometheus`.
  - `lume-db` uses CloudNativePG's `inheritedMetadata` to annotate its pods with port 9187.
- `environments/production/lume-api/values.yaml` sets `management.opentelemetry.tracing.export.otlp.endpoint` to Alloy's OTLP HTTP address. This is Spring Boot 4's name, from lume-api's `configuration.md`, agreed in chat.
- Charts CI renders the new upstream chart with its production values.
- Docs: the README's Layout, Secrets, lume-api's configuration and a new Monitoring section; conventions' providers.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The trace setting's name follows lume-api's `configuration.md` (Spring Boot 4), not the task's wording (`management.otlp.tracing.endpoint`, Boot 3), agreed in chat.
<!-- SECTION:NOTES:END -->
