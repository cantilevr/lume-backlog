---
id: LUME-317
title: 'platform: erasing change history'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:30Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-291
type: feature
project: lume-api
ordinal: 262000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Agents, The connection lives on, and ends cleanly.

Built from `modules/platform/persistence/persistence.md` (Erasing history, `platform.erase_changes`),
`patterns/retention.md`. After LUME-291, whose migration it follows.

The class diagram it carries:

```mermaid
classDiagram
  class ChangeHistory {
    <<interface>>
    +erase(@InAccount account, table, ids) Int
  }
  class JooqChangeHistory
  class erase_changes {
    <<SECURITY DEFINER function>>
    +platform.erase_changes(table_name text, row_ids uuid[]) integer
  }
  JooqChangeHistory ..|> ChangeHistory
  JooqChangeHistory ..> erase_changes
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `ChangeHistory.erase` deletes the current account's change rows of the named table's deleted rows, and answers how many; `lume_app` still can't delete change rows itself
- [ ] #2 It deletes nothing, raising, outside an account, without a running command, for a table the history trigger isn't on (or `platform.command` or `platform.command_change`), or when any of the ids is still a live row of the table
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
