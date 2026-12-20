---
id: LUME-306
title: 'platform: the MCP server'
status: Done
assignee: []
created_date: '2026-12-18T23:00:59Z'
updated_date: '2026-12-20T14:48:00Z'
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
- [x] #1 The API doesn't start when two tools share a name, or a tool's name isn't lowercase words joined by `_` starting with its module's key
- [x] #2 The API doesn't start when a tool sends a command or query with no use case, or whose permission isn't open to agents
- [x] #3 The API doesn't start when a read-only tool sends a command, or a tool that isn't read-only sends a query
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before building:

- **Both protocol eras.** The SDK's 2026-07-28 server rejects the old `initialize` handshake, and the clients agents use today (claude.ai and Desktop custom connectors, Cursor, VS Code, Gemini CLI) may still speak only that. So `/mcp` routes on the `Mcp-Method` header, which 2026-07-28 requires and earlier revisions never send. `mcp.md`'s protocol paragraph now says so.
- **Schemas before LUME-307.** Every tool's input schema is `{"type": "object"}`, with no output schema; `mcp.md`'s Schemas section says so until `ToolSchemas` replaces it.

Found and decided while building:

- **The SDK's transports moved.** Since SDK 1.0 the Spring transports live in `org.springframework.ai:mcp-spring-webmvc` (2.1.1, on `mcp-core` 2.2.1). Spring AI's starter still isn't used.
- **SDK checks turned off.** The SDK checks a call's arguments (and output) against the tool's schemas before the handler runs, answering its own "Invalid arguments" text. That's off, with a validator that accepts everything, so `ToolCalls` reads the arguments with the API's `JsonMapper` and answers the API's codes, as `mcp.md` says. Its `Origin` check is off too, since the agents' chain owns CORS and lets any origin call `/mcp`.
- **The legacy server's list.** Its tools are fixed when it's built, so it holds every tool and a tool filter hides, per request, those `ToolRegistry.listFor(account)` leaves out. The 2026-07-28 server asks a repository on each request.
- **Threading.** Both servers run a call on the request's own thread (the 2026-07-28 transport's `handleBlocking`, the legacy server's `immediateExecution`), so `CurrentCall`, a `ScopedValue`, and the MDC are what `CallFilter` bound.
- **The server's version** is the OpenAPI spec's, now `OpenApiConfig.VERSION`.
- **Refusals.** `ProblemHandler`'s refusal-to-problem mapping, and its mapping of a body that doesn't read, moved into `Problems` (`of(refusal)`, `of(InvalidValue)`, `unreadable`, `malformed`), so `ToolCalls` answers exactly the endpoint's problem. `ToolCalls` stamps the problem as `ProblemStamp` does, so the request's line carries the refusal's `code` though the status is 200. A `TryLater` keeps `retryAfter`, in whole seconds, in `params`, as `mcp.md` says.
- **An unknown tool** on 2026-07-28 is a JSON-RPC `-32602` with HTTP 400, the SDK's mapping.
- **Where the server's tests live.** A real agent's token needs `identity`, which `platform`'s tests never import, so `McpEndpointTest` sits beside `AgentChainTest` in `identity`. It calls fixture tools, `TestTools`, which send `TestUseCases`' commands and are open to agents through `DeclaredTestPermissions`. `AgentChainTest` now sees the agent's actor through the fixture tool `account_add_widget`, not a controller.

Review (a fresh reviewer, two rounds, every point settled):

- **Fixed: a legacy `tools/list` read the account once per tool, per product tool.** `listFor` now asks `ProductGate` once per product, and the legacy server works out its visible tools once per request (a `lazy` set in the transport context, evaluated on the request's thread).
- Fixed: tests for a call carrying an `Origin` header, and for the legacy tool entry, an answer and an unknown tool. `mcp.md`'s Testing sentence now names what each revision's tests cover.
- Fixed: legacy annotations carry no `title`, as the 2026-07-28 ones don't. The legacy transport and server are built inside `mcpRoutes`, so there are no unused beans. One JSON mapper per bean, not one per tool. The cache hints are set in one place. `mcp.md`'s sequence answers an unknown tool before `ToolCalls`, and says why both servers must run on the request's thread.
- Kept, and the reviewer agreed: `ToolCalls.call(name, arguments)` still looks the tool up by name, as `mcp.md` documents, rather than taking the definition.
- Left open, optional per the reviewer: no test pins that a legacy list runs `listFor` once per request rather than once per tool. A counting `ProductGate` here would also need `TestGates`, which replaces `identity`'s permission gate the agent relies on.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/127
<!-- SECTION:FINAL_SUMMARY:END -->
