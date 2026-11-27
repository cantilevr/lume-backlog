---
id: LUME-31
title: 'platform: files'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-30
  - LUME-15
type: feature
project: lume-api
ordinal: 31000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/patterns/files.md, modules/platform/files/files.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 signUpload returns a presigned URL at R2's S3 address for a pending key, valid 10 minutes
- [ ] #2 describe reads a file's size and first bytes; FileRules refuses a wrong type or size; copy moves it to its final key
- [ ] #3 delete removes a key and list returns a prefix's files with size and modified time
- [ ] #4 publicUrl is `lume.files.public-base-url` plus the key
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
