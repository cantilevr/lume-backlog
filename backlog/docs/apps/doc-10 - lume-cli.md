---
id: doc-10
title: lume-cli
type: specification
created_date: '2026-11-20T13:32:00Z'
updated_date: '2026-12-03T11:47:51Z'
---
lume's internal command-line tool. You use it to invite customers and turn products on. It runs on your
machine and calls `lume-api`'s admin endpoints with an API key, given to it from the environment.

## Who uses it

You only, directly or through agents.

## Commands

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Command | What it does | Value | Effort | Needs |
|---|---|---|---|---|---|
| 1 | Invite | Creates the account if it does not exist, with its name, and its owner if new, with their name and language; turns on the products given; and emails the owner a link that signs them in. Inviting again creates nothing new, turns on any products given, and sends a new link that invalidates the previous one, so a resend is another invite | High | Low | Console 1 |
| 2 | Products on or off | Turns a product on or off for an account | High | Low | 1 |
| 3 | Close or reopen | Closes an account: it is locked for 30 days, during which its owners can only download the export (Console 8) or reopen it, and then it is deleted. Reopening within the 30 days brings everything back | High | Medium | Console 8 |
| 4 | List accounts | The accounts, with their products | Medium | Low | 1 |
| 5 | Invite by SMS | The same link, sent by SMS | Low | Low | 1 |
| 6 | Environment | A flag chooses the environment, with production as the default | Low | Low | Staging |

## Environments

Production only until staging exists. Then a flag chooses the environment, with production as the
default.

## Install

Installed globally from GitHub Packages: `npm i -g @cantilevr/lume-cli`. Your machine needs a one-time
`.npmrc` entry with a GitHub token.

## Output

Human-readable tables by default, and `--json` on every command with stable field names, so agents and
scripts can use it. The JSON is the API's responses, passed through; a command the API answers with no
body prints what it did. Every input is a flag. At a terminal, a command run without its flags asks for
them instead; under `--json`, or when its input isn't a terminal, it never asks. Errors exit non-zero,
go to stderr, and say what to do next. Every command's `--help` has examples. Commands are safe to
retry.
