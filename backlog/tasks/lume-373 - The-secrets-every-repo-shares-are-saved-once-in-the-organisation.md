---
id: LUME-373
title: The secrets every repo shares are saved once, in the organisation
status: Done
assignee: []
created_date: '2026-12-23T21:17:35Z'
updated_date: '2026-12-26T01:49:00Z'
labels: []
dependencies: []
type: chore
project: lume-backlog
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The bot's two secrets and the packages token are saved again in every repo that needs them. GitHub never shows a saved secret, so each new repo needs the bot's private key file found and uploaded again (it happened with lume-brand on 2026-12-23), and replacing a key or a token means setting it once per repo, with nothing to say which one was missed. Saved once in the `cantilevr` organisation, they reach every repo, new ones included.

Shared today, as repo secrets:

| Secret | Repos |
|---|---|
| `LUME_BOT_CLIENT_ID`, `LUME_BOT_PRIVATE_KEY` | All ten |
| `PACKAGES_READ_TOKEN` | lume-api, lume-cellar, lume-cli, lume-console, lume-designs, lume-infra, lume-site, lume-tokens |

Every other secret is used by one repo and stays there: `CLAUDE_CODE_OAUTH_TOKEN` in lume-backlog, and lume-infra's own (`ALERT_EMAIL`, `CLOUDFLARE_API_TOKEN`, `GRAFANA_CLOUD_TOKEN`, `HCLOUD_TOKEN`, the two `R2_` keys, `SENTRY_AUTH_TOKEN`). No code changes: workflows read an organisation secret by the same name.

To know before planning it:
- A repo secret wins over an organisation secret of the same name, so nothing uses the organisation's until the repo's is deleted. Deleting is final: set the organisation's first, then delete in one repo, see its workflows pass, and only then in the others.
- On the free plan, private repos get no organisation secrets. All ten repos are public today; one made private would lose them.
- By you: the values can't be copied from the repos. They come from the bot's private key file and a `read:packages` token, and are set by the user; a new one is made only if the old is lost. Managing organisation secrets with `gh` needs the `admin:org` scope.
- `PACKAGES_READ_TOKEN` in Mend's developer portal, which Renovate uses, is a separate copy and is not part of this.

Decided:
- The bot's two secrets reach every repo, so a new one needs no setup. `PACKAGES_READ_TOKEN` reaches only a chosen list: the repos whose workflows read it (lume-api, lume-cellar, lume-cli, lume-console, lume-infra, lume-site). No workflow in lume-designs or lume-tokens reads theirs.
- The bot's key and the packages token are not replaced as part of this: the same values are set again.

Not part of a milestone: a chore (doc-6, Tasks with no milestone).

Docs to update: lume-infra `docs/README.md`, where it lists the secrets and says every repo's CI has the bot's; `docs/patterns/testing.md` in lume-console, which says the packages token is in the repo's secrets.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 In every repo that uses them, the workflows that read them pass after its own copies are deleted
- [x] #2 A new repo can report a task status without a secret being set in it
- [x] #3 Secrets that only one repo uses are still in that repo only
- [x] #4 The organisation holds `LUME_BOT_CLIENT_ID` and `LUME_BOT_PRIVATE_KEY` for every repo and `PACKAGES_READ_TOKEN` for the repos whose workflows read it, and no repo holds its own copy of any of them
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The user sets the three secrets in the `cantilevr` organisation. Then:

1. Check they exist and which repos they reach.
2. Delete `lume-cellar`'s copies, the trial since it uses all three, and re-run its workflows.
3. Once they pass, do the same in the other nine repos. `lume-designs` and `lume-tokens` lose a `PACKAGES_READ_TOKEN` no workflow reads.
4. Say where the secrets are in the docs of `lume-infra`, `lume-console` and `lume-cellar`, one pull request each.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `lume-cellar`'s `docs/conventions.md` also called the packages token a repository secret; the task didn't list it.
- lume-infra's One-time steps also said to save the packages token in each repo; fixed too.
- The Terraform plan shows no change to the Pages builds' token, so the organisation's value is the one already deployed. Its one change, the files bucket's lifecycle rules, is not from this task.
- Status runs were re-run from `LUME-0` branches, since a numbered task's sends its stage again. lume-tokens had none, so LUME-357's `ready` was sent again; it is Done, and stayed so.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/94
<!-- SECTION:FINAL_SUMMARY:END -->
