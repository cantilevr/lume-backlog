---
id: LUME-306
title: 'platform: the MCP server'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:59Z'
updated_date: '2026-12-20T14:06:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `modules/platform/mcp/mcp.md` (the endpoint, the tools, a call, testing), `patterns/agents.md`, `observability/logging.md` (`LogField.TOOL`), `web/openapi.md` (`/mcp` out of the spec), and identity's `security.md` and `testing.md`.

- **The SDK.** `io.modelcontextprotocol.sdk:mcp-core` and `mcp-json-jackson3` 2.2.1, with `org.springframework.ai:mcp-spring-webmvc` 2.1.1 (the transports moved there in SDK 1.0; still no Spring AI starter).
- **Both protocol eras, agreed with the user.** Clients in use today (claude.ai connectors, Cursor, VS Code, Gemini CLI) may still speak only the `initialize`-era protocol, so `/mcp` answers both: a request carrying 2026-07-28's `Mcp-Method` header goes to the SDK's 2026-07-28 server (`io.modelcontextprotocol.modern`), with `tools/list` marked `cacheScope` private and `ttlMs` 5 minutes; any other POST goes to the SDK's legacy stateless server (2025-11-25 and earlier; no cache hints). Any other method is 405 with `Allow: POST`. Both servers are named `lume` with the API's version, offer tools only, and share one `ToolRegistry` and one `ToolCalls`, so a tool is written once.
- **Platform `mcp` package.** `ToolDeclarations`, `ToolDefinition` (name, title, description, input, output, sends, hints, call), `ToolHints`, `NoInput`, `ToolResult` (`Answered`, `Refused`).
- **`ToolRegistry`.** Collects every `ToolDeclarations` bean; refuses to start on a shared name, a name that isn't lowercase words joined by `_` starting with its `sends` use case's module key, a `sends` with no use case or whose permission isn't open to agents, a read-only tool sending a command, or a tool that isn't read-only sending a query. `listFor(account)`: base modules' tools always, a product's only while `ProductGate` says it's on, sorted by name.
- **`ToolCalls`.** Fails loudly on a non-agent actor; puts `tool` in the log context (`LogField.TOOL`); reads the arguments with the API's `JsonMapper` into the input type, a failure answered as `request.malformed` / `request.field.malformed` / `request.field.unknown` as for a body; binds `CurrentCall` with a fresh UUIDv7 command id; calls the tool. A `Refusal` (or `InvalidValue`) becomes the endpoint's problem details; any other failure is logged once and answered `server.error` with the `traceId`. The refusal-to-problem mapping moves from `ProblemHandler` into `Problems`, so both use one.
- **`McpConfig`.** Builds both servers and the one router. The SDK's own argument and output schema checks and its Origin check are off: `ToolCalls` reads the arguments, and the agents' chain owns CORS. Until LUME-307 brings `ToolSchemas`, a tool's input schema is a bare object and it gives no output schema (agreed with the user).
- **Identity.** `AgentCallController` loses its `/mcp`; `AgentChainTest`'s `/mcp` tests run against the real endpoint (the actor itself is seen through the first tool, LUME-308).
- **Testing.** `McpTest` in `platform.testing`, beside `WebTest`: `callTool(name, arguments, token)` and `listTools(token)` over the 2026-07-28 protocol. A fixture `TestTools` in the test module. `ToolRegistryTest` for the criteria; endpoint tests for both eras, `tools/list`, a call, a refusal, an unknown tool, malformed arguments, 405, and the request's log line.
- **Docs.** `mcp.md` (both eras, the diagram), `logging.md`, identity's `testing.md`, `platform/README.md` as needed.
<!-- SECTION:PLAN:END -->
