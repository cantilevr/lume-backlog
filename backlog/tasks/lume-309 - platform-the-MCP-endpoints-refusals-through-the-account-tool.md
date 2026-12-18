---
id: LUME-309
title: 'platform: the MCP endpoint''s refusals, through the account tool'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:07Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-308
type: feature
project: lume-api
ordinal: 254000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from `modules/platform/mcp/mcp.md` (the endpoint, A call, its failures),
`modules/platform/observability/logging.md` (`LogField.TOOL`), `modules/platform/limits/limits.md`
(`AGENTS`). The design has no test tool, so these are checked through `account_get_account`, the first
tool.

The class diagram it carries:

```mermaid
classDiagram
  class ToolCalls {
    <<component>>
    +call(name, arguments) ToolResult
  }
  class LogField {
    <<enum>>
    TOOL
  }
  ToolCalls ..> ObjectMapper : reads the arguments
  ToolCalls ..> Problems : request.field.*, server.error
  ToolCalls ..> LogField : the tool's name
  LimitFilter ..> RateLimits : AGENTS, by account
```

The sequence is `mcp.md`'s, A call.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Arguments of the wrong type are a tool error `request.field.malformed`, and one the API doesn't know `request.field.unknown`, on the field's path
- [ ] #2 An unexpected failure is a tool error `server.error` with the request's `traceId` and no detail, logged once
- [ ] #3 `GET` and `DELETE /mcp` answer 405
- [ ] #4 A tool call's log line carries `tool`, the tool's name
- [ ] #5 An account's agents together over 300 requests a minute get 429 on `/mcp`, with `Retry-After`; another account's agents don't
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
