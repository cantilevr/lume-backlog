---
id: LUME-202
title: 'Translated fields: the PT and EN switch'
status: Done
assignee: []
created_date: '2026-12-14T19:53:55Z'
updated_date: '2026-12-14T21:31:00Z'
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
- [x] #1 With two languages, a wine's name, tasting notes and each format's label show the main language first, with a PT and EN switch; switching shows the other language's text. With one, each is a plain field with no switch.
- [x] #2 The switch marks a language that holds text, and one with an error; a refusal on the English name shows the field in English, under it the refusal, EN marked.
- [x] #3 An end-to-end test adds English through the API, makes it the main one, and sees Add a wine's PT and EN switch with English first.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/add-wine.md` (The account's languages), `docs/pages/wine.md`, `patterns/forms.md` (`TranslatedField`, `FormatsField`'s label), `patterns/features.md` (`LanguageSwitch`), and the `#add-wine`, `#add-wine-one-language`, `#add-wine-refused-en` and `#wine-one-language` designs.

1. **`ui/language-switch.tsx`: `LanguageSwitch`.** It's built on `ui/`'s `ToggleGroup` (small, outline). Each language is a toggle showing its code ("PT", "EN"). A dot after the code marks a language that holds text; a destructive dot and destructive text mark a language with an error. The design draws it in two places: beside the field's label, and, for a field whose label is hidden (a format's label), inside the input's end, as an `InputGroupAddon`.
2. **`platform/forms/translated-field.tsx`.** With one language it is a plain field, as now. With two, it shows the main language (`languages[0]`) first, and the switch shows the other language's text in the same input, so focus and refs stay on one control. Its error is the shown language's, else the whole field's, else the other language's, as now. After a Save that's refused, whether by the schema or by the API, it shows the language of its first error in the account's order, and `focusFirstError` focuses that single input. Typing or leaving the field never moves the switch.
3. **Text, in `platform`:**
   - Each toggle's accessible name is the language's name (Português, English).
   - Screen readers also hear ", has text" or ", has an error" on a marked toggle.
   - The group is named "Language of {{field}}".
   - `add-wine.md`'s `languagePt` and `languageEn` keys go; the new keys go into `forms.md`'s text table.
4. **`FormatsField`**: its label's `TranslatedField` already hides its label, so the switch sits after the input (agreed: not inside it, see notes).
5. **e2e:**
   - `e2e/support/account.ts` gets `changeLanguages(page, accountId, languages)`: it reads the account's version, then `PUT /accounts/{id}/languages`.
   - `cellar.spec.ts` gets a test that adds English, makes it the main language, and sees Add a wine's switch with English first.
6. **Tests:** `translated-field.test.tsx` covers the plain field, the switch, the marks, an API refusal in English and a schema refusal in English. `wine-form` gets one check with two languages, plus axe.
7. **Docs:**
   - `patterns/forms.md`: `TranslatedField` is no longer "for now, the first language", and a refusal shows its language.
   - `features.md`: `LanguageSwitch`, its two placements, and its text.
   - `add-wine.md` Milestones, and its text table.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Agreed with the user:**
  - The switch's text is platform's, not Cellar's. `languagePt` and `languageEn` move from `add-wine.md` to `forms.md`'s text table.
  - Screen readers hear a mark as hidden text: "English, has text", "English, has an error".
  - The group is named "Language of {{field}}".
  - **A format's label keeps the 36/44px rule:** the design draws 24px toggles inside the input, which `features.md` forbids. The switch sits after the input instead, as a full-height `LanguageSwitch`.
- **Layout:** `FieldFrame` takes an `aside`. It goes beside the label in `ui/`'s new `FieldLabelRow`, or after the control in `FieldControlRow` when the label is hidden.
- **The language shown after a refusal:** `TranslatedField` watches react-hook-form's `isSubmitting`. When it turns false, it switches to the first language with an error, in the account's order. That covers the schema's refusals and the API's alike, since `useLumeForm` saves inside `handleSubmit`. Typing, leaving the field and the re-check as you type never move it. The control stays one element, so `focusDeepest`'s focus on `name` lands in the language shown.
- **Agreed with the user, from the review: the other language's error.** It shows on its toggle only, never under the text shown, so valid Portuguese never reads as invalid. `forms.md` used to say the field shows another language's error; it now says this.
- **Kept until LUME-203: an error in a language the account no longer has.** It still shows under the field. A wine's page sends the whole wine, so after English is removed, Save still sends `name.en`, and the API can refuse it with `listing.language.unused`. With one language, nothing else would show that refusal. LUME-203 stops sending a removed language's text.
- **From the review:**
  - The ui test asserts the marks as drawn: each dot exists and has its colour, and the error code is destructive.
  - `FieldFrame`'s two placements are tested.
  - `testing.md`'s end-to-end list names the new test.
- **e2e:** `changeLanguages` needs an `Idempotency-Key`, as `addWine` does. The e2e serves `dist/`, so a local run needs `pnpm build` first.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/61
<!-- SECTION:FINAL_SUMMARY:END -->
