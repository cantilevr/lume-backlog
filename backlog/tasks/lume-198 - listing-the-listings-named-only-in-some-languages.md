---
id: LUME-198
title: 'listing: the listings named only in some languages'
status: To Do
assignee: []
created_date: '2026-12-14T19:53:44Z'
labels:
  - cellar
milestone: m-2
dependencies:
  - LUME-197
type: feature
project: lume-api
ordinal: 157000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Languages, Choose and remove languages.

Built from listing `application.md` and `persistence.md` (`nameOnlyIn`). The class diagram it carries: `ListingApi.nameOnlyIn(account, languages) List~ListingId~`, `ListingReader.nameOnlyIn( @InAccount account, languages)`, and `ListingRepository.nameOnlyIn(account, languages)`: the repository takes the account, as `patterns/tenancy.md` (lines 20-24) requires of every repository outside `account` and `identity` and `StructuralRules.repositoryMethodsWithoutAnAccount` enforces; listing's docs draw it without. No flow of its own: it is a step of A3's and A4's.

Docs: lume-api listing `persistence.md` (lines 75 and 91: the account; line 81, "`nameOnlyIn` comes with the languages' removal", goes) and `application.md` (line 175: the account).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `ListingApi.nameOnlyIn(account, [en])` answers the listings whose name has an English text and none in another language, and not those also named in Portuguese or with no name.
- [ ] #2 It answers only the account's listings.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
