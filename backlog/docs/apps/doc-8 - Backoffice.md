---
id: doc-8
title: Backoffice
type: specification
created_date: '2026-11-20T12:59:00Z'
updated_date: '2026-11-20T23:25:00Z'
---
The web console where lume customers manage their whole operation from one place.

## Who uses it

One user: the customer who pays for lume. Their team works in the other lume products, which Backoffice
links to.

## How it holds the products

Each product's management screens live inside Backoffice: Cellar's catalogue is managed here, and so is
the team, as Team's module. Products the team works in, such as Floor for waiters, are apps of their own
that Backoffice links to.

An account sees only the products it has: a customer without Team does not see Team's module.

## Devices

Built for desk use. Tablets are supported in landscape, with the laptop layout. Phones are not targeted.

Controls are 36px with a mouse and 44px on touch, so a laptop gets the dense layout and a tablet bigger
targets on the same screens. Every screen is checked at both.

## Language

Portuguese and English.

## Capabilities

- Sign in with a magic link or with Google.
- Account details: name, logo, WhatsApp contact.
- The modules of the products the account has, and links to the apps its team uses.
- Team: the customer creates the team's accounts.
- Settings: address, tax number, opening hours, currency, languages.
- Several venues per account.
- Products turned on by the account itself, with lume's subscription and billing, and lume's own
  certified invoices to its customers.
- Onboarding for a new account.
- Notifications.
- A history of changes, with undo.
- Search across products.

## Outside Backoffice

At launch, customers are invited and products turned on by you, through an internal command-line tool
that calls `lume-api`.
