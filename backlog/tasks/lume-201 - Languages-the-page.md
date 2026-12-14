---
id: LUME-201
title: 'Languages: the page'
status: Done
assignee: []
created_date: '2026-12-14T19:53:52Z'
updated_date: '2026-12-14T21:11:00Z'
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
- [x] #1 An owner ticks English, chooses the main language and saves; the account has both, the main one first, and the page shows them after a reload.
- [x] #2 The last language ticked can't be unticked; ticking a second makes the first the main one until one is chosen.
- [x] #3 Unticking a language asks "Remove English?" on Save; Cancel keeps it and saves nothing; Remove saves, and the account then has Portuguese alone. A stale version shows the form's stale alert.
- [x] #4 Without `account:languages:change`, the page shows the languages as a value, the main one first.
- [x] #5 An end-to-end test adds English and sees both after a reload.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/languages.md` (without the wines' sentence and its count, which come with LUME-205), `patterns/routing.md`, `patterns/shell.md`, `patterns/forms.md` and the `#languages*` designs.

1. **Client:** bump `@cantilevr/lume-api-client` to the version LUME-197 releases, which brings `changeLanguages`, `schemas.ChangeLanguagesBody` and `account:languages:change`. Add `languages.required` and `languages.duplicate` to `account`'s locales; `language.invalid` stays `platform`'s.
2. **`ui/`:** add shadcn's `Checkbox` and `RadioGroup` with its CLI. Each option's row (its box or dot and its label, as one clickable target) is `--control-height` tall, with a browser-mode height test. Both go in `features.md`'s `ui/` table.
3. **`platform/forms`:** `LumeForm` takes an optional `onSubmit`, which replaces `form.submit` for Save and Enter, so a page can ask before saving. Documented in `forms.md` (Saving), and tested with the editing form.
4. **`features/account`:**
   - `api/use-change-languages.ts`: `useChangeLanguages` through `useAction` with `permissionOf.changeLanguages`. Its answer replaces the account in the cache.
   - `components/languages-field.tsx`: `LanguagesField` holds `languages`, main language first. It shows a checkbox for Português and one for English, in that order, and when both are ticked a "Main language" radio group with its hint. The last box ticked is disabled. Ticking a second language appends it, so the first stays the main one until another is chosen. Choosing the main language reorders the list. It is read-only while saving.
   - `pages/languages-page.tsx`: `Page`, `PageHeader` and the form, with `sends: 'whole'` and `loadLatest` from `useReloadAccount`. Save that removes a language opens `ConfirmDialog` ("Remove English?"). Remove awaits `form.submit()` and closes the dialog; Cancel closes it and sends nothing. Without `account:languages:change`, the page shows a `DescriptionList` with the languages, main one first ("Português, English").
5. **Route and shell:** `app/routes/.../settings/languages.tsx` needs `account:accounts:view`. Its title is "Languages · {account} · lume", and its `place` is `settings` / `languages`. The shell's Settings lists Languages after Details.
6. **Tests:** the page (AC 1 to 4, plus one `axe` check), `LanguagesField`'s states, `useChangeLanguages`, `LumeForm`'s `onSubmit`, and the `ui/` heights. One end-to-end test adds English and sees both languages after a reload (AC 5).
7. **Docs:** update `pages/languages.md` (Milestones: Shared link comes with Shared catalogue; Settings lists Languages after Details until then) and `patterns/features.md` (`Checkbox` and `RadioGroup` in `ui/`, `languages-field.tsx` and `use-change-languages.ts` in the feature tree). Also update `forms.md` (`onSubmit`), `shell.md` and `testing.md` (the e2e list).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Agreed with the user:**
  - Save's question is a page's `onSubmit` on `LumeForm`, not a `confirm` option on `useLumeForm`.
  - A `Checkbox` or `RadioGroupItem` keeps shadcn's 16px box, and its row (`CheckboxOption`, `RadioOption`) is `--control-height` tall.
- **Agreed with the user, a doc and the code disagreeing:** `languages.md` put `languages.required` and `languages.duplicate` in `account`'s text. `textFor` looks a code up in the namespace of its first segment, then in `platform`, so they went into `platform` (as `language.invalid` is), and the doc now says so.
- **Client:** 4.4.0 to 4.7.0, the version LUME-197 released.
- **Test setup:** Radix's `Checkbox` and `RadioGroup` measure a hidden input with `ResizeObserver` when they're inside a form, and jsdom has none, so `test/setup-jsdom.ts` stubs it (`testing.md` says so).
- **While saving:** the boxes and radios are disabled, since Radix's have no read-only, as a format's `Select` is.
- **Focus:** Discard and "Load the latest" focus the first box that isn't disabled (with one language, the other one).
- **The remove dialog:** `ConfirmDialog` waits on the save. A refusal gives focus to the field through `focusFirstError`; a stale version closes it, showing the form's alert.
- **No router invalidation:** nothing reads the languages through a loader or a `head`, so `setQueryData` is enough.
- **Agreed with the user, from the review:** after a confirmed Remove, focus isn't moved. Save, which had it, is disabled with nothing left to save. `languages.md` says so.
- **From the review:**
  - The dialog keeps the language it named while it closes, so its text never goes blank.
  - "Main language"'s hint describes its radio group, and the field's error describes every box.
  - "One language" and "Two languages" are `LanguagesField`'s states.
  - The page has a single axe check, in its main state.
  - `everyLanguage` is exported from `platform/i18n/language.ts` and used by the person menu as well.
- **The account list:** `useChangeLanguages` doesn't invalidate your accounts, since nothing reads their languages there.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/60
<!-- SECTION:FINAL_SUMMARY:END -->
