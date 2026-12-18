---
id: doc-46
title: Agents
type: specification
created_date: '2026-12-17T22:43:17Z'
updated_date: '2026-12-18T11:29:14Z'
---
The surface through which a customer's own AI agent works in lume: an MCP server, in `lume-api`, at
`api.lumeserve.com/mcp`. Any MCP client connects to it (Claude, ChatGPT, an agent of the customer's
own) and acts as the person who connected it, in one account.

## Who uses it

A person who may connect an agent (`identity:agents:connect`, held by owners), through the agent they
connect. The agent holds what that person's role grants, among the permissions open to agents, in the
account they chose, and nothing more. Each product lists the permissions it opens to agents; any other
is closed to them, so an agent never connects another agent. It loses the connection when the person
loses the permission or leaves the account.

## Connecting

```mermaid
sequenceDiagram
  autonumber
  actor P as Owner
  participant A as The owner's agent
  participant M as lume-api, its MCP server
  participant C as Console
  P->>A: add api.lumeserve.com/mcp
  A->>M: a call without a token
  M-->>A: refused, with where to sign in
  A->>C: sign-in, in the owner's browser
  C->>P: a magic link if not signed in, then the account to connect
  P->>C: Allow
  C-->>A: connected, to that account
  A->>M: tool calls, as the owner
```

1. The person adds lume's address to their agent. The agent finds lume's sign-in on its own.
2. Console opens: they sign in with a magic link if they aren't already, pick the account when they
   belong to more than one, and see "<Agent> wants to work in <Account> as you." with Allow and
   Cancel.
3. Allow returns them to the agent, connected.

Any MCP client connects: one that publishes its own client metadata document, one that registers
itself, and one on the person's own machine, such as Claude Code.

A connection lasts until it is disconnected, or until it goes 30 days without use.

## Tools

Each product adds its own tools, listed in its own document, and an agent sees a product's tools only while the account has the product on. Every agent can also read the account: its name, languages and products (`account:accounts:view`), and nothing else of it. Every tool runs what Console runs, with
the same permissions and the same refusals, and a change made through one shows in Console when its page next loads, or as
it happens once the account's live updates come, with Import. A
tool that removes something is marked destructive, so the agent asks before using it. Every change is
recorded as made by the person, through the agent.

An account's agents together make a limited number of calls a minute, 300 to start with, set in
`lume-api`'s configuration. A call over the limit is refused, saying when to try again.

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Connect an agent: sign in and consent in Console, one account per connection, from any MCP client | High | High | Console 1 |
| 2 | Connected agents, in Console's settings: each agent connected to the account, who connected it, when, and when it was last used, with Disconnect | High | Low | 1 |

Each product's tools are its own capability: Cellar 3.
