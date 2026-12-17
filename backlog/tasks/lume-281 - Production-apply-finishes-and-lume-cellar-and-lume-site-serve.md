---
id: LUME-281
title: Production apply finishes, and lume-cellar and lume-site serve
status: Done
assignee: []
created_date: '2026-12-17T20:01:12Z'
updated_date: '2026-12-17T20:36:00Z'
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
- [x] #1 The terraform apply on main finishes without an error
- [x] #2 A plan right after it, with no change in the repo, shows no change
- [x] #3 cellar.lumeserve.com serves the catalogue, its pod Running with its Sentry DSN
- [x] #4 lumeserve.com serves the site, and www.lumeserve.com redirects to it
- [x] #5 lume-cellar has a health check in Grafana, and every check together stays within the synthetic monitoring quota
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The apply on `main` (run 50143131259) failed on five resources. Agreed with the user: drop Sentry's per-key rate limits, and halve the uptime checks' frequency.

- **`sentry_project.cellar`, 403 removing the default key**: `SENTRY_AUTH_TOKEN` had `project:read` and `project:write`, not the `project:admin` the README (Credentials) asks for. The user replaced it; no code change. The plan shows the half-made `lume-cellar` project as tainted, so it is replaced, then its key, Secret and alert are made.
- **`sentry_key.*`, "Rate limits are not available"**: the Developer plan has no per-key rate limits. Remove `rate_limit_window` and `rate_limit_count` from the three keys and the `one_day` local; update the README's Sentry section and Credentials.
- **`grafana_synthetic_monitoring_check.health`, quota**: `frequency` from 120000 to 240000, every 4 minutes; update the README's Alerts with Grafana's own figures.
- **`cloudflare_email_routing_dns.lume`, 422 code 2007**: Cloudflare takes `name` as a subdomain to turn on and refuses the apex (cloudflare/terraform-provider-cloudflare#5890). Email Routing is already on at the apex (the MX and SPF records are served), so drop `name` and import it; the plan shows the import with no change.
- **`cloudflare_pages_project.console`, inconsistent result**: a provider bug; it no longer shows in the plan.
- **lumeserve.com answered 522**: the Pages custom domain was still activating; it now serves (302 to `/pt/`), with no change here.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Grafana's checks page shows `lume-api-health`, every 2 minutes from 2 probes, as 44,640 runs a month, but its quota refused lume-cellar's check with "current: 86400" while that was the only check: the quota counts twice what the page shows. The README gives both counts.
- Both checks are instances of one `for_each`, so Terraform may create lume-cellar's before slowing the API's, and the quota could refuse it. Agreed with the user: keep the one `for_each`; if the apply on `main` is refused that way, it has still slowed the API's check, and re-running the workflow creates lume-cellar's.
- `cloudflare_r2_bucket_lifecycle.files` shows in the plan as an in-place update: LUME-114's drift, not this task's. Agreed with the user: acceptance criterion #2 leaves it out.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/48
<!-- SECTION:FINAL_SUMMARY:END -->
