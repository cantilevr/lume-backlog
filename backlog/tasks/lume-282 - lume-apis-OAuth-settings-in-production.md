---
id: LUME-282
title: lume-api's OAuth settings in production
status: To Do
assignee: []
created_date: '2026-12-18T22:59:49Z'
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
- [ ] #1 `environments/production/lume-api/values.yaml` sets `lume.oauth.issuer` to `https://api.lumeserve.com` and `lume.oauth.connect-url` to `https://console.lumeserve.com/connect`
- [ ] #2 `docs/README.md`'s lume-api configuration table lists both among the settings from `values.yaml`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
