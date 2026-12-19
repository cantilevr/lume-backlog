---
id: LUME-290
title: The edges in production, by you
status: Done
assignee: []
created_date: '2026-12-18T23:00:13Z'
updated_date: '2026-12-19T00:45:09Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-282
  - LUME-283
  - LUME-284
  - LUME-285
  - LUME-286
  - LUME-287
  - LUME-288
  - LUME-289
type: chore
project: lume-infra
ordinal: 235000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

This task closes the slice. Its checks follow landing the slice with the "land milestone" workflow,
`deliver` off (doc-6), so main moves forward, Terraform applies the edge rule and Argo CD the network
policy and lume-api's version.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A burst of 400 requests in a few seconds from one address gets Cloudflare's 429, and a call to `api.lumeserve.com` with no browser, as an agent makes, isn't challenged
- [x] #2 A pod started in the `default` namespace can't reach lume-api; Console and lume-cellar still work, lume-api's probes pass and Alloy still scrapes its metrics
- [x] #3 lumeserve.com's terms carry the agent clause, and its privacy policy the agents and counted IP addresses
- [x] #4 One address sending over 120 requests a minute to `api.lumeserve.com`, signed out, gets lume-api's 429 `request.too_many` with `Retry-After`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->
