---
id: LUME-289
title: 'The privacy policy: agents and counted IP addresses'
status: Done
assignee: []
created_date: '2026-12-18T23:00:10Z'
updated_date: '2026-12-18T23:59:00Z'
labels:
  - site
  - agents
milestone: m-4
dependencies: []
type: feature
project: lume-site
ordinal: 234000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

Built from lume-site `pages/privacy.md` (What we hold, and why; How long), doc-20 "Before Agents". The
only customer is the test account, so the change isn't emailed ahead.

Docs to update: doc-20, "Before Agents": done.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `/pt/privacy` and `/en/privacy` list, under What we hold, the agents a customer connects (on performing the contract) and the IP addresses counted only in memory against the rate limits (on legitimate interest)
- [x] #2 How long gives each one's retention as `pages/privacy.md` words it
- [x] #3 Each shows the date it last changed
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/pages/privacy.md` (What we hold, and why; How long) and doc-20, "Before Agents":

- `src/content/legal/{pt,en}/privacy.md`, What we hold: two rows. The agents a customer connects, with when each was connected and last used, letting each work in lume on behalf of whoever connected it, on performing the contract. The IP address of whoever calls lume's API without signing in, counted only in memory to limit how many calls one address makes, never stored or logged, on legitimate interest.
- How long: a connected agent, 30 days after it's disconnected or after 30 days unused; an agent's tokens, a day after expiring; its requests to connect, a day after being allowed, denied or expiring; a counted IP address, two minutes after its last call, two hours after it last registered an agent.
- `updated` becomes 2026-12-18 in both languages.
- `e2e/privacy.spec.ts`: What we hold's and How long's tables, by their rows (each row's legal basis, and how many rows How long has), as the device table is checked; no test reads the prose (`docs/patterns/testing.md`), which the user reviews. `docs/patterns/testing.md` names the new checks.
- `docs/pages/privacy.md` already describes this (PR #13, on `main`); it's merged in from `main`, since `cellar/agents` was cut before it.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `docs/pages/privacy.md`'s change (PR #13) went to `main` after `cellar/agents` was cut, so this branch merges `main` in. Its only difference from `cellar/agents` is that doc.
- The spec's "its requests to connect and expired tokens, a day" is two rows, as doc-20 has it, each saying from when: tokens, a day after expiring; requests, a day after being allowed, denied or expiring. This matches the sign-in links row. The page doc's shorthand still holds.
- doc-20's "client registration" is written as "registered an agent", in plain language.
- The Portuguese uses the terms' "ligar"/"desligar" and "em nome de quem o ligou".
- The page doc's sentence on legal bases describes the table's Legal basis column; the text has no separate sentence for it, so nothing else changed.
- Review: two retention rows now say from when; the new tests are in the existing loop; the Portuguese wording is smoother. The reviewer accepted the task's empty opening commit, since the PR is squash-merged.
- Not emailed 30 days ahead: the only customer is the test account (task).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/15
<!-- SECTION:FINAL_SUMMARY:END -->
