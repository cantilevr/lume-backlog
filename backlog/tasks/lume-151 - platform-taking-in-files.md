---
id: LUME-151
title: 'platform: taking in files'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:12Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-149
type: feature
project: lume-api
ordinal: 126000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Catalogue, Photos.

Built from `modules/platform/files/files.md` (`FileIntake`, public only; visibility comes with Import). Builds `FileIntake` (`prepareUpload`, `accept`, `unused`, `delete`, `publicUrl`), and `FileRules.notUploaded`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `prepareUpload` refuses a declared type or size the rules don't allow, and signs a pending key for 10 minutes.
- [ ] #2 `accept` refuses a key outside the account's pending prefix, a missing file, or one replaced while it was checked. It copies the file under the module's prefix as its real type.
- [ ] #3 `unused` answers the files under a prefix that aren't current and were written a day or more ago.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
