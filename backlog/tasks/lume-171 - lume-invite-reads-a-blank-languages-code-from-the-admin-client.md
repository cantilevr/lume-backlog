---
id: LUME-171
title: lume invite reads a blank language's code from the admin client
status: In Progress
assignee: []
created_date: '2026-12-08T20:35:44Z'
updated_date: '2026-12-08T21:36:00Z'
labels:
  - cli
milestone: m-0
dependencies:
  - LUME-170
type: chore
project: lume-cli
ordinal: 146000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
LUME-117 maps the admin client's `language.required` to `language.invalid` by hand in `src/invite/request.ts` (`apiCodeOf`), since the client gave a blank `person.language` the wrong code. Once the admin client gives `language.invalid` itself (the task this depends on), lume-cli upgrades the client and drops the mapping.

Built from: lume-cli src/invite/request.ts, test/invite.test.ts; docs/commands/invite.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 lume-cli has no mapping of its own from language.required to language.invalid
- [ ] #2 A blank --language still exits 2 with --language: must be pt or en, and sends nothing
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Upgrade `@cantilevr/lume-api-admin-client` from 1.6.0 to 2.0.3, the release with LUME-170's fix: its `codeOf` gives a blank `person.language` `language.invalid` itself. (2.0.4 was cut from a different branch and doesn't carry the fix, so 2.0.3 it is.)
- Remove `apiCodeOf` from `src/invite/request.ts`; `problemOf` passes `codeOf(issue, schemas.InviteOwnerBody)` straight to `fieldSentenceOf`.
- Keep criterion #2's test (`a blank language` in `test/invite.test.ts`: exits 2 with `--language: must be pt or en`, sends nothing). It already fails if the client gave `language.required` again, since lume-cli has no sentence for that code and would print `--language: the API refused it with ...`. Make that explicit with a check that the client itself gives `language.invalid` for a blank language, so a regression points at the client rather than the sentence.
- `docs/commands/invite.md` describes the outcome, not the mapping; check it still reads true.
- Run `pnpm check`.
<!-- SECTION:PLAN:END -->
