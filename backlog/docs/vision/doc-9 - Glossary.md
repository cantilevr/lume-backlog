---
id: doc-9
title: Glossary
type: other
created_date: '2026-11-20T13:12:00Z'
updated_date: '2026-11-26T16:15:00Z'
---
The words lume uses, meant the same way in every doc, repo, screen and conversation. A term is added the
first time two places could mean different things by it.

| Term | Means | Examples |
|---|---|---|
| Product | What a customer buys; what a plan includes | Cellar, Menu, Team, Floor |
| App | A deployable people use | `lume-console`, `lume-cellar` |
| Module | A product's section inside Console | Cellar's catalogue, Team |
| API module | One of `lume-api`'s parts, owning its tables and use cases; Console's code has a folder for each it uses | `identity`, `account`, `cellar` |
| Page | One screen of an app, at its own address | Console's details page |
| Shell | What stays around every page of an account in Console: the sidebar and the top bar | |
| Home | The screen Console opens on after sign-in: the account's modules, and links to the apps its team uses | |
| Option | A choice on a dish, defined in Menu and picked in Orders | "Cooking: medium", "no onions" |
| Capability | One thing a product or app does, listed in its document in order of priority, with a value, an effort and what it needs first | Menu 2, import |
| Legal entity | A company or sole trader inside an account, with its own NIF; a venue's invoices are its legal entity's | A group with two companies has two |
| Stage | A set of releases after which lume can sell something it could not before, in the Roadmap | Run the room: Team, Floor, Reservations, CRM |

Every product has a module, an app, or both: Team has only a module, Cellar has both. Console is an
app, not a product.
