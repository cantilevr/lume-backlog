---
id: LUME-198
title: 'listing: the listings named only in some languages'
status: Done
assignee: []
created_date: '2026-12-14T19:53:44Z'
updated_date: '2026-12-14T20:28:00Z'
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
- [x] #1 `ListingApi.nameOnlyIn(account, [en])` answers the listings whose name has an English text and none in another language, and not those also named in Portuguese or with no name.
- [x] #2 It answers only the account's listings.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From listing's `application.md` and `persistence.md`, and `patterns/tenancy.md`:

- `ListingRepository.nameOnlyIn(account, languages): List<ListingId>`, taking the account as every repository method outside `account` and `identity` does. `JooqListingRepository` answers it in one query: the account's listings joined to their name's translations, grouped by listing, kept where every translation's language is one of those given (`bool_and`). A listing with no name has no translation to join, so it's left out.
- `ListingReader.nameOnlyIn(@InAccount account, languages)`, read-only, and `ListingApi.nameOnlyIn(account, languages)` through `ListingApiImpl`.
- `languages` is `Languages`, as `create` and `change` take: the account's languages that remain.
- Tests: `ListingRepositoryTest` (only English, English and Portuguese, no name, another account's), and `ListingApiTest` for the acceptance criteria through the front door.
- Docs: `persistence.md` and `application.md` draw the repository's `nameOnlyIn` with the account; persistence's line saying it comes with the languages' removal goes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The answer comes in no order: `cellar` unpublishes each listing it answers, so the order doesn't matter, and `persistence.md` says so.
- A name with a translation in a language the account removed still counts as a translation in another language. That is what makes a removal leave the listing unnamed only when the name had no other translation.
- One repository test asks with both languages. `cellar` can't make that call today, but it is the only test that puts more than one language into the `in`, which matters once a third language exists. The reviewer agreed.
- Review: no blocking findings. The one point, the KDoc naming the account, was fixed in a new commit.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/92
<!-- SECTION:FINAL_SUMMARY:END -->
