---
id: LUME-312
title: 'Connect: Allow and Cancel'
status: Done
assignee: []
created_date: '2026-12-18T23:01:16Z'
updated_date: '2026-12-21T02:39:00Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-311
type: feature
project: lume-console
ordinal: 257000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from lume-console `pages/connect.md` (Allow, Cancel, Couldn't answer), `patterns/forms.md`.
Designs: `#connect-allowing`, `#connect-failed`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Allow sends the account picked and takes the browser to the answer's `redirectTo`; Cancel, on the request or on "Only an account's owner can connect an agent", denies and does the same
- [x] #2 While one is sent both buttons are disabled; a request not found, expired or answered shows "This request has expired"; no answer, a 5xx or another refusal shows "Couldn't send your answer. Try again." above the buttons
- [x] #3 An end-to-end test allows a pending authorization and lands on the agent's redirect URI with a code
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `pages/connect.md` (Allow, Cancel, Couldn't answer), `patterns/forms.md`, `patterns/data.md` (busy buttons) and the designs `#connect-allowing`, `#connect-failed`.

- `identity` gets `useAllowAuthorization` (`POST /accounts/{accountId}/identity/agents`, `identity:agents:connect`) and `useDenyAuthorization` (`POST /identity/authorizations/{id}/denial`), each a `useAction` whose `onDone` sends the browser to the answer's `redirectTo` with `window.location.assign`. The client already sends an `Idempotency-Key` with every non-GET.
- `account`'s connect page keeps which answer is being sent: both buttons are disabled from the click, the pressed one shows its spinner after `useDelayedPending`'s delay, and they stay so once it answers, until the browser has left.
- A refusal as `identity.authorization.not_found`, `expired` or `answered` (`isGoneAuthorization`) shows Gone, signed in. No answer, a 5xx or any other refusal shows `FormAlert`, "Couldn't send your answer. Try again.", with the reference when there's one, at the end of the card's content above the buttons, and the buttons on again; the next press clears it.
- Cancel on "Only an account's owner can connect an agent" answers the same way, its alert above its button.
- Tests: jsdom tests in `connect-page.test.tsx` for Allow sending the account picked and assigning `redirectTo`, Cancel on both states, busy buttons, Gone and the alert; an end-to-end test that registers a client with a loopback redirect URI, starts an authorization through `/oauth/authorize`, signs in, opens it, allows it and lands on the redirect URI with a `code`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The client already sends an `Idempotency-Key` with every non-GET call, so Allow passes nothing more.
- `useAllowAuthorization` and `useDenyAuthorization` are one file each in `identity/api`, as `data.md` asks; each sends the browser to `redirectTo` in its `onDone`.
- The page keeps which answer is out (`ConnectAnswer`) and only clears it on a failure, so the buttons stay disabled once it answers, until the browser has left. `ConnectAnswerButton` draws Allow or Cancel: disabled while either is out, `aria-busy` and the delayed spinner on the one pressed.
- The alert sits at the end of the card's content, as the design draws it; on No account to connect it's the card's only content.
- Agreed with the user: once an answer was sent, the page brought back from the back/forward cache (`pageshow`, `persisted`) shows Gone, since the request is answered; brought back before one, it still asks.
- Agreed with the user: a 401 on Allow or Cancel sends you to `/sign-in?authorization=<id>`, as opening the page does. The 401 handler takes the address from the call's `meta: { signInHref }`, defaulting to `/sign-in?ended`; `identity`'s `signInHrefFor` builds it for the route and both hooks. `data.md` and `errors.md` say so.
- If the account picked stops being offered (its accounts reloaded), Ask moves to the one it starts on, and Allow sends that one.
- jsdom's `Location` can't be spied on, and `testing.md` fakes only the API, so the jsdom tests check what's sent and that the buttons stay busy after the answer; the redirects themselves are checked end to end, against the real API, with Playwright standing in for the agent at a loopback redirect URI (`e2e/support/agents.ts`).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/82
<!-- SECTION:FINAL_SUMMARY:END -->
