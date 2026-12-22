---
id: doc-9
title: Glossary
type: other
created_date: '2026-11-20T13:12:00Z'
updated_date: '2026-12-22T21:42:00Z'
---
The words lume uses, meant the same way in every doc, repo, screen and conversation. A term is added the
first time two places could mean different things by it.

| Term | Means | Examples |
|---|---|---|
| Product | What a customer buys; what a plan includes | Cellar, Menu, Team, Floor |
| App | What people use lume through: a deployable, or the MCP server inside the API | `lume-console`, `lume-cellar`, Agents |
| Agent | A customer's own AI agent, connected to one account through Agents, acting as the person who connected it. Not the AI model lume runs itself, for import or translation | Claude, ChatGPT |
| MCP | The Model Context Protocol, through which agents call lume's tools. lume's MCP server is in the API, at `api.lumeserve.com/mcp` | |
| Module | A product's section inside Console | Cellar's catalogue, Team |
| API module | One of `lume-api`'s parts, owning its tables and use cases; Console's code has a folder for each it uses | `identity`, `account`, `cellar` |
| Page | One screen of an app, at its own address | Console's details page |
| Shell | What stays around every page of an account in Console: the sidebar and the top bar | |
| Home | The screen Console opens on after sign-in: the account's modules, and links to the apps its team uses | |
| Cart | What a buyer picks on a seller's shared catalogue, each wine in a format with a quantity, kept in their browser and sent to the seller as a WhatsApp message. Not an order: lume keeps nothing | "6 x 750 ml, 1 Magnum" |
| Catalogue | What a seller shows the people it sells to: its wines, with their formats and prices | A seller's catalogue in Console; the shared catalogue at `cellar.lumeserve.com/<address>` |
| Shared link | An account's public address, the name in its public links, set in Console's settings and used by every product. Not its postal address | `cellar.lumeserve.com/quinta-x` |
| Listing | One thing an account sells, with its offers: a wine in Cellar, a dish in Menu. `lume-api`'s `listing` API module keeps them for every product | A wine |
| Offer | One way a listing is sold, at one price, told apart from the listing's others by its quantity and units. Cellar calls a wine's offers formats | A 750 ml bottle, a case of six, a glass |
| Option | A choice on a dish, defined in Menu and picked in Orders | "Cooking: medium", "no onions" |
| Capability | One thing a product or app does, listed in its document in order of priority, with a value, an effort and what it needs first | Menu 2, import |
| Legal entity | A company or sole trader inside an account, with its own NIF; a venue's invoices are its legal entity's | A group with two companies has two |
| Stage | A set of releases after which lume can sell something it could not before, in the Roadmap | Run the room: Team, Floor, Reservations, CRM |

Every product has a module, an app, or both: Team has only a module, Cellar has both. Console is an
app, not a product.
