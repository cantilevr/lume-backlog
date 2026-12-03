---
id: LUME-58
title: Language
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T21:44:00Z'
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
- [x] #1 Text comes from i18next namespaces in Portuguese and English, and the language in effect follows patterns/language.md
- [x] #2 Every refusal code the app client exports at this version has text in both languages, taken from patterns/errors.md "Every code's sentence" and the page docs' Text tables (pages/sign-in.md for identity's), checked by a test
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add `i18next`, `react-i18next` and `i18next-browser-languagedetector`.
- `platform/i18n/language.ts`: `startI18n(resources)` sets up i18next with `supportedLngs` `pt` and `en`, `keySeparator: false`, `escapeValue: false`, and the detector: `localStorage` first, then the first of `navigator.languages` that's Portuguese or English (any region), otherwise Portuguese. `changeLanguage` keeps your choice, and your own language once signed in, in `localStorage`, so signing out keeps it for the sign-in page. On every change `<html lang>` becomes `pt-PT` or `en-GB`.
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
- The detector's own `navigator` lookup isn't used: i18next first looks for an exact `pt`/`en` across the whole list, then for the language part, so `fr-FR, pt-PT, en` would read English. A custom detector, `firstSupported`, walks `navigator.languages` in order instead.
- `localStorage` key: `lume.language`. The detector caches nothing (`caches: []`); only `changeLanguage` writes it, so a language read from the browser is read afresh each time and never sticks as if chosen.
- `changeLanguage` does nothing to i18next when the language is already in effect, since the signed-in layout's loader runs on every navigation: no needless re-render, and in LUME-65 a navigation won't flip back a language the menu just switched.
- `aMe()` now defaults to English, so signed-in tests stay in English (testing.md rule 6, reworded to "only the language tests switch it").
- `index.html` starts with `lang="pt-PT"`.
- The detector checked by hand: with the built-in `navigator` lookup in its place, "in the browser's order" (`fr-FR, pt-PT, en`) and "Portuguese when the browser has neither" fail.
- For LUME-59: `textFor` returns only the text, so showing the reference for a code with no sentence, and sending Console-bug codes and `client.api.unexpected` to Sentry, need a check of their own there.
- Known, left as is: `textFor` spreads the code's `params` into i18next's options, so a param named like an option (`lng`, `context`, `count`) would act as one; the API's params today are only `max` and `retryAfter`.
- `textFor` asks i18next for `[code, "noSentence"]` in `[module, "platform"]`, so a missing code falls back without an `exists` check. A code comes from the API at run time, so that one lookup is untyped, and a comment says why.
- Typed keys are declared in `app/i18n.ts`, since only `app/` may import every feature's locales.
- The completeness test checked by hand: removing `product.off` from both files fails it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/5
<!-- SECTION:FINAL_SUMMARY:END -->
