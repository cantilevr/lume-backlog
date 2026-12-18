---
id: LUME-288
title: 'The terms: an agent is the customer''s'
status: Done
assignee: []
created_date: '2026-12-18T23:00:07Z'
updated_date: '2026-12-18T23:51:00Z'
labels:
  - site
  - agents
milestone: m-4
dependencies: []
type: feature
project: lume-site
ordinal: 233000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

Built from lume-site `pages/terms.md` (the agent clause), doc-20 "Before Agents". The only customer is
the test account, so the change isn't emailed 30 days ahead.

Docs to update: doc-20, "Before Agents": done.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `/pt/terms` and `/en/terms` carry the agent clause as `pages/terms.md` words it: a customer who connects an agent is responsible for what it reads and does, and for the AI provider it sends that to; What we provide names the address through which the customer's own agents work in lume
- [x] #2 Each shows the date it last changed
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/pages/terms.md` (its "What we provide" and "The customer's agents" rows) and doc-20, "Before Agents":

- `src/content/legal/{pt,en}/terms.md`: "What we provide" adds the address through which the customer's own AI agents work in lume, `api.lumeserve.com/mcp` (Glossary, MCP), as plain text with no link, like the products; a new `##` section, "The customer's agents" / "Os agentes do cliente", after the customer's obligations: an owner may connect their own AI agent from Console; it acts as the person who connected it, with what their role allows, until disconnected in Console's settings; the customer is responsible for what it reads and does in lume, and for the AI provider it sends that to, which is their choice and not one of lume's services.
- `updated` becomes 2026-12-18 in both languages.
- `e2e/terms.spec.ts`: the new section in each language's list, and a test that the terms name the address.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `cellar/agents` didn't exist in lume-site; created from `main`, as m-4 names it.
- The Portuguese uses Console's own words: "proprietário" (its role) and "Definições" (its settings).
- The address is written out, as plain text: GFM doesn't autolink a bare domain, and a link would fail the "every link answers 200" test. `docs/pages/terms.md` now names it. **To confirm:** naming the literal address, rather than only describing it.
- Review: a test that read the responsibility sentence word for word was removed, since `docs/patterns/testing.md` says no test reads a text's prose; the new section's heading checks the clause is there.
- Not emailed 30 days ahead: the only customer is the test account (task).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/14
<!-- SECTION:FINAL_SUMMARY:END -->
