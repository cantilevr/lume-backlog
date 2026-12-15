---
id: LUME-244
title: Wines and the home show the shared link
status: To Do
assignee: []
created_date: '2026-12-15T00:45:04Z'
labels:
  - cellar
  - console
milestone: m-3
dependencies:
  - LUME-243
type: feature
project: lume-console
ordinal: 202000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Shared catalogue, Console points to the shared link.

Built from lume-console `pages/wines.md` (the line under the title), `pages/home.md` (Cellar's card). Designs: `#wines`, `#wines-no-address`, `#home-cellar`.

Docs to update: doc-4, "Where it's used": Console's shared link.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Under Wines' title and on the home's Cellar card: the link with Copy and Open
- [ ] #2 With no address, "Set the shared link to show your published wines." linking Shared link, or "No shared link yet." for someone who can't set it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
