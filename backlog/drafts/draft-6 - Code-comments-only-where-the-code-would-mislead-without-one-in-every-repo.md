---
id: DRAFT-6
title: Code comments only where the code would mislead without one, in every repo
status: Draft
assignee: []
created_date: '2026-12-15T19:51:57Z'
updated_date: '2026-12-15T19:52:03Z'
labels: []
dependencies: []
type: chore
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Comments that narrate what the code does, where a value came from, or why a change was made have built up across the code repos (a rough count of comment lines, doc comments included: lume-api ~5000, lume-console ~2850, lume-cli ~210, lume-cellar ~75, lume-site ~25, lume-infra ~20, lume-tokens 3). That context belongs in the repo's docs or the pull request: a comment drifts from the code it describes, and nothing checks it. The rule agreed on LUME-11 is to comment only where the code would be misleading without one.

Spans every code repo: when planned, it becomes one chore per repo (lume-api and lume-console likely split further by module or feature to stay reviewable in one sitting), each with its integration branch or a milestone (doc-6, Tasks with no milestone).

Open questions:
- Do doc comments (KDoc, JSDoc/TSDoc) on public or exported code count as narrating, or do they stay?
- Should a lint rule or check stop new narrating comments, or is review enough?
- Does a removed comment whose content is not in the docs yet move into the repo's docs, or is it dropped?

Docs to update: each repo's conventions document, if it does not already state the rule.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No comment in any code repo narrates what the code does, where a value came from, or a change's history
- [ ] #2 Each remaining comment guards against code that would mislead without it
- [ ] #3 Each repo's conventions state when a comment is written
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
