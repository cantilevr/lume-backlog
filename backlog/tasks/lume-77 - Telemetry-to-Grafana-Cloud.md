---
id: LUME-77
title: Telemetry to Grafana Cloud
status: Done
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-07T09:40:00Z'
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
- [x] #1 Grafana Alloy, from Grafana's Kubernetes monitoring chart, ships the node's and the API's logs, metrics and traces, and the database's metrics from CloudNativePG's exporter, to Grafana Cloud's EU region, with a memory limit
- [x] #2 Terraform writes Alloy's Grafana tokens into `grafana-cloud`; values.yaml sets the API's `management.otlp.tracing.endpoint` to Alloy, and its traces reach Grafana
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **Terraform** (`grafana.tf`): the Grafana provider uses CI's `GRAFANA_CLOUD_TOKEN`, passed as `GRAFANA_CLOUD_ACCESS_POLICY_TOKEN`. It reads the stack `vividcow650` (`data.grafana_cloud_stack`) and creates the access policy `lume-alloy`, which can only write metrics, logs and traces to that stack, plus a token for it. `kubernetes.tf` writes the Secret `grafana-cloud` into `monitoring`, with each destination's address and user and the token.
- **Argo CD application `k8s-monitoring`**: Grafana's `k8s-monitoring` chart 4.6.2, in `monitoring`, with its values in `environments/production/k8s-monitoring/values.yaml`.
  - One Alloy collector, `alloy`: a DaemonSet (presets `clustered`, `daemonset`, `filesystem-log-reader`, `otel-receiver`), requesting 100m/256Mi with a 512Mi limit.
  - kube-state-metrics, Node Exporter and the Alloy Operator, each with requests and a memory limit.
- **Features**:
  - Cluster metrics (kubelet, cAdvisor, kube-state-metrics) and host metrics (Node Exporter), using the chart's default allowlists.
  - Annotation autodiscovery.
  - Pod logs from every namespace, and the k3s journal.
  - An OTLP HTTP receiver.
- **Destinations**: Prometheus remote write, Loki, and the OTLP gateway for traces only. Their URLs and users come from `grafana-cloud`.
- **Scraping**: `lume-api` pods are annotated for port 8081, `/actuator/prometheus`. `lume-db` pods get annotations for 9187 on the `postgres` container, through CloudNativePG's `inheritedMetadata`.
- **Traces**: `environments/production/lume-api/values.yaml` sets `management.opentelemetry.tracing.export.otlp.endpoint` to `http://k8s-monitoring-alloy.monitoring.svc.cluster.local:4318/v1/traces`.
- **Charts CI** renders the new upstream chart with production's values.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The trace setting is Spring Boot 4's `management.opentelemetry.tracing.export.otlp.endpoint`, as lume-api's `configuration.md` says, not the task's `management.otlp.tracing.endpoint` (Boot 3), agreed in chat.
- The stack is `vividcow650`. The free plan allows one stack and the slug can't be renamed.
- Chart v4 needs the `clustered` preset for annotation autodiscovery, even with one pod.
- **RBAC** (agreed in chat): by default the chart's Alloy can read every Secret and ConfigMap in the cluster, including `sops-age`. Its rules now leave those out, and a Role in `monitoring` lets it read only `grafana-cloud`.
- `alloy-operator.waitForAlloyRemoval` is off. Its post-install hook puts a finalizer on the operator, which only a Helm pre-delete hook removes, and Argo CD may not run that hook.
- k3s's local-path volumes are hostPath, so `kubelet_volume_stats_*` will never exist for `lume-db`. LUME-78's "Database getting full" alert has to use the root filesystem from Node Exporter, or CNPG's database size.
- Nothing watches Alloy itself yet. LUME-78 should alert on absent data, so a stopped collector shows.
- The plan's in-place update to `cloudflare_r2_bucket_lifecycle.files` predates this PR. The provider keeps swapping the order of the two rules, and earlier PRs show the same diff.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/28
<!-- SECTION:FINAL_SUMMARY:END -->
