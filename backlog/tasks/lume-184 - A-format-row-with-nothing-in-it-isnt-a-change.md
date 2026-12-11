---
id: LUME-184
title: A format row with nothing in it isn't a change
status: To Do
assignee: []
created_date: '2026-12-11T01:06:01Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-183
type: bug
project: lume-console
ordinal: 117300
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Found on Add a wine, with nothing typed: "Add a format" turns Save on, and Cancel then asks "Discard your changes?", though there is nothing to lose. The form pattern (`docs/patterns/forms.md`) says a form that adds keeps Save off until something's typed, and adding an empty row isn't typing; Save would only get "Enter the price.".

Agreed in chat (2026-12-11): a format row with nothing entered (no size, after LUME-183, no price and no label) isn't a change, so it turns no Save on, shows no Discard and doesn't ask before leaving. It is still sent, and refused, if the seller saves other changes with it.

The rule belongs to the form's change counting, so the wine's page (LUME-145) gets it too: there, adding a format and entering nothing shows no Discard.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 On Add a wine, adding a format and entering nothing leaves Save off, and Cancel leaves without asking.
- [ ] #2 Choosing a size, or typing a price or a label, in the added row turns Save on and makes leaving ask first.
- [ ] #3 Removing a row that had something in it is still a change.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
