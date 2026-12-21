---
id: LUME-323
title: 'Agents: Disconnect'
status: In Progress
assignee: []
created_date: '2026-12-18T23:01:48Z'
updated_date: '2026-12-21T13:52:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `pages/agents.md` (Disconnect, its states, its text), `patterns/data.md`, `patterns/access.md`, `patterns/errors.md`, `patterns/accessibility.md` and `patterns/testing.md`. Designs: `#agents-disconnecting`, `#agents-read-only`.

- Bump `@cantilevr/lume-api-client` to the version with LUME-321's `disconnectAgent` and `identity:agents:disconnect` (4.27.0, being released from lume-api's `cellar/agents`).
- `identity/api/use-disconnect-agent.ts`: `useDisconnectAgent(accountId)`, through `useAction` with `permissionOf.disconnectAgent`; `onDone` drops the row from `useAgents`' cache and invalidates the list so it loads again.
- `AgentTable`: a last column, its header only for screen readers, with an outline, small Disconnect per row, only when `can("identity:agents:disconnect")`; without it the table is as today (read-only). `DataTable`'s `Column` gains a hidden header for it.
- `AgentsPage`: the `ConfirmDialog` naming the agent ("Disconnect {{agent}}?", the body naming the account), destructive Disconnect and Cancel, waiting while pending with the spinner after `useDelayedPending`. Done: toast "Agent disconnected.", focus to the next row's Disconnect, else the previous one's, else the page's title (`PageHeader` gains a `titleRef`, its `h1` focusable, as `CardPage`'s). Failed (no answer, 5xx, any refusal): the dialog closes, toast "Couldn't disconnect the agent. Try again." with the reference, the row stays, focus back to its Disconnect. A 403 `access.denied` is left to the access handler's toast, as a wine's Remove does.
- Text: `disconnect`, `disconnectTitle`, `disconnectBody`, `agentDisconnected`, `disconnectFailed` in `identity`'s messages, pt and en; `cancel` if `identity` lacks one.
- Tests (jsdom): the column and the button with and without the permission; asking first, naming the agent; Cancel; confirming drops the row, toasts, and moves focus (next, previous, title); a failure's toast with the reference and the row kept; the pending state; axe with the dialog open.
- End to end (`e2e/agents.spec.ts`): register an agent, allow it on the connect page, exchange its code for a token at `/oauth/token` (the PKCE verifier now kept by `e2e/support/agents.ts`), see the token accepted on `/mcp`, open Settings > Agents and see it listed, disconnect it, and see the same token refused with 401. `testing.md` describes the new helper.
- Docs: `features.md` (identity's new file, `DataTable`'s hidden header, `PageHeader`'s title ref), `pages/agents.md` if anything moves.
<!-- SECTION:PLAN:END -->
