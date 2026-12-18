---
id: m-4
title: "Cellar: Agents"
---

## Description

Agents 1 and 2 (doc-46) and Cellar 3 (doc-4): a seller connects their own agent, such as Claude or Claude Code, to lume's MCP server at api.lumeserve.com/mcp, allowing it on Console's connect page after signing in, and the agent reads the account, reads the catalogue, and adds, changes, publishes, unpublishes and removes wines, up to 50 at a time, as the person who connected it. Its tokens refresh and can be revoked; the person sees and disconnects their agents in Console's Settings. A duplicate wine is refused, in Console and from an agent. Before an agent can connect, Cloudflare's edge stops floods, lume-api limits each caller's calls, only the tunnel and lume-cellar reach lume-api, and lumeserve.com's terms and privacy policy cover agents. Import's duplicate dropping stays with Import. Each repo's integration branch is cellar/agents.
