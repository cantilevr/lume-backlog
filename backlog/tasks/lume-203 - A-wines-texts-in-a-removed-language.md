---
id: LUME-203
title: A wine's texts in a removed language
status: To Do
assignee: []
created_date: '2026-12-14T19:53:57Z'
labels:
  - cellar
  - console
milestone: m-2
dependencies:
  - LUME-202
  - LUME-200
type: feature
project: lume-console
ordinal: 162000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Languages, Choose and remove languages.

Built from `docs/pages/add-wine.md` (a text kept in a removed language; `listing.language.unused`), `docs/pages/wine.md`, `patterns/forms.md` (`TranslatedField`, `FormatsField`'s duplicate check).

A request carries the account's languages only (`add-wine.md`): today `withText` keeps a removed language's text in the value, so it is left out of what's sent, or the API refuses it with `listing.language.unused`; the API keeps it, hidden. `FormatsField`'s duplicate check compares labels in the account's languages only, as the API does (listing `domain.md` lines 131-135), so two formats told apart only by a hidden label are refused before sending, on the row, rather than by the API on `offers`.

This task closes slice 1. Check, in production: an owner adds English in Settings > Languages, makes it the main one, and Add a wine shows a PT and EN switch, English first; a published wine named only in English, after English is removed, is a draft in Wines.

Docs: lume-console `patterns/forms.md` (where a removed language's text is left out of the request; the duplicate check's languages).

Docs to update: doc-4, Cellar's module: a wine back to drafts when its only name's language goes.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A wine named in English, after English is removed, doesn't show its English name and saves without a refusal; adding English back shows it again.
- [ ] #2 `listing.language.unused` (another owner removed a language while the form was open) reloads the account, the fields drop that language, and the sentence shows under the field it was on.
- [ ] #3 Two formats whose labels differ only in a removed language are refused as alike before sending.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
