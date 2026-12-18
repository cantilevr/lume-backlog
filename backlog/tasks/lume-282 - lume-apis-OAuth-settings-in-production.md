---
id: LUME-282
title: lume-api's OAuth settings in production
status: Done
assignee: []
created_date: '2026-12-18T22:59:49Z'
updated_date: '2026-12-18T23:37:00Z'
labels:
  - agents
milestone: m-4
dependencies: []
type: chore
project: lume-infra
ordinal: 227000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

Built from lume-api `docs/configuration.md` (`lume.oauth.issuer`, `lume.oauth.connect-url`) and
`modules/identity/web.md` (`OAuthIssuer`: the API doesn't start without both). They're set before the
API reads them, so the version that does (LUME-296) starts in production.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `environments/production/lume-api/values.yaml` sets `lume.oauth.issuer` to `https://api.lumeserve.com` and `lume.oauth.connect-url` to `https://console.lumeserve.com/connect`
- [x] #2 `docs/README.md`'s lume-api configuration table lists both among the settings from `values.yaml`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- In `environments/production/lume-api/values.yaml`'s `config`, set `lume.oauth.issuer: https://api.lumeserve.com` and `lume.oauth.connect-url: https://console.lumeserve.com/connect`, the production values in lume-api's `docs/configuration.md`. The chart turns them into `LUME_OAUTH_ISSUER` and `LUME_OAUTH_CONNECTURL`.
- Add both to `docs/README.md`'s lume-api configuration table, in the `values.yaml` row.
- Check with `helm template` that the Deployment gets both variables.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `helm template charts/lume-api -f environments/production/lume-api/values.yaml` renders `LUME_OAUTH_ISSUER=https://api.lumeserve.com` and `LUME_OAUTH_CONNECTURL=https://console.lumeserve.com/connect` on the API's container.
- lume-api 4.15.2, live now, doesn't read either; Spring ignores the unused variables, so the API restarts with them unchanged until LUME-296's version ships.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-infra/pull/49
<!-- SECTION:FINAL_SUMMARY:END -->
