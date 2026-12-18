---
id: LUME-322
title: 'Agents: the page'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:45Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-320
type: feature
project: lume-console
ordinal: 267000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Agents, Agents in Settings.

Built from lume-console `pages/agents.md`, `patterns/shell.md` (Settings, `agents`), `patterns/routing.md`.
Designs: `#agents`, `#agents-none`, `#agents-loading`.

Bumps the client to the version with "identity: list the connected agents".

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 With `identity:agents:list`, Settings shows Agents after Languages, and the page lists each agent's name, where it returns to, who connected it, when, and when it was last used; without it, neither the entry nor the page opens
- [ ] #2 With none, it says how to connect one: lume's address for agents, `<API URL>/mcp`, with Copy
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
