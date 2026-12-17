---
id: LUME-281
title: Production apply finishes, and lume-cellar and lume-site serve
status: To Do
assignee: []
created_date: '2026-12-17T20:01:12Z'
labels:
  - cellar
dependencies: []
priority: high
type: bug
project: lume-infra
ordinal: 226000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
When Cellar: Shared catalogue landed (2026-12-17), the terraform apply on lume-infra's main (run 50143131259, "LUME-276: record lume-api 4.15.2") failed partway. Resources that depended on a failed one were never made, so production is half up: console.lumeserve.com and the API serve, but cellar.lumeserve.com and lumeserve.com do not.

The apply's errors:
- `sentry_project.cellar`: "Unable to remove default key", 403 "You do not have permission to perform this action". So `sentry_key.cellar` and the Kubernetes Secret `lume-cellar-terraform` (its only value is `SENTRY_DSN`) were never made, and the lume-cellar pod sits in `CreateContainerConfigError`: secret "lume-cellar-terraform" not found. Argo CD shows lume-cellar Progressing.
- `sentry_key.api`: "Rate limits are not available": the Sentry plan has no per-key rate limits, so `rate_limit_window` and `rate_limit_count` are refused.
- `cloudflare_email_routing_dns.lume` (terraform/cloudflare.tf): 422, code 2007, "Invalid Input: must be a subdomains of lumeserve.com".
- `grafana_synthetic_monitoring_check.health["lume-cellar"]` (terraform/grafana.tf): 403 "check executions quota exceeded (current: 86400, max: 100000)".
- `cloudflare_pages_project.console`: "Provider produced inconsistent result after apply" on `canonical_deployment` and `latest_deployment`, a Cloudflare provider bug; it may clear on the next apply.

The same apply created `cloudflare_pages_project.site`, `cloudflare_dns_record.site` and `cloudflare_pages_domain.site`, yet lumeserve.com answers 522. The Pages project was created around the moment main was fast-forwarded, so it may have no production deployment yet, or its domain may still be pending; not yet checked in the Cloudflare dashboard.

Built from: lume-infra terraform/sentry.tf, terraform/cloudflare.tf, terraform/grafana.tf, terraform/kubernetes.tf; docs/README.md

Integration branch: bug/production-apply
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The terraform apply on main finishes without an error
- [ ] #2 A plan right after it, with no change in the repo, shows no change
- [ ] #3 cellar.lumeserve.com serves the catalogue, its pod Running with its Sentry DSN
- [ ] #4 lumeserve.com serves the site, and www.lumeserve.com redirects to it
- [ ] #5 lume-cellar has a health check in Grafana, and every check together stays within the synthetic monitoring quota
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
