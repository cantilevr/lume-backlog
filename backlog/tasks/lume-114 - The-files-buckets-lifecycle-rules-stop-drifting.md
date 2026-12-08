---
id: LUME-114
title: The files bucket's lifecycle rules stop drifting
status: To Do
assignee: []
created_date: '2026-12-06T17:05:55Z'
updated_date: '2026-12-08T17:27:03Z'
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
