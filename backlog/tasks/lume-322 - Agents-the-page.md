---
id: LUME-322
title: 'Agents: the page'
status: Done
assignee: []
created_date: '2026-12-18T23:01:45Z'
updated_date: '2026-12-21T13:50:00Z'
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
- [x] #1 With `identity:agents:list`, Settings shows Agents after Languages, and the page lists each agent's name, where it returns to, who connected it, when, and when it was last used; without it, neither the entry nor the page opens
- [x] #2 With none, it says how to connect one: lume's address for agents, `<API URL>/mcp`, with Copy
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `pages/agents.md`, `patterns/shell.md` (Settings, `agents`) and `patterns/routing.md`. Designs: `#agents`, `#agents-none`, `#agents-loading`. Disconnect is LUME-323's, so this page has no Disconnect column or dialog yet.

- Bump `@cantilevr/lume-api-client` to 4.26.0, the first with LUME-320's `listAgents` and `identity:agents:list`.
- `identity`: `model/connected-agent.ts` (`ConnectedAgent`: `id`, `clientName`, `redirectHost`, `personName`, `connectedAt`, `lastUsedAt`) and `mcpAddressOf(apiUrl, origin)`: `VITE_API_URL` resolved against Console's origin, with `/mcp` after it. `api/use-agents.ts`: `loadAgents` for the route's loader and `useAgents`, with `useSuspenseQuery` over Orval's key and function, mapped to the model.
- `identity/pages/agents-page.tsx`: `Page`, `PageHeader` ("Agents", the hint), then `AgentTable` (a `DataTable`: name, returns to, connected by, connected as a date, last used as a date and time) or `NoAgents` (`PageMessage` with the MCP address and Copy). `AgentsSkeleton`: the header and a three-row `DataTableSkeleton`.
- `ui/`: `CopyableField`, a label and a read-only input with Copy at its end, which says "Copied" for 2 seconds (`useCopied`). It goes in `features.md`'s `ui/` table.
- `platform/i18n/formats.ts`: `formattedDate` and `formattedDateTime`, as `language.md` sets them out (26/11/2026, the 24-hour clock).
- Route `settings/agents.tsx`: `needs(identity:agents:list)`, loader `loadAgents`, `pendingComponent: AgentsSkeleton`, the title "Agents · {account} · lume", `place: { section: "settings", page: "agents" }`.
- The shell: Agents after Languages in Settings, only with `identity:agents:list` (`useAccess().can`).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Dates: `language.md` said "i18next's `Intl` formatting". Agreed with the user to format through `platform/i18n`'s `formattedDate` and `formattedDateTime`, beside `formattedNumber` and `formattedMoney`. `language.md` now names them, and they show in the browser's time zone. They use explicit parts (`2-digit` day and month, `numeric` year), because `dateStyle: "short"` gives a two-digit year in `pt-PT`. The design's mock writes "17 Dec 2026"; the doc's 26/11/2026 wins.
- `mcpAddressOf` takes `VITE_API_URL` as optional, as `env.d.ts` types it: with none, the client calls Console's own origin, so the address is `<origin>/mcp`.
- "Returns to" is muted, as in the design: `DataTable`'s `Column` gained `isMuted`.
- Review (fresh reviewer, all points settled): the model is `ConnectedAgent`, as `features.md` already named it; the Settings entry's tests live in `shell-nav.test.tsx`; Copy and Copied are `CopyableField`'s, and `pages/agents.md`'s States name their owners; `features.md`'s `i18n/` line lists every formatter.
- Two existing tests in `shell-nav.test.tsx` checked a link's active mark right after the address changed. They failed under load in a full run, and pass alone with or without this change. They now wait for the mark, as the Shared link test beside them already did.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/84
<!-- SECTION:FINAL_SUMMARY:END -->
