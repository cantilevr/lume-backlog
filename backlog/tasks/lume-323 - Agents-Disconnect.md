---
id: LUME-323
title: 'Agents: Disconnect'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:48Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-322
  - LUME-321
type: feature
project: lume-console
ordinal: 268000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Agents, Agents in Settings.

Built from lume-console `pages/agents.md` (Disconnect, read-only). Designs: `#agents-disconnecting`,
`#agents-read-only`.

Bumps the client to the version with "identity: disconnect an agent".

This task closes the slice. Once the slice lands with the "land milestone" workflow, `deliver` off
(doc-6), check, in production: Claude Code's connection is listed in Settings >
Agents; disconnecting it leaves its next call refused.

Docs to update: doc-46, capability 2: Settings > Agents.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Disconnect, with `identity:agents:disconnect`, asks "Disconnect {{agent}}?" first; once confirmed, the agent leaves the list with "Agent disconnected."
- [ ] #2 A failure shows "Couldn't disconnect the agent. Try again." and keeps it listed; without `identity:agents:disconnect` the list is read-only, with no Disconnect
- [ ] #3 An end-to-end test connects an agent through the API, sees it listed, disconnects it, and sees its token refused
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
