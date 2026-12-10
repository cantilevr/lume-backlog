---
id: LUME-140
title: The wine's fields
status: Done
assignee: []
created_date: '2026-12-08T15:25:45Z'
updated_date: '2026-12-10T21:55:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-139
  - LUME-134
type: feature
project: lume-console
ordinal: 115000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/patterns/forms.md` and `docs/patterns/features.md`. Builds: - the fields `ComboboxField`, which starts as a plain input (LUME-160 rebuilds it on `ui/Combobox`), `TagsField` on a `TagInput`, `NumberField` and `TranslatedField` (one language, a plain field); - shadcn's `Textarea`.

No page uses the fields yet, so this task has component tests, covering each state in both languages, not an end-to-end test.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Each field shows its value, takes typing, and shows an error from its path (`grapes`, `alcohol`).
- [x] #2 `NumberField` takes a decimal comma or point, and `TagsField` adds and removes chips.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/patterns/forms.md`, `docs/patterns/features.md` and `docs/pages/add-wine.md` (the fields' rules and states). The fields hold the request's own values (`AddWineBody`), so `useLumeForm`'s resolver checks them as they are; each field turns what's typed into that shape.

```mermaid
flowchart LR
  subgraph typed["What's typed"]
    c["Quinta do Crasto"]
    tg["Touriga Nacional ⏎"]
    n["13,5 or 13.5"]
    tr["Reserva"]
  end
  subgraph fields["platform/forms"]
    CF["ComboboxField<br/>(a plain Input for now)"]
    TF["TagsField<br/>on ui/TagInput"]
    NF["NumberField<br/>keeps the text it shows"]
    TRF["TranslatedField<br/>(the account's first language)"]
  end
  subgraph values["The form's values, AddWineBody"]
    p["producer: string | null"]
    g["grapes: string[]"]
    a["alcohol: 135, in tenths"]
    nm["name: { pt: 'Reserva' } | null"]
  end
  c --> CF --> p
  tg --> TF --> g
  n --> NF --> a
  tr --> TRF --> nm
  values --> R["zodResolver(AddWineBody) and codeOf"]
  R -- "an error at grapes, grapes.2, alcohol, name.pt" --> fields
```

- **`ComboboxField`**: `TextField`'s input under another name, until LUME-160 rebuilds it on `ui/Combobox`.
- **`NumberField`** (`decimals`, `invalidText`, `suffix`): keeps the text typed, and shows the value in Console's language ("13,5", "13.5") whenever the value changes from outside it (Discard, an answer). A comma or a point is the decimal separator, in either language; no thousands separators; a leading `-` reaches the schema's own rule. Text that doesn't parse, or has more decimals than `decimals`, is written to the form as it is, so the schema refuses it, and the field shows `invalidText` in place of the schema's sentence. Emptied, it's `null`. The suffix is shadcn's `InputGroup`, added to `ui/`.
- **`TagsField`** on `ui/TagInput` (chips in one input): Enter, a comma, or leaving the field adds what's typed, trimmed; Backspace in an empty input removes the last chip; each chip has its remove button, "Remove {{tag}}". `max` and `maxText`: the input is disabled at `max`, with `maxText` in place of the description. `duplicateText`: a chip already there, case and accents ignored, isn't added, and the field says so until the text changes. It shows one error under it: the list's (`grapes`), else the first chip's (`grapes.2`), marking that chip.
- **`TranslatedField`** (`languages`, the account's; `isMultiline`): one language for now, the first, as a plain field, `Input` or shadcn's `Textarea` (added to `ui/`). It writes `{ [language]: text }`, keeping any other language the value holds; emptied with none other, it's `null`. Its error is the one at `name.<language>`, else at `name`.
- **`FieldFrame`**: the label, the control, and its error else its description, which every field, `TextField` included, now draws with.
- **Text**: `removeTag` in `platform`'s locales, "Remove {{tag}}" / "Remover {{tag}}".
- **Tests**: each field in a small form written in its test (`testing.md`): its value shown, typing, an error from its path, read-only while saving; `NumberField` in Portuguese and English; `TranslatedField` for an account in Portuguese alone and in English alone; `TagsField` adding, removing, at its max, and a duplicate. `ui/`'s `TagInput`, `InputGroup` and `Textarea` in browser mode, with the control height.
- **Docs**: `forms.md` (the fields' behaviour, a union's issue, the new text), `features.md` (`platform/forms`' contents, `TagInput`), `testing.md` (the fields' test form).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: `TagsField` takes `max`, `maxText` and `duplicateText` from the page, since the spec has no `maxItems` on `grapes` and can't say "no grape twice, case and accents ignored"; a draft for lume-api asks for `maxItems: 10` in the spec.
- Agreed: `NumberField` takes a suffix, so shadcn's `InputGroup` comes with this task.
- Agreed: an emptied `TranslatedField` holding no other language is `null`.
- Found: zod calls the error map for an issue inside a union (text in `alcohol` or `vintage`, a union of a number and `null`) before it has a path, and the client's `codeOf` threw on it, so any form with a number field crashed on text. `useLumeForm` now gives such an issue `request.field.malformed`, which `codeOf` would answer anyway; its sentence is the Console bug's, and `NumberField` shows its `invalidText` over it. A plain `TextField` on `vintage` (LUME-141) would show the Console bug's sentence for text; that task decides how vintage is typed. `codeOf` itself could take a path-less issue too, in lume-api's client.
- `NumberField` formats with `useGrouping: false`, so English never shows "1,500", which it would read back as a decimal.
- `TagInput` handles the comma in `onChange`, not on a key, so Android's keyboards, which send no key for it, and a pasted "Baga, Rufete" both work.
- `TagsField` tells a duplicate apart with NFD and `\p{Diacritic}` removed, lower-cased: "tinto cao" is "Tinto Cão".
- `InputGroup`'s own input fills the group (`h-full min-h-0`), so the group, not the input, is the control height; its test measures it.
- From a fresh review (ca7ba66):
  - A pasted list kept nothing after its last comma; `TagInput` now gives what's after it with what it adds.
  - At the max, the input was `disabled`, so focus fell to the page when the max-th grape was added or a chip was removed. It is now read-only and `aria-disabled`, so focus stays in it and Backspace still removes the last; removing a chip by its button flushes before focusing.
  - Discard left the typed text and a stale "already listed". What's typed now belongs to the chips it was typed beside and goes when they change from outside; the duplicate's sentence holds only while that chip is there.
  - `TranslatedField` shows an error in a language it doesn't show; `NumberField`'s suffix describes its input; Enter during an IME composition adds nothing.
  - Left as they are: texts beyond the max in one paste are dropped (the max's sentence shows); a paste holding both a duplicate and text after its last comma keeps the duplicate in the input; a marked chip is marked by colour only, with the error under the field naming the rule; the chips' remove buttons are small, as in the design.
- Not in this task: `useLumeForm` with values that are objects and lists (trimming inside them, comparing them for `isChanged`, an API refusal on `grapes[2]` landing on its field rather than as a bug); LUME-141 and LUME-142 meet them.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/34
<!-- SECTION:FINAL_SUMMARY:END -->
