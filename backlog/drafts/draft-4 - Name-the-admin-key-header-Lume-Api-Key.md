---
id: DRAFT-4
title: Name the admin key header Lume-Api-Key
status: Draft
assignee: []
created_date: '2026-12-03T01:15:52Z'
labels: []
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The admin endpoints take their key in `X-Api-Key` (lume-api `AdminCalls`, the admin spec's `adminKey` scheme, lume-cli's doc). lume's other headers are `Lume-Trace-Id` and `Lume-Occurred-At`, and RFC 6648 retires the `X-` prefix. Nothing calls the admin endpoints yet, so renaming it to `Lume-Api-Key` is cheapest now: lume-api's code, spec and identity docs, and lume-cli's doc (doc-10).
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
