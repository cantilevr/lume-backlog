---
id: DRAFT-2
title: Let Renovate read lume's private packages
status: Draft
assignee: []
created_date: '2026-11-27T00:40:00Z'
labels: []
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
doc-7 wants a pull request of its own in each app for every new version of lume-tokens and lume-api-client. They are private GitHub Packages, so Renovate needs a token to read them, and the rule that keeps them out of the weekly group. Renovate only watches main, so this matters once Foundation: Sign-in lands.
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
