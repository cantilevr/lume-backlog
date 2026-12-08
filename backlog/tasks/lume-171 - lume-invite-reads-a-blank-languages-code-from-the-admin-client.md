---
id: LUME-171
title: lume invite reads a blank language's code from the admin client
status: Done
assignee: []
created_date: '2026-12-08T20:35:44Z'
updated_date: '2026-12-08T21:42:00Z'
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
- [x] #1 lume-cli has no mapping of its own from language.required to language.invalid
- [x] #2 A blank --language still exits 2 with --language: must be pt or en, and sends nothing
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Upgrade `@cantilevr/lume-api-admin-client` from 1.6.0 to 2.0.3, the release with LUME-170's fix: its `codeOf` gives a blank `person.language` `language.invalid` itself.
- Remove `apiCodeOf` from `src/invite/request.ts`; `problemOf` passes `codeOf(issue, schemas.InviteOwnerBody)` straight to `fieldSentenceOf`.
- Keep criterion #2's test (`a blank language` in `test/invite.test.ts`) and confirm it fails if the client gave `language.required` again.
- `docs/commands/invite.md` describes the outcome, not the mapping; check it still reads true.
- Run `pnpm check`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- 2.0.3, not 2.0.4: v2.0.4 was tagged from lume-api's `chore/rebuild-after-rebase` and doesn't include LUME-170's commit (`b9478f3` isn't an ancestor of v2.0.4), so it still gives `language.required`.
- The 1.6.0 to 2.0.3 jump needs nothing else here: the client's other changes since 1.6.0 are the `Lume-Api-Key` header (LUME-111), which lume-cli already sends (LUME-112), and `codeOf` changes.
- Criterion #2's test needed no change to catch a regression: lume-cli has no sentence for `language.required`, so with the mapping gone and the client back at 1.6.0 it fails, printing `--language: the API refused it with \`language.required\`, which this lume-cli doesn't know. ...` instead of `--language: must be pt or en`. Checked by running it against 1.6.0, then restoring 2.0.3. A separate test of the client's `codeOf` would test the client, not lume-cli, so none was added.
- `docs/commands/invite.md` says a blank `--language` is `--language: must be pt or en`, as the API would answer; still true, and no doc mentions the mapping.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/14
<!-- SECTION:FINAL_SUMMARY:END -->
