---
id: doc-43
title: Target architecture
type: other
created_date: '2026-11-24T01:21:00Z'
updated_date: '2026-12-18T11:19:23Z'
---
The structure every deliverable builds toward: lume in its surroundings, the containers it is made of,
and who belongs to which account and signs in where. What is deployed today is in the System overview
(doc-5); the API's modules, classes and entities are in `lume-api`'s own docs.

## Context

```mermaid
C4Context
  title lume, in its surroundings
  Person(owner, "Owner or manager", "Runs the business from Console")
  Person(staff, "Staff", "Phones and shared devices")
  Person(guest, "Guest", "Menus, bookings, orders, payments, the restaurant's app")
  Person(buyer, "Wine buyer", "Reads a seller's catalogue")
  Person(operator, "lume", "Invites customers, turns products on")
  System(lume, "lume")
  System_Ext(stripe, "Stripe", "Card, MB WAY, lume's subscription")
  System_Ext(twilio, "Twilio", "SMS, WhatsApp")
  System_Ext(resend, "Resend", "Email")
  System_Ext(at, "AT and SAFE", "Invoice reporting, SAF-T, signing")
  System_Ext(booking, "TheFork, Google", "Bookings, reviews")
  System_Ext(delivery, "Uber Eats, Glovo, Bolt Food", "Delivery orders")
  System_Ext(stores, "Apple, Google", "App stores, sign-in, notifications")
  System_Ext(ai, "AI model", "Import, translation, agents")
  System_Ext(agents, "Customers' agents", "Claude, ChatGPT, their own, through the MCP server")
  Rel(owner, lume, "Manages")
  Rel(staff, lume, "Works in")
  Rel(guest, lume, "Uses")
  Rel(buyer, lume, "Reads")
  Rel(operator, lume, "Administers")
  Rel(lume, stripe, "Takes payments")
  Rel(lume, twilio, "Sends messages")
  Rel(lume, resend, "Sends email")
  Rel(lume, at, "Reports invoices")
  Rel(booking, lume, "Sends bookings")
  Rel(delivery, lume, "Sends orders")
  Rel(lume, stores, "Publishes apps")
  Rel(lume, ai, "Asks")
  Rel(agents, lume, "Works in, as the person who connected it")
```

## Containers

```mermaid
C4Container
  title lume's containers
  Person(owner, "Owner or manager")
  Person(staff, "Staff")
  Person(guest, "Guest")
  Person(buyer, "Wine buyer")
  Person(operator, "lume")
  System_Boundary(lume, "lume") {
    Container(console, "lume-console", "React, Vite", "Every product's module")
    Container(cellar, "lume-cellar", "Next.js", "Sellers' public catalogues")
    Container(guestweb, "lume-guest", "Open", "Menus, takeaway, ordering and paying at the table")
    Container(staffapp, "lume-staff", "Open", "Each staff member's phone")
    Container(shared, "lume-floor, lume-pos, lume-kitchen", "Open", "Shared devices at a venue")
    Container(restapps, "Restaurant apps", "React Native", "One app per restaurant")
    Container(cli, "lume-cli", "TypeScript, oclif", "Admin commands")
    Container(api, "lume-api", "Kotlin, Spring Boot", "Every product's business rules and data, and the MCP server for agents")
    ContainerDb(db, "Postgres", "CloudNativePG, lume-db, in the cluster", "Everything lume stores")
    ContainerDb(files, "R2", "Cloudflare", "Photos, PDFs")
  }
  System_Ext(outside, "Outside services", "Stripe, Twilio, Resend, AT and SAFE, TheFork, Google, delivery platforms, Apple, AI model")
  Rel(owner, console, "Uses")
  Rel(staff, staffapp, "Uses")
  Rel(staff, shared, "Uses")
  Rel(guest, guestweb, "Uses")
  Rel(guest, restapps, "Uses")
  Rel(buyer, cellar, "Reads")
  Rel(operator, cli, "Runs")
  Rel(console, api, "Calls")
  Rel(cellar, api, "Calls")
  Rel(guestweb, api, "Calls")
  Rel(staffapp, api, "Calls")
  Rel(shared, api, "Calls")
  Rel(restapps, api, "Calls")
  Rel(cli, api, "Calls, with an API key")
  Rel(api, db, "Reads and writes")
  Rel(api, files, "Stores")
  Rel(api, outside, "Calls")
```

Only `lume-api` holds data; every app reaches it through the API.

## Tenancy and identity

```mermaid
erDiagram
  ACCOUNT ||--|{ LEGAL_ENTITY : has
  ACCOUNT ||--|| LEGAL_ENTITY : "billed as"
  LEGAL_ENTITY ||--o{ VENUE : "trades as"
  ACCOUNT ||--o{ MEMBERSHIP : has
  PERSON ||--o{ MEMBERSHIP : holds
  MEMBERSHIP ||--o{ VENUE_ROLE : "role in each venue"
  VENUE ||--o{ DEVICE : "signed in to"
  ACCOUNT ||--o{ GUEST : knows
  GUEST ||--o| GUEST_ACCOUNT : "signs in as"
```

| Entity | Is |
|---|---|
| Account | A lume customer: what pays the subscription and has products turned on. It owns all of its data |
| Legal entity | A company or sole trader inside an account: its NIF, name and address, the Stripe account its payments go into, its SAFE signing account, its AT credentials and its own SAF-T. An account has one or more; it starts with one, from the tax number (Console 4), and is billed as one of them |
| Venue | A restaurant's location, belonging to one legal entity, which issues its invoices. Floor, bookings, orders, the kitchen, stock and devices belong to a venue; the menu and guests belong to the account, and each venue chooses which menus it serves |
| Person | Someone who signs in to Console or `lume-staff`: an owner, a manager or a staff member, with one sign-in across every account they work for |
| Membership | A person's place in an account, with a role in each of its venues |
| Device | A shared tablet or screen a manager signed in for a venue: `lume-floor`, `lume-pos`, or `lume-kitchen` with its station |
| Guest | One record per guest per account, matched by phone number |
| Guest account | A guest signed in to the account's own app, linked to their guest record by phone |

A Cellar seller is an account with one legal entity and no venues.

| Who | Signs in to | With |
|---|---|---|
| Owner, manager | Console | A magic link or Google |
| Staff | `lume-staff` | A magic link or Google, after an invite |
| Staff, on a shared device | `lume-floor`, `lume-pos` | A personal PIN, on a device signed in for the venue |
| Kitchen | `lume-kitchen` | Nobody; the device is signed in for a station |
| Guest | Restaurant apps | Their phone number and a code by SMS |
| Guest, anonymous | `lume-guest` | Nobody; a name and phone where an order needs them |
| Owner's agent | The MCP server, in `lume-api` | An OAuth token the owner grants in Console, for one account, acting as the owner |
| lume | `lume-cli` | An API key for the admin endpoints, given to the tool from the environment |

## Agents

The MCP server through which customers' own agents work in lume (Agents, doc-46) is part of `lume-api`,
at `api.lumeserve.com/mcp`, not a deployable of its own. Its tools send the same commands as the API's
endpoints.

## Rate limits

Calls are limited in two places, each with its own numbers in its own repo's configuration.

```mermaid
flowchart LR
  net([Internet]) --> edge[Cloudflare<br/>per IP, coarse]
  edge -->|tunnel| api[lume-api<br/>per caller]
  cellar[lume-cellar<br/>in the cluster] --> api
  api -->|over the limit| refused[429, with Retry-After]
```

| Where | Limits | Keyed by | Set in |
|---|---|---|---|
| Cloudflare's edge | Every request to `api.lumeserve.com`, generously: it stops floods before they reach the server, never a customer's ordinary use. Hosted agents, such as Claude's and ChatGPT's, call `/mcp` and `/oauth/token` from a few addresses for all their users, so there the edge stops only floods | The client's IP | `lume-infra` |
| `lume-api` | Every call, by who makes it: a person's calls count against the person; an agent's against its account, all of the account's agents together (doc-46); an agent's token refreshes against its connection; anonymous calls against the client's IP, from `CF-Connecting-IP`, an IPv6 address by its /64, but never an agent's token or revocation calls, which come from those shared addresses | The person, the account, the connection, or the IP | `lume-api` |

- `lume-cellar` calls the API inside the cluster, not through Cloudflare, so its calls carry no buyer's
  IP: the API doesn't limit them by IP, and buyers are limited at Cloudflare's edge on
  `cellar.lumeserve.com` instead.
- A call over `lume-api`'s limit is refused with a 429 and `Retry-After`, as any refusal to try later.
  Cloudflare's edge blocks an address over its limit for 10 seconds, with a 429 and no `Retry-After`.
- The API counts in memory while it runs as one replica; a second replica moves the counts somewhere
  every replica shares.

## Use cases across products

How a booking, an order or a payment moves between products: only the use cases that take part in a
relation between two products, numbered as in their product's document. Their actors, and each
product's other use cases, are in the product documents.

```mermaid
usecase-beta
direction LR
systemBoundary reservations["Reservations"]
  res1("1 Take a phone booking")
  res4("4 Book through TheFork")
  res7("7 Book by WhatsApp")
  res12("12 Book through Google")
  res13("13 Take bookings on a phone")
end
systemBoundary floor["Floor"]
  flo2("2 Seat walk-ins, set table states")
  flo3("3 Keep the waiting list")
  flo9("9 The Ordered and Paying states")
end
systemBoundary crm["CRM"]
  crm1("1 Guest records from bookings")
  crm2("2 Consent to marketing")
  crm5("5 Guest records from the waiting list")
  crm7("7 Guest records from orders")
  crm12("12 Loyalty")
end
systemBoundary orders["Orders"]
  ord1("1 Take orders at lume-pos")
  ord2("2 Send orders to the kitchen")
  ord8("8 Order takeaway")
  ord10("10 Order at the table")
end
systemBoundary kitchen["Kitchen"]
  kit1("1 See the station's orders")
  kit2("2 Move an order to ready")
end
systemBoundary payments["Payments"]
  pay1("1 Pay in cash")
  pay2("2 Pay by card")
  pay3("3 Refund")
  pay4("4 Pay with MB WAY")
  pay8("8 Pay at the table")
end
systemBoundary invoicing["Invoicing"]
  inv1("1 Get an invoice")
  inv4("4 Issue a credit note")
  inv9("9 Give the NIF in lume-guest")
end
systemBoundary delivery["Delivery"]
  del1("1 Take Uber Eats orders")
  del2("2 Invoice every delivery order")
  del4("4 Take Glovo orders")
  del6("6 Order own delivery")
  del10("10 Take Bolt Food orders")
end
systemBoundary stock["Stock"]
  sto2("2 Draw stock down from sales")
  sto5("5 Turn a dish off when an ingredient runs out")
end
systemBoundary menu["Menu"]
  men4("4 Turn a dish off for the day")
end
systemBoundary apps["Restaurant apps"]
  ra3("3 Book")
  ra4("4 Collect loyalty")
  ra7("7 Order")
  ra8("8 Pay")
  ra9("9 Order own delivery")
end
res1 ..> : include crm1
res1 ..> : include crm2
res4 ..> : include crm1
res4 ..> : include crm2
res7 ..> : include crm1
res7 ..> : include crm2
res12 ..> : include crm1
res12 ..> : include crm2
res13 ..> : include crm1
res13 ..> : include crm2
ra3 ..> : include crm1
ra3 ..> : include crm2
res1 ..> : include flo2
ord1 ..> : include flo9
pay1 ..> : include flo9
flo3 ..> : include crm2
flo3 ..> : include crm5
pay1 ..> : include inv1
pay2 ..> : include inv1
pay4 ..> : include inv1
pay8 ..> : include inv1
pay3 ..> : include inv4
pay8 ..> : include inv9
ord2 ..> : include kit1
del1 ..> : include ord2
del4 ..> : include ord2
del10 ..> : include ord2
del2 ..> : include inv1
kit2 ..> : include ord8
ord8 ..> : include crm7
ord1 ..> : include sto2
sto5 ..> : include men4
ra4 --|> crm12
ra7 --|> ord8
ra7 --|> ord10
ra8 --|> pay8
ra9 --|> del6
```

Every way of booking includes the guest record and the consent, Restaurant apps' included. Sales draw
stock down through Orders 1, which Stock 2 needs.

## Open

- **The stacks of `lume-guest`, `lume-staff` and the shared-device apps.**
