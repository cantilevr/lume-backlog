---
id: LUME-287
title: Only the tunnel and lume-cellar reach lume-api
status: Done
assignee: []
created_date: '2026-12-18T23:00:04Z'
updated_date: '2026-12-19T00:11:00Z'
labels:
  - agents
milestone: m-4
dependencies: []
type: chore
project: lume-infra
ordinal: 232000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

lume-api trusts `CF-Connecting-IP` (lume-api `limits.md`), so nothing but cloudflared, which carries
Cloudflare's header, and lume-cellar, which calls without it, may reach its port. k3s enforces network
policies (nothing disables kube-router's controller); traffic from the pod's own node, the kubelet's
probes, is always allowed.

Docs to update: doc-5, the cluster: the API's network policy.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 lume-api's chart has a `NetworkPolicy`: port 8080 only from the `cloudflared` namespace and lume-cellar's pods, port 8081 only from the `monitoring` namespace
- [x] #2 The rendered chart's policy allows exactly that: 8080 from the `cloudflared` namespace and lume-cellar's pods, 8081 from the `monitoring` namespace, and nothing else
- [x] #3 `docs/README.md`'s lume-api section says who may reach the API
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add `charts/lume-api/templates/network-policy.yaml`: one `NetworkPolicy`, `lume-api`, selecting the API's pods (`lume-api.selector`), `policyTypes: [Ingress]`, with two rules:
  - port 8080 from pods in the namespace `cloudflared` (`kubernetes.io/metadata.name: cloudflared`), and from lume-cellar's pods in `lume` (`app.kubernetes.io/name: lume-cellar`);
  - port 8081 from pods in the namespace `monitoring` (Alloy's scrape of `/actuator/prometheus`).
- Egress stays open: the API still calls the database, R2, Resend, Sentry and Alloy's OTLP port.
- The kubelet's probes on 8081 come from the node, which k3s's kube-router always allows, so they need no rule.
- `docs/README.md`, lume-api's configuration section: who may reach the API's ports and why (it trusts `CF-Connecting-IP`).
- Check: `helm lint` and `helm template` with production's values in CI; after landing, a check in production from a pod that should and one that shouldn't reach the API.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Rendered k8s-monitoring 4.6.2 with production's values: Alloy runs in `monitoring` on the pod network (`hostNetwork: false`), so the namespace rule matches its scrape. Node Exporter is the only pod on the host's network; kube-router lets anything on the node through, so the README says the policy stops everything except what runs on the node itself.
- lume-cellar doesn't forward the buyer's `CF-Connecting-IP` to the API (its `src/proxy.ts`), which is why the policy can trust it.
- The namespaces' `kubernetes.io/metadata.name` label is set automatically by Kubernetes (1.22+), including on the namespaces Terraform creates.
- I couldn't check the live cluster from here; that check is below, to run once this reaches `main`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/51
<!-- SECTION:FINAL_SUMMARY:END -->
