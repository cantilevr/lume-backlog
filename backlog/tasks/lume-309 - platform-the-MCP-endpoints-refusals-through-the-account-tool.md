---
id: LUME-309
title: 'platform: the MCP endpoint''s refusals, through the account tool'
status: Done
assignee: []
created_date: '2026-12-18T23:01:07Z'
updated_date: '2026-12-21T00:53:23Z'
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
- [x] #1 Arguments of the wrong type are a tool error `request.field.malformed`, and one the API doesn't know `request.field.unknown`, on the field's path
- [x] #2 An unexpected failure is a tool error `server.error` with the request's `traceId` and no detail, logged once
- [x] #3 `GET` and `DELETE /mcp` answer 405
- [x] #4 A tool call's log line carries `tool`, the tool's name
- [x] #5 An account's agents together over 300 requests a minute get 429 on `/mcp`, with `Retry-After`; another account's agents don't
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
No pull request of its own: LUME-306 (cantilevr/lume-api#127) already built everything this task names, the refusals, the 405s, `LogField.TOOL` and the `AGENTS` limit, and tested it with the fixture tools `TestTools`, as `mcp.md`'s Testing section says, not through `account_get_account`. Closed by hand with the user's agreement.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Delivered by LUME-306 (cantilevr/lume-api#127); no pull request of its own.

- #1, #2: `McpEndpointTest` (arguments that don't read, an unknown argument, a failure answered `server.error` with `traceId` and logged once), through the fixture tools.
- #3: `McpEndpointTest`, `answers anything but a POST 405`.
- #4: `McpEndpointTest` and `GetAccountToolTest`, the request line's `tool`.
- #5: `LimitFilterTest`, an account's agents counted together on `/mcp` and refused with 429, another account's not; `Retry-After` is the same code path as a person's, checked there. Not yet checked end to end with a real agent's token over the limit.

The three test classes pass on `cellar/agents` (40 tests). Docs to update: none.
<!-- SECTION:FINAL_SUMMARY:END -->
