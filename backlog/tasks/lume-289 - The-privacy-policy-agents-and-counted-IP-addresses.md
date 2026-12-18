---
id: LUME-289
title: 'The privacy policy: agents and counted IP addresses'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:10Z'
updated_date: '2026-12-18T23:52:00Z'
labels:
  - site
  - agents
milestone: m-4
dependencies: []
type: feature
project: lume-site
ordinal: 234000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

Built from lume-site `pages/privacy.md` (What we hold, and why; How long), doc-20 "Before Agents". The
only customer is the test account, so the change isn't emailed ahead.

Docs to update: doc-20, "Before Agents": done.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `/pt/privacy` and `/en/privacy` list, under What we hold, the agents a customer connects (on performing the contract) and the IP addresses counted only in memory against the rate limits (on legitimate interest)
- [ ] #2 How long gives each one's retention as `pages/privacy.md` words it
- [ ] #3 Each shows the date it last changed
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/pages/privacy.md` (What we hold, and why; How long) and doc-20, "Before Agents":

- `src/content/legal/{pt,en}/privacy.md`, What we hold: two rows. The agents a customer connects, with when each was connected and last used, for letting each act in lume for whoever connected it, on performing the contract. The IP address of whoever calls lume's API without signing in, counted only in memory to limit how many calls one address makes, never stored or logged, on legitimate interest. The sentence on legal bases follows: customers' rows, their agents included, on the contract; the IP addresses and mail on legitimate interest.
- How long: a connected agent, 30 days after it's disconnected or goes 30 days unused; its requests to connect and expired tokens, a day; a counted IP address, two minutes after its last call, two hours after it last registered an agent.
- `updated` becomes 2026-12-18 in both languages.
- `e2e/privacy.spec.ts`: What we hold's and How long's tables, by their rows (the first cell's count and each row's legal basis), as the device table is checked; no test reads the prose (`docs/patterns/testing.md`), which the user reviews. `docs/patterns/testing.md` names the new checks.
- `docs/pages/privacy.md` already describes this (PR #13, on `main`); it's merged in from `main`, since `cellar/agents` was cut before it.
<!-- SECTION:PLAN:END -->
