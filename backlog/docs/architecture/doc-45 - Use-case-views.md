---
id: doc-45
title: Use case views
type: other
created_date: '2026-11-25T22:15:00Z'
updated_date: '2026-12-17T22:49:55Z'
---
Which of the API's use cases each capability is built from. The API's own docs, in `lume-api`,
describe its use cases without naming clients; this maps them back. Rows are added as each release is
designed.

| Capability | API use cases |
|---|---|
| Console 1, sign in and the home | Ask for a sign-in link, Sign in, Sign out, Get me, List my accounts, Get an account |
| Console 2, account details | Get an account, Change the details, Prepare a logo upload, Change the logo, Remove the logo |
| Console, its two languages | Change my language |
| Console 6, the account's languages | Get an account, Change the languages |
| Console 16, the shared link's address | Claim the address |
| Cellar 1, the seller's catalogue | List the wines, Get a wine, Add a wine, Change a wine, Remove a wine, Publish a wine, Unpublish a wine, Suggest producers, regions and grapes, Prepare a photo upload, Change the photo, Remove the photo, Prepare a technical sheet upload, Change the technical sheet, Remove the technical sheet, Sweep unused files |
| Cellar 2, the shared link | Get a seller, List a seller's wines, Get a seller's wine, List the sellers (the sitemap index) |
| Cellar 3, the catalogue from the seller's agent | List the wines, Get a wine, Add a wine, Add wines, Change a wine, Remove a wine, Publish a wine, Unpublish a wine, Suggest producers, regions and grapes |
| Cellar 4, the cart | Get a seller, List a seller's wines, by their ids |
| Cellar 6, import | Prepare an import upload, Start an import, Run an import, Get an import, Delete finished imports |
| `lume-cli` 1, invite | Invite the owner, and through it, Send a sign-in email |
| `lume-cli` 2, products on or off | Turn a product on, Turn a product off |
| `lume-cli` 4, list accounts | List every account |
