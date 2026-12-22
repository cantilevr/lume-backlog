---
id: LUME-337
title: The privacy policy lists the cart's cookie
status: To Do
assignee: []
created_date: '2026-12-22T19:16:28Z'
labels:
  - site
milestone: m-5
dependencies: []
type: feature
project: lume-site
ordinal: 281000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The cart keeps its lines in a cookie, `lume_cart`, which the published privacy policy doesn't list yet; doc-20 already does.

Built from lume-site `pages/privacy.md` (What's kept on your device): `lume_cart`, a cookie for one seller's catalogue on `cellar.lumeserve.com`, 30 days from its last change, the cart being filled in.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The privacy policy's device table lists `lume_cart`, in Portuguese and English, with a new updated date
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
