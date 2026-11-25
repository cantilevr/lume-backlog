---
id: doc-45
title: Use case views
type: other
created_date: '2026-11-25T22:15:00Z'
updated_date: '2026-11-25T22:16:00Z'
---
Which of the API's use cases each capability is built from. The API's own docs, in `lume-api`,
describe its use cases without naming clients; this maps them back. Rows are added as each release is
designed.

| Capability | API use cases |
|---|---|
| Backoffice 1, sign in and the console | Ask for a sign-in link, Sign in, Sign out, Get me, List my accounts, Get an account |
| Backoffice 2, account details | Get an account, Change the details, Prepare a logo upload, Change the logo, Remove the logo |
| Backoffice, its two languages | Change my language |
| `lume-cli` 1, invite | Invite the owner, and through it, Send a sign-in email |
| `lume-cli` 2, products on or off | Turn a product on, Turn a product off |
| `lume-cli` 4, list accounts | List every account |
