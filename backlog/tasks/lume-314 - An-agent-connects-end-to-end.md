---
id: LUME-314
title: An agent connects, end to end
status: To Do
assignee: []
created_date: '2026-12-18T23:01:22Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-309
  - LUME-313
type: feature
project: lume-api
ordinal: 259000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `testing.md` (a test connects with the MCP Java SDK's own client, through every step
from the 401 to a tool call), `modules/platform/mcp/mcp.md` (Testing). Console's part is played by the
test.

This task closes the slice. Once the slice lands with the "land milestone" workflow, `deliver` off
(doc-6), check, in production: Claude Code, given
`https://api.lumeserve.com/mcp`, opens the connect page, you sign in from the email's link, allow it,
and it reads the account. Refresh tokens come in slice 2, so after an hour it has to connect again.

Docs to update: doc-46, Connecting: as built; doc-5, the API: the MCP server and lume's OAuth server.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The MCP Java SDK's client, given only `<issuer>/mcp`, finds the metadata, registers, is allowed, exchanges the code and calls `account_get_account`
- [ ] #2 The same with a client named by a metadata document, served to the API through the test's fake fetcher
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
