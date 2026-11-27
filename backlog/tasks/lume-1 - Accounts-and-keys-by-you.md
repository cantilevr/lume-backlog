---
id: LUME-1
title: Accounts and keys, by you
status: Done
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T03:14:00Z'
labels: []
milestone: m-0
dependencies: []
type: chore
project: lume-infra
ordinal: 1000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty. These steps are the user's alone (lume-infra docs/README.md "One-time steps", "Accounts and keys, before any task"); every other task assumes them.

Built from: lume-infra docs/README.md; doc-7 Commits, CI
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 lumeserve.com's nameservers point to Cloudflare; R2 is on; the state bucket `lume-terraform-state` and its R2 token exist; every secret in "Credentials" is in lume-infra's GitHub Actions secrets, with the permissions that table gives
- [x] #2 The age key exists, its private half kept by you; the admin key is in your shell's LUME_API_KEY; Resend's domain and API key exist
- [x] #3 A read:packages token is in the CI secrets of lume-api, lume-console, lume-cli, lume-tokens, lume-designs and lume-infra and in your .npmrc; CLAUDE_CODE_OAUTH_TOKEN is in lume-backlog's secrets; Cloudflare Pages is authorised on lume-console
- [x] #4 The Sentry organisation and the Grafana Cloud stack exist, both in the EU; Grafana IRM is on your phone; ALERT_EMAIL is set in lume-infra; the Renovate app is on the organisation; each clone has `git config core.hooksPath .githooks`
- [x] #5 `lume-bot` is installed on every lume repo with contents, pull requests and workflows write, with LUME_BOT_APP_ID and LUME_BOT_PRIVATE_KEY in every repo's secrets; lume-backlog's Actions access lets the organisation's repos call its workflows
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->
