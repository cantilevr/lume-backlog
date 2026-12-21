---
id: LUME-334
title: 'platform: the tools'' schemas reach production'
status: Done
assignee: []
created_date: '2026-12-21T19:14:54Z'
updated_date: '2026-12-21T19:36:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-307
type: bug
project: lume-api
ordinal: 277500
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Found by LUME-333: in production, every tool's input schema is a bare `{"type": "object"}`, so Claude and Claude Code send each argument as a string, and every `cellar_add_wine` and `cellar_add_wines` call is refused with `request.field.malformed`.

The `Dockerfile`'s build stage copies only `src/main` and the Gradle files, not `mcp-tools.json` at the repository's root. `processResources`' `from("mcp-tools.json")` skips the missing file without an error, so the jar has no schemas, and `ToolSchemas` gives each tool `UNWRITTEN`. Tests run from the repository, where the file is there, so none caught it.

The fix:

- The `Dockerfile` copies `mcp-tools.json` into the build stage.
- lume-api refuses to start when a registered tool has no schema in any `mcp-tools.json`, naming the tools and saying to run `./gradlew test -PwriteMcpTools`. The one exception is while `-PwriteMcpTools` writes them (`lume.tools.write`), so `ToolSchemasTest` can still start the app and write a new tool's schema.

No structure changes; the sequence is platform `mcp.md`'s.

Docs to update: none. lume-api's own `docs/modules/platform/mcp/mcp.md` (Schemas: "A tool the files don't hold yet is given a bare object…") changes in this task's pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The image built from the `Dockerfile` answers `tools/list` with each tool's input and output schemas from `mcp-tools.json`, not a bare object
- [x] #2 lume-api refuses to start when a registered tool has no schema in any `mcp-tools.json`, and the failure names the tools
- [x] #3 `./gradlew test -PwriteMcpTools` still writes the schema of a tool the file doesn't hold yet
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `Dockerfile`: the build stage copies `mcp-tools.json` beside the Gradle files, so `processResources` puts it in the jar.
- `ToolSchemas` takes every `ToolDefinition` and `lume.tools.write` (`@Value`, default false). At startup it refuses to start when a tool has no schemas in any `mcp-tools.json` on the classpath, naming the tools, sorted, and saying to run `./gradlew test -PwriteMcpTools`; unless `lume.tools.write` is true, when an unwritten tool still gets the bare object, so `ToolSchemasTest` can start the app and write it.
- Tests: a unit test of `ToolSchemas` built from the classpath's files, with a tool no file holds: refused, naming it; and taken while writing.
- `docs/modules/platform/mcp/mcp.md`, Schemas (and the class diagram): the refusal replaces "A tool the files don't hold yet is given a bare object".
- The image: CI's `image` job already starts the built image (`scripts/check-image.sh`), so with the startup check, an image without the file fails CI.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `ToolSchemas` takes the tool beans through an `ObjectProvider<ToolDefinition<*>>`, not `ToolRegistry`: the same set, and the unit test needn't build use case routes, a permission catalogue and a product gate to list names.
- With the old `Dockerfile` and this code, `scripts/check-image.sh` fails: the app refuses to start naming all ten tools. So CI's `image` job now catches a jar without the file.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/149
<!-- SECTION:FINAL_SUMMARY:END -->
