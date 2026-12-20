---
id: LUME-306
title: 'platform: the MCP server'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:59Z'
updated_date: '2026-12-20T12:14:45Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-304
type: feature
project: lume-api
ordinal: 251000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from `modules/platform/mcp/mcp.md` (the endpoint, the tools, a call, testing),
`patterns/agents.md`, `modules/platform/observability/logging.md` (`LogField.TOOL`),
`modules/platform/web/openapi.md` (`/mcp` out of the spec). The MCP Java SDK's stateless server over
`mcp-spring-webmvc`, without Spring AI. Tools' schemas come in LUME-307; a call through a real token is
checked with the first tool (LUME-308). `McpTest.callTool(name, arguments, token)` is built here, for the
modules' tool tests.

LUME-304 left a stand-in at `/mcp`: the test fixture `AgentCallController` maps `POST /mcp`, so
`AgentChainTest` could see the agent's actor before the server existed. This task removes that
mapping and moves `AgentChainTest`'s `/mcp` tests onto the real endpoint (the agent's actor is then
seen through the first tool, LUME-308), so no test imports a controller that answers `/mcp` in the
server's place, and identity's `testing.md` says so.

The class diagram it carries:

```mermaid
classDiagram
  class McpConfig {
    <<configuration>>
    +mcpServer(registry, calls)
    +mcpRoutes(server)
  }
  class ToolDeclarations {
    <<interface>>
    +List~ToolDefinition~ tools
  }
  class ToolDefinition {
    +String name
    +String title
    +String description
    +KClass input
    +KClass output
    +KClass sends
    +ToolHints hints
    +call(input) Any
  }
  class ToolHints {
    +Boolean readOnly
    +Boolean destructive
    +Boolean idempotent
  }
  class NoInput {
    <<object>>
  }
  class ToolRegistry {
    <<component>>
    +find(name) ToolDefinition?
    +listFor(account) List~ToolDefinition~
  }
  class ToolCalls {
    <<component>>
    +call(name, arguments) ToolResult
  }
  class ToolResult {
    <<sealed>>
    Answered(structured)
    Refused(problem)
  }
  ToolRegistry --> "*" ToolDeclarations
  ToolRegistry ..> UseCaseRoutes : each tool's permission
  ToolRegistry ..> PermissionCatalogue : open to agents
  ToolRegistry ..> ProductGate : the account's products
  McpConfig ..> ToolRegistry
  McpConfig ..> ToolCalls
  ToolCalls ..> CurrentCall : a fresh command id
  ToolCalls ..> Problems
  ToolCalls ..> ToolResult
```

The sequence is `mcp.md`'s, A call.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The API doesn't start when two tools share a name, or a tool's name isn't lowercase words joined by `_` starting with its module's key
- [ ] #2 The API doesn't start when a tool sends a command or query with no use case, or whose permission isn't open to agents
- [ ] #3 The API doesn't start when a read-only tool sends a command, or a tool that isn't read-only sends a query
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
