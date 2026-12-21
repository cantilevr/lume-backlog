---
id: LUME-323
title: 'Agents: Disconnect'
status: Done
assignee: []
created_date: '2026-12-18T23:01:48Z'
updated_date: '2026-12-21T14:11:00Z'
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
- [x] #1 Disconnect, with `identity:agents:disconnect`, asks "Disconnect {{agent}}?" first; once confirmed, the agent leaves the list with "Agent disconnected."
- [x] #2 A failure shows "Couldn't disconnect the agent. Try again." and keeps it listed; without `identity:agents:disconnect` the list is read-only, with no Disconnect
- [x] #3 An end-to-end test connects an agent through the API, sees it listed, disconnects it, and sees its token refused
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Client 4.27.0 brings `identity.agent.not_found` (a connection the account doesn't have). Every client code needs a sentence (`test/app/i18n.test.ts`); agreed with the user: "This agent is no longer connected." / "Este agente já não está ligado.", now in `pages/agents.md`'s Text. The page still shows its own toast for it, as for any refusal.
- The account's name for the dialog comes from the route (`useAccount` from `account`'s index), passed as a prop: `identity` can't import `account`, which imports `identity`.
- `PageHeader` takes an optional `titleRef`; only then is its `h1` focusable (`tabIndex={-1}`), so other pages are unchanged. `DataTable`'s `Column` gains `isHeaderHidden`, for Disconnect's column (the design's `sr-only` header).
- Focus after a disconnect: the neighbour (next, else previous) is read when Disconnect is clicked, kept with the asked agent; once the dialog closes, `ConfirmDialog`'s `focusOnClose` focuses its button, else the title. On Cancel or a failure, nothing is set, so `ConfirmDialog` gives focus back to the row's Disconnect.
- A 403 `access.denied` shows only the access handler's toast, as a wine's Remove does; `pages/agents.md` now says so.
- `useDisconnectAgent` drops the row from the cache, then invalidates the list without waiting for it, so the dialog closes as soon as the API answers.
- `AgentTable` takes one optional `disconnect: { onClick, buttonRef }`: without it, the table is read-only.
- Review (fresh reviewer, all points settled): testing.md's end-to-end list names the new flow; a page test for the 404 refusal, sending a trace id, shows no reference; one `disconnect` prop; the neighbour computed on click, so a row that left on a refetch doesn't send focus to the first row. `onConfirm`'s `asked &&` stays: `asked` outlives the dialog so its title doesn't empty while it closes, and the guard only narrows the type.
- `e2e/support/agents.ts`: `authorizeUrl` now returns `{ url, verifier }`; `exchangeCode` and `mcpStatusWith` (a legacy `initialize` to `/mcp` with the bearer token). `testing.md` describes them.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/85
<!-- SECTION:FINAL_SUMMARY:END -->
