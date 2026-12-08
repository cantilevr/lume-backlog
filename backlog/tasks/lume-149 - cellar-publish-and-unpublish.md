---
id: LUME-149
title: 'cellar: publish and unpublish'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:07Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-144
type: feature
project: lume-api
ordinal: 124000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Catalogue, Publishing.

Built from `use-cases/publish-wine.md` and `unpublish-wine.md`. Builds `PublishWine`, `UnpublishWine`, `VersionRequest`, `WineStore`'s `publish` and `unpublish`, `WineController`'s `/published` endpoints, `WinePublished` and `WineUnpublished`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `PUT .../published` publishes a wine with a producer, a name, alcohol and a format. Otherwise it's refused with `cellar.wine.incomplete` and `missing`.
- [ ] #2 `DELETE .../published` takes it back to a draft. Doing either twice writes nothing the second time.
- [ ] #3 Publishing or unpublishing from a version that isn't the wine's is refused with `conflict.stale`, and an unknown wine with 404 `cellar.wine.not_found`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
