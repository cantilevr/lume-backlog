---
id: LUME-58
title: Language
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T20:55:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-57
type: feature
project: lume-console
ordinal: 58000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/language.md, errors.md, pages/sign-in.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Text comes from i18next namespaces in Portuguese and English, and the language in effect follows patterns/language.md
- [ ] #2 Every refusal code the app client exports at this version has text in both languages, taken from patterns/errors.md "Every code's sentence" and the page docs' Text tables (pages/sign-in.md for identity's), checked by a test
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add `i18next`, `react-i18next` and `i18next-browser-languagedetector`.
- `platform/i18n/start-i18n.ts`: `startI18n(resources)` sets up i18next with `supportedLngs` `pt` and `en`, `keySeparator: false`, `escapeValue: false`, and the detector: `localStorage` first, then the first of `navigator.languages` that's Portuguese or English (any region), otherwise Portuguese; the language in effect is kept in `localStorage`, so signing out keeps it for the sign-in page. On every change `<html lang>` becomes `pt-PT` or `en-GB`.
- `platform/i18n/locales/pt.ts`, `en.ts`: the `platform` namespace, with every code in `errors.md` "Every code's sentence", `consoleBug` and `noSentence`. `en.ts` `satisfies Record<keyof typeof pt, string>`.
- `platform/i18n/text-for.ts`: `textFor(error)` looks the code up in the namespace named by its first segment (`identity.link.invalid` in `identity`), then in `platform`, filling in the code's `params`; a Console-bug code reads `consoleBug`; any other reads `noSentence`.
- `features/identity/locales/pt.ts`, `en.ts`: only identity's codes (`identity.email.unknown`, `identity.link.too_soon`, `identity.link.invalid`); each page's other words come with the task that builds it.
- `app/i18n.ts`: gathers the namespaces and registers `CustomTypeOptions` from the Portuguese files; `main.tsx` starts it before rendering; `_signedIn`'s loader calls `changeLanguage(me.language)`.
- Tests: `textFor`, detection and `<html lang>` in `test/platform/i18n/`, with one test switching the language; `_signedIn`'s test checks your language takes over; the completeness test goes through the client's `refusalCodes` and `clientCodes` and checks each has a sentence in both languages. The jsdom setup starts i18next in English.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: codes the docs had no sentence for: `command.occurred_at.invalid`, `request.field.malformed` and `request.field.unknown` join the Console-bug list; `language.required` reads as `language.invalid`; `client.api.unexpected` reads as `server.error`, and goes to Sentry like a 5xx.
- Agreed: `textFor` is built here, in `platform/i18n/`; LUME-59 uses it to show failures.
- Agreed: only the codes' text now; each page's own words come with its task (LUME-59, 61, 62, 65).
- Agreed: before sign-in, the first of the browser's languages that's Portuguese or English, otherwise Portuguese.
- Agreed: the client stays at 1.3.0, the version Console pins; 1.4.0's codes come with the task that moves to it.
- Agreed: changing your language from the menu is LUME-65's.
<!-- SECTION:NOTES:END -->
