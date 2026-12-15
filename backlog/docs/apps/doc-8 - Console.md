---
id: doc-8
title: Console
type: specification
created_date: '2026-11-20T12:59:00Z'
updated_date: '2026-12-15T19:03:00Z'
---
The web app where lume customers manage their whole operation from one place.

## Who uses it

The account's owners, and the team members whose role gives them a product's module. The rest of the
team works in the other lume products, which Console links to.

## How it holds the products

Each product's management screens live inside Console: Cellar's catalogue is managed here, and so is
the team, as Team's module. Products the team works in, such as Floor for waiters, are apps of their own
that Console links to.

An account sees only the products it has: a customer without Team does not see Team's module.

## Devices

Built for desk use. Tablets are supported in landscape, with the laptop layout. Phones are not targeted.

Controls are 36px with a mouse and 44px on touch, so a laptop gets the dense layout and a tablet bigger
targets on the same screens. Every screen is checked at both.

## Language

Portuguese and English.

## The legal texts

Console links lume's Terms of service, Privacy policy and Data processing agreement in two places:

- Under the sign-in card, in a line saying that signing in accepts the terms and the DPA.
- In the person menu.

Each opens on lumeserve.com, in a new tab, in Console's language.

## The count before removing

Removing a language is asked of the owner in Settings, in a dialog. When the account has Cellar on and
the person may list wines, saving the removal first counts the published wines named only in that
language and says how many go back to drafts before anything is removed: "3 published wines are named
only in English and go back to drafts.", in the singular for one, and nothing when none would. While it
counts, the form is held as when saving. If the count can't load, the dialog says "Published wines named
only in English go back to drafts." without a number. Without Cellar, or without the right to list
wines, the dialog says nothing about wines. Each product that a removal affects adds its own sentence.

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Sign in with a magic link, into the home: the modules of the products the account has, and links to the apps its team uses | High | Medium | - |
| 2 | Account details: name, logo, WhatsApp contact | High | Low | 1 |
| 3 | Settings: address, opening hours, currency (euros only) | High | Low | 1 |
| 4 | Settings: the tax number | High | Low | 1 |
| 5 | lume's subscription and billing. Until Invoicing is certified, lume's own invoices to its customers come from an outside certified invoicing tool; then from Invoicing | High | Medium | 1 |
| 6 | Settings: languages, Portuguese, English or both | Medium | Low | 1 |
| 7 | Sign in with Google | Medium | Low | 1 |
| 8 | Export: owners download the account's data at any time: a CSV per kind of data, the invoices as PDFs, the SAF-T file and a readme. Each product adds its own part | High | Medium | 1 |
| 9 | Closing the account: an owner closes it, or reopens it within the 30 days, as in `lume-cli` 3 | Medium | Low | 8, `lume-cli` 3 |
| 10 | Notifications | Medium | Medium | 1 |
| 11 | Onboarding for a new account | Medium | Medium | 1 |
| 12 | Products turned on by the account itself | Medium | Medium | 5 |
| 13 | Several venues per account, each belonging to one of the account's legal entities, which can be more than one. A team member belongs to the account and is assigned to one or more venues, with a role in each | Medium | High | 1, Team 1 |
| 14 | Search across products | Low | Medium | 1 |
| 15 | A history of changes, with undo | Low | High | 1 |
| 16 | Settings: the shared link's address, the name in every product's public links | High | Low | 1 |
| 17 | Languages beyond Portuguese and English, for Menu's translations | Medium | Medium | 6 |

The team's accounts are Team's (Team 1). Undo in the apps is each product's (Team 7, Floor 7,
Reservations 10, Orders 9, Kitchen 7, Delivery 9, Stock 10); the history is Console's alone.

## Outside Console

At launch, customers are invited and products turned on by you, through an internal command-line tool
that calls `lume-api`.
