---
id: LUME-288
title: 'The terms: an agent is the customer''s'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:07Z'
labels:
  - site
  - agents
milestone: m-4
dependencies: []
type: feature
project: lume-site
ordinal: 233000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

Built from lume-site `pages/terms.md` (the agent clause), doc-20 "Before Agents". The only customer is
the test account, so the change isn't emailed 30 days ahead.

Docs to update: doc-20, "Before Agents": done.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `/pt/terms` and `/en/terms` carry the agent clause as `pages/terms.md` words it: a customer who connects an agent is responsible for what it reads and does, and for the AI provider it sends that to; What we provide names the address through which the customer's own agents work in lume
- [ ] #2 Each shows the date it last changed
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
