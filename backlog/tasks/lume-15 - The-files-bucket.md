---
id: LUME-15
title: The files bucket
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-10
type: chore
project: lume-infra
ordinal: 15000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-infra docs/README.md Files; lume-api docs/patterns/files.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The R2 bucket `lume-files` is in Terraform, public at files.lumeserve.com, its custom domain
- [ ] #2 Its CORS rule allows uploads from app.lumeserve.com; a lifecycle rule deletes what is under pending/ after a day
- [ ] #3 Terraform writes its keys into `lume-api-terraform`; values.yaml gets the bucket, R2's S3 address and `lume.files.public-base-url`; R2's S3 address is a Terraform output
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
