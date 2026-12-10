---
id: LUME-114
title: The files bucket's lifecycle rules stop drifting
status: Blocked
assignee: []
created_date: '2026-12-06T17:05:55Z'
updated_date: '2026-12-10T13:17:32Z'
labels: []
dependencies: []
priority: low
type: bug
project: lume-infra
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Every terraform plan and apply in lume-infra updates cloudflare_r2_bucket_lifecycle.files in place, because Cloudflare returns its two rules ("Default Multipart Abort Rule" and "Delete pending uploads") in the other order than terraform/cloudflare.tf lists them. Applying changes nothing, but the drift shows in every pull request's plan and hides real changes. Seen in the plans of LUME-89 (PR #17) and LUME-97 (PR #20), and in their applies on main.

Built from: lume-infra terraform/cloudflare.tf; docs/README.md, Files

Integration branch: bug/files-bucket-lifecycle
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A plan with no change in the repo shows no change to cloudflare_r2_bucket_lifecycle.files
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The plans of PR #17 and PR #20 show Cloudflare returning the files bucket's lifecycle rules as "Default Multipart Abort Rule" first, then "Delete pending uploads"; `terraform/cloudflare.tf` lists them the other way round. `rules` is a list in the Cloudflare provider (5.29), so its order counts and the provider has no option to compare it as a set.

- Swap the two rules in `cloudflare_r2_bucket_lifecycle.files` so they are listed in the order Cloudflare returns them. Same rules, same values.
- Check this pull request's own terraform plan: it should show no change to `cloudflare_r2_bucket_lifecycle.files`.
- `docs/README.md`, Files, describes the rules but not their order: no change expected there.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Blocked: waiting for a Cloudflare provider release that handles the empty `condition = {}` on the unused transition and the rule order (cloudflare/terraform-provider-cloudflare#7506). lume-infra PR #35 stays a draft until then.
<!-- SECTION:NOTES:END -->
