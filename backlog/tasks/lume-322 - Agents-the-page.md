---
id: LUME-322
title: 'Agents: the page'
status: In Progress
assignee: []
created_date: '2026-12-18T23:01:45Z'
updated_date: '2026-12-21T13:31:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `pages/agents.md`, `patterns/shell.md` (Settings, `agents`) and `patterns/routing.md`. Designs: `#agents`, `#agents-none`, `#agents-loading`. Disconnect is LUME-323's, so this page has no Disconnect column or dialog yet.

- Bump `@cantilevr/lume-api-client` to the first version with LUME-320's `listAgents` and `identity:agents:list`.
- `identity`: `model/agent.ts` (`Agent`: `id`, `clientName`, `redirectHost`, `personName`, `connectedAt`, `lastUsedAt`) and `mcpAddressOf(apiUrl, origin)`: `VITE_API_URL` resolved against Console's origin, with `/mcp` after it. `api/use-agents.ts`: `loadAgents` for the route's loader and `useAgents`, with `useSuspenseQuery` over Orval's key and function, mapped to the model.
- `identity/pages/agents-page.tsx`: `Page`, `PageHeader` ("Agents", the hint), then `AgentTable` (a `DataTable`: name, returns to, connected by, connected as a date, last used as a date and time) or `NoAgents` (`PageMessage` with the MCP address and Copy). `AgentsSkeleton`: the header and a three-row `DataTableSkeleton`.
- `ui/`: `CopyableField`, a label and a read-only input with Copy at its end, which says "Copied" for 2 seconds (`useCopied`). It goes in `features.md`'s `ui/` table.
- `platform/i18n/formats.ts`: `formattedDate` and `formattedDateTime`, as `language.md` sets them out (26/11/2026, the 24-hour clock).
- Route `settings/agents.tsx`: `needs(identity:agents:list)`, loader `loadAgents`, `pendingComponent: AgentsSkeleton`, the title "Agents · {account} · lume", `place: { section: "settings", page: "agents" }`.
- The shell: Agents after Languages in Settings, only with `identity:agents:list` (`useAccess().can`).
- Tests: the page (list, none, the permission and the nav entry, axe), `AgentTable`, `NoAgents`, `CopyableField` (Copy and Copied), the hook's mapping, `mcpAddressOf`, the formats.
<!-- SECTION:PLAN:END -->
