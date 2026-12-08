---
id: LUME-171
title: lume invite reads a blank language's code from the admin client
status: To Do
assignee: []
created_date: '2026-12-08T20:35:44Z'
updated_date: '2026-12-08T21:35:18Z'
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
