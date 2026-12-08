---
id: LUME-140
title: The wine's fields
status: To Do
assignee: []
created_date: '2026-12-08T15:25:45Z'
updated_date: '2026-12-08T15:26:58Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-139
  - LUME-134
type: feature
project: lume-console
ordinal: 115000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/patterns/forms.md` and `docs/patterns/features.md`. Builds: - the fields `ComboboxField`, which starts as a plain input (LUME-160 rebuilds it on `ui/Combobox`), `TagsField` on a `TagInput`, `NumberField` and `TranslatedField` (one language, a plain field); - shadcn's `Textarea`.

No page uses the fields yet, so this task has component tests, covering each state in both languages, not an end-to-end test.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Each field shows its value, takes typing, and shows an error from its path (`grapes`, `alcohol`).
- [ ] #2 `NumberField` takes a decimal comma or point, and `TagsField` adds and removes chips.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
