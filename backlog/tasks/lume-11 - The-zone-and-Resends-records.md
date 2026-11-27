---
id: LUME-11
title: The zone and Resend's records
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-9
type: chore
project: lume-infra
ordinal: 11000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-5 Infrastructure
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Cloudflare's zone settings for lumeserve.com are in Terraform, with SSL set to Full (strict)
- [ ] #2 Resend's DNS records are in Terraform, their values as variables taken from Resend, and Resend shows the domain verified
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
