---
id: LUME-307
title: 'platform: the tools'' schemas'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:01Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-306
type: feature
project: lume-api
ordinal: 252000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from `modules/platform/mcp/mcp.md` (Schemas, `ToolSchemasTest`), `modules/platform/web/openapi.md`
(the converters and `ValueSchema` beans it shares). `ToolSchemasTest` checks every tool's input
schema against `openapi.json` as each module's tools arrive.

The class diagram it carries:

```mermaid
classDiagram
  class ToolSchemas {
    <<component>>
    +inputOf(definition) JSON Schema
    +outputOf(definition) JSON Schema
  }
  class ModelConverters
  class ValueSchema {
    <<interface>>
  }
  McpConfig ..> ToolSchemas : each tool's schemas
  ToolSchemas ..> ModelConverters : springdoc's, with the API's own
  ToolSchemas ..> ValueSchema : every bean
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A tool's input and output are JSON Schema with an `object` at the root, every component they refer to copied into their own `$defs`, so every `$ref` resolves inside the schema
- [ ] #2 A tool with no input takes an object with no properties
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
