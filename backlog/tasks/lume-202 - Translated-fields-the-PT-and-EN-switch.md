---
id: LUME-202
title: 'Translated fields: the PT and EN switch'
status: To Do
assignee: []
created_date: '2026-12-14T19:53:55Z'
labels:
  - cellar
  - console
milestone: m-2
dependencies:
  - LUME-201
type: feature
project: lume-console
ordinal: 161000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Languages, Choose and remove languages.

Built from `docs/pages/add-wine.md` (The account's languages), `docs/pages/wine.md`, `patterns/forms.md` (`TranslatedField`, `FormatsField`'s label), `patterns/features.md` (`LanguageSwitch`). Designs: `#add-wine`, `#add-wine-one-language`, `#add-wine-refused-en`, `#wine-one-language`.

A refusal on Save shows the field in the language of its first error, as `#add-wine-refused-en` draws it (English showing, EN marked), and focuses it there.

It adds `changeLanguages(page, accountId, languages)` to `e2e/support`, which C3 reuses.

Docs: lume-console `patterns/forms.md` (`TranslatedField` no longer "for now, the first language"; a refusal shows its language), `pages/add-wine.md` Milestones.

Docs to update: doc-4, Cellar's module: names, notes and labels in two languages.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 With two languages, a wine's name, tasting notes and each format's label show the main language first, with a PT and EN switch; switching shows the other language's text. With one, each is a plain field with no switch.
- [ ] #2 The switch marks a language that holds text, and one with an error; a refusal on the English name shows the field in English, under it the refusal, EN marked.
- [ ] #3 An end-to-end test adds English through the API, makes it the main one, and sees Add a wine's PT and EN switch with English first.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
