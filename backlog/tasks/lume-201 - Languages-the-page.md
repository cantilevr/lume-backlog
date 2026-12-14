---
id: LUME-201
title: 'Languages: the page'
status: To Do
assignee: []
created_date: '2026-12-14T19:53:52Z'
labels:
  - console
milestone: m-2
dependencies:
  - LUME-197
type: feature
project: lume-console
ordinal: 160000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Languages, Choose and remove languages.

Built from `docs/pages/languages.md` (without the wines' sentence: C3), `patterns/routing.md` (`/settings/languages`), `patterns/shell.md` (Settings). Designs: `#languages`, `#languages-two`, `#languages-removing`, `#languages-saving`, `#languages-saved`, `#languages-failed`, `#languages-stale`, `#languages-read-only`.

Bumps the client to the version with LUME-197, adding its codes (`languages.required` and `languages.duplicate` in `account`; `language.invalid` is `platform`'s). Settings lists Languages after Details (Shared link comes with Shared catalogue). `LanguagesField` needs shadcn's `Checkbox` and `RadioGroup`, added to `ui/`.

Docs: lume-console `pages/languages.md` (Milestones: Shared link, before it in Settings, comes with Shared catalogue; until Import's streams, Wines and a wine's page show a removal's effect on their next refetch), `patterns/features.md` (`Checkbox` and `RadioGroup` in the `ui/` table).

Docs to update: doc-8, a new section in the shape of doc-4's "Where it's used": Settings > Languages, what the owner does there, and Account details' flow beside it; doc-9, "Main language": the first of an account's languages, shown when a text isn't in the reader's language, and the one carts are sent in.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner ticks English, chooses the main language and saves; the account has both, the main one first, and the page shows them after a reload.
- [ ] #2 The last language ticked can't be unticked; ticking a second makes the first the main one until one is chosen.
- [ ] #3 Unticking a language asks "Remove English?" on Save; Cancel keeps it and saves nothing; Remove saves, and the account then has Portuguese alone. A stale version shows the form's stale alert.
- [ ] #4 Without `account:languages:change`, the page shows the languages as a value, the main one first.
- [ ] #5 An end-to-end test adds English and sees both after a reload.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
