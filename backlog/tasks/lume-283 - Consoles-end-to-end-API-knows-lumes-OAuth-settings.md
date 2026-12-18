---
id: LUME-283
title: Console's end-to-end API knows lume's OAuth settings
status: Done
assignee: []
created_date: '2026-12-18T22:59:52Z'
updated_date: '2026-12-18T23:38:00Z'
labels:
  - agents
  - console
milestone: m-4
dependencies: []
type: chore
project: lume-console
ordinal: 228000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

lume-api doesn't start without `lume.oauth.issuer` and `lume.oauth.connect-url` once LUME-296 lands (lume-api
`docs/configuration.md`), and Console's end-to-end tests run the API's latest image. They're set first;
an API that doesn't read them yet ignores them.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `e2e/compose.yaml` sets the API's `LUME_OAUTH_ISSUER` to `http://localhost:8080` and `LUME_OAUTH_CONNECTURL` to `https://localhost:4173/connect`, beside its other `LUME_` settings, and the end-to-end tests still pass
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Add `LUME_OAUTH_ISSUER: http://localhost:8080` (the API's published address) and `LUME_OAUTH_CONNECTURL: https://localhost:4173/connect` (the test Console's connect page) to the `api` service's environment in `e2e/compose.yaml`, beside `LUME_WEB_*`. Note them in `docs/patterns/testing.md`'s list of the API's end-to-end settings. Run the end-to-end suite against the latest API image, which ignores them until LUME-296 lands.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The integration branch `cellar/agents` didn't exist; created from `main`.
- `docs/patterns/testing.md` gains a bullet for the two settings, beside the `lume.web.*` one.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/80
<!-- SECTION:FINAL_SUMMARY:END -->
