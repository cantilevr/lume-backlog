---
id: doc-8
title: Backoffice
type: specification
created_date: '2026-11-20T12:59:00Z'
updated_date: '2026-11-20T13:12:00Z'
---
The web console where lume customers manage their whole operation from one place. It is not a product
and is not sold: it is the app every account has, where it manages the products it has.

## Who uses it

One user: the customer who pays for lume. Their team works in the other lume products, which Backoffice
links to.

## How it holds the products

A product's module lives inside Backoffice: Cellar's catalogue is managed here, and so is the team, in
Team's module. A product's app, such as a floor app for waiters, is linked from Backoffice.

An account sees only the modules of the products it has: a customer without Team does not see Team's
module.

## Devices

Built for desk use. Tablets are supported in landscape, with the laptop layout. Phones are not targeted.

Controls are 36px with a mouse and 44px on touch, so a laptop gets the dense layout and a tablet bigger
targets on the same screens. Every screen is checked at both.

## Language

Portuguese.

## Capabilities

| Capability | Arrives in |
|---|---|
| Sign in with a magic link | v1 |
| Account details: name, logo, WhatsApp contact | v1 |
| The products the account has (Cellar's catalogue at launch), and links to the products its team uses | v1 |
| Team: the customer creates the team's accounts | Later |
| Settings: address, tax number, opening hours, currency, languages | Later |
| Several venues per account | Later |
| Products turned on by the account itself, with lume's subscription and billing | Later |
| Onboarding for a new account | Later |
| Notifications | Later |
| A history of changes, with undo | Later |
| Search across products | Later |

## Deliverables

| # | Deliverable | Contents |
|---|---|---|
| 1 | v1 | Ships with Cellar's Foundation: magic-link sign-in, account details, Cellar in the console |

Later deliverables are cut when their products need them.

## Outside Backoffice

At launch, customers are invited and products turned on by you, through an internal command-line tool
that calls `lume-api`.
