---
id: LUME-284
title: lume-cellar's end-to-end API knows lume's OAuth settings
status: Done
assignee: []
created_date: '2026-12-18T22:59:55Z'
updated_date: '2026-12-18T23:44:00Z'
labels:
  - agents
  - cellar
milestone: m-4
dependencies: []
type: chore
project: lume-cellar
ordinal: 229000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

lume-api doesn't start without `lume.oauth.issuer` and `lume.oauth.connect-url` once LUME-296 lands (lume-api
`docs/configuration.md`), and lume-cellar's end-to-end tests run the API's latest image. They're set
first; an API that doesn't read them yet ignores them.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `e2e/compose.yaml` sets the API's `LUME_OAUTH_ISSUER` to `http://localhost:8080` and `LUME_OAUTH_CONNECTURL` to `https://console.lume.test/connect`, beside its other `LUME_` settings, and the end-to-end tests still pass
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Set the API's `LUME_OAUTH_ISSUER` (`http://localhost:8080`) and `LUME_OAUTH_CONNECTURL` (`https://console.lume.test/connect`) in `e2e/compose.yaml`, beside its other `LUME_` settings, with a comment like the files settings' saying no test uses them yet: the API needs them to start once LUME-296 lands. `docs/patterns/testing.md` says so beside the files settings. Run the end-to-end tests against the API's latest image, which ignores the settings.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The values follow lume-api's `docs/configuration.md`: the issuer is the API's own address (published on 8080 here), the connect URL Console's page, on the `console.lume.test` host the sign-in URL and allowed origin already use.
- A fresh-context review found nothing to change; its one cosmetic point (the edited paragraph in `docs/patterns/testing.md` wasn't reflowed) is fixed.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/29
<!-- SECTION:FINAL_SUMMARY:END -->
