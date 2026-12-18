---
id: LUME-286
title: The edge stops floods
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:01Z'
updated_date: '2026-12-18T23:40:00Z'
labels:
  - agents
milestone: m-4
dependencies: []
type: chore
project: lume-infra
ordinal: 231000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Agents, The edges, the limits and the terms.

Cloudflare's half of doc-43's Rate limits: the zone's one rate limiting rule, on the Free plan, stops a
flood from one address before it reaches the cluster, never ordinary use. Hosted agents call `/mcp` and
`/oauth/token` from a few shared addresses, so 300 requests in 10 seconds is well over what lume-api
lets any one caller make (100 in 10 seconds for a person).

The Free plan's rule matches the path only, so it covers the whole zone: every proxied host, `api` and
`cellar` through the tunnel, Console's Pages hosts, the site (`lumeserve.com` and `www`) and `files`
(R2). That threshold still never touches ordinary use there: a Cellar page and its photos from `files`,
or Console's and the site's static files, come to tens of requests a load, not 300 in 10 seconds. A
buyer's whole office behind one address would have to load a page every few seconds together to
reach it.

Cloudflare's bot protections would challenge hosted agents, which run no browser, so Terraform turns
them off too: Browser Integrity Check through `cloudflare_zone_setting` (`browser_check` off), and Bot
Fight Mode and AI bot blocking through `cloudflare_bot_management` (`fight_mode` false,
`ai_bots_protection` `disabled`). The provider pinned in `terraform/versions.tf`, `~> 5.29`, has both
attributes, and Bot Fight Mode is a Free plan feature. If the API refuses `ai_bots_protection` on the
Free plan, it's set by hand in Cloudflare's pages instead, and `docs/README.md` says so.

Docs to update: doc-5, Edge: the rate limiting rule.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `terraform plan` shows the rule `lume-flood`, in the `http_ratelimit` phase, answering 429 for 10 seconds to one address over 300 requests in 10 seconds, anywhere in the zone
- [ ] #2 `terraform plan` shows Browser Integrity Check off, and Bot Fight Mode off and AI bots not blocked
- [ ] #3 `docs/README.md`'s The zone says what the rule covers, what it limits and why, and that the bot protections are off and why; its Credentials table gives `CLOUDFLARE_API_TOKEN` Zone WAF: Edit and Bot Management: Edit
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `terraform/cloudflare.tf`: a ruleset `lume-rate-limits` in the zone's `http_ratelimit` phase with one rule, `lume-flood`: expression matching every path (`http.request.uri.path wildcard "/*"`, the Free plan's only field being the path), counted by `cf.colo.id` and `ip.src`, 300 requests in 10 seconds, `block` with a 429 for 10 seconds.
- `cloudflare_zone_setting` `browser_check` set to `off`.
- `cloudflare_bot_management` for the zone: `fight_mode = false`, `ai_bots_protection = "disabled"`.
- `docs/README.md`: The zone says what the rule covers, what it limits and why, and that the bot protections are off and why; the Credentials table adds Zone WAF: Edit and Bot Management: Edit to `CLOUDFLARE_API_TOKEN`; Layout mentions the rate limiting rule and bot settings.
<!-- SECTION:PLAN:END -->
