---
id: LUME-228
title: Console links the terms, privacy policy and DPA
status: Done
assignee: []
created_date: '2026-12-15T00:44:21Z'
updated_date: '2026-12-15T19:02:00Z'
labels:
  - console
milestone: m-3
dependencies:
  - LUME-227
type: feature
project: lume-console
ordinal: 186000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-console `pages/sign-in.md` (the `acceptTerms` line under the card, its links from `platform`'s `legalUrl`), `patterns/shell.md` (the person menu's `terms`, `privacy` and `dataProcessingAgreement`). Designs: `#sign-in`, `#shell-person-menu`.

This task closes the slice. Check, in production: lumeserve.com and each text open in both languages, with the security headers, and from Console; mail to the contact address reaches you.

Docs to update: doc-8, where the legal texts are linked.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Under the sign-in card, a line says signing in accepts the terms and the DPA, and links them and the privacy policy
- [x] #2 The person menu links the terms, the privacy policy and the DPA, between the language and Sign out
- [x] #3 Each link opens its text on lumeserve.com, in a new tab, in Console's language
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `pages/sign-in.md` (`acceptTerms`, `legalUrl`) and `patterns/shell.md` (the person menu); designs `#sign-in` and `#shell-person-menu`.

- `platform/i18n/legal-url.ts`: `legalUrl(text, language)`, `https://lumeserve.com/<language>/<text>`, for `terms`, `privacy` and `data-processing-agreement` (lume-site's slugs).
- `ui/`: `NewTabLink`, a link in running text, underlined, opening in a new tab; `ShellMenuExternalLink`, a menu item with the external-link icon opening its address in a new tab; `CardPage` gets `finePrint`, a line in extra-small text between the card and its small print, as the design draws it.
- `identity`: `AcceptTerms`, `acceptTerms` through react-i18next's `Trans`, its three names as `NewTabLink`s in the page's language; passed as `finePrint` on every state of the sign-in page (asking, checking your email, signing in, failed).
- `app/shell/person-menu.tsx`: a group between the language and Sign out with Terms of service, Privacy policy and Data processing agreement, in Console's language; their keys in `shell`'s locales.
- Tests: sign-in page (the line, its three links, their addresses in each language, new tab, on each state); person menu (the three links, their order between Language and Sign out, their addresses in Console's language).
- Docs: `features.md` (the new `ui/` parts, `CardPage`'s fine print, `legalUrl` in `platform/i18n`).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The legal texts' slugs are lume-site's: `terms`, `privacy`, `data-processing-agreement` (`src/content/legal/<lang>/`).
- `lumeserve.com` is written in `legalUrl` itself, as `cellar.lumeserve.com/` is in `AddressField`: there's no staging site to point at.
- The terms' line is `text-xs text-balance`, as the design draws it, so it's `CardPage`'s own `finePrint` slot above `smallPrint` (the languages, `text-sm`). After review, `finePrint` is required (every caller has it) and `NewTabLink`'s `href` too.
- The menu's three items are a group between two separators, with the external-link icon, as `#shell-person-menu` draws them.
- Review: four points (an optional `href`, an optional `finePrint`, missing `ui/` tests, a shadowed `language`) and one follow-up (a stale test name), all agreed and fixed. Left out as outside the task: `CardPage`'s `smallPrint` has the same optional-plus-guard shape, though every caller passes it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/68
<!-- SECTION:FINAL_SUMMARY:END -->
