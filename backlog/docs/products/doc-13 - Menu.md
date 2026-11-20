---
id: doc-13
title: Menu
type: specification
created_date: '2026-11-20T16:33:00Z'
updated_date: '2026-11-20T21:46:00Z'
---
A restaurant's menu, kept in Backoffice and read by guests on their phones and on the web, in the
languages the restaurant chooses. Every restaurant's guest menu carries lume's branding.

## Who uses it

| Who | Uses Menu to |
|---|---|
| Owner or manager | Keep the menu |
| Guests | Read the menu |

## Where it's used

| Where | What happens there |
|---|---|
| Menu's module in Backoffice | The manager keeps dishes, sections and menus, their schedules, availability and translations, and imports a paper menu |
| `lume-guest` | Guests read the menu, opened from a QR code (with or without a table), a link (the restaurant's website, its Google Business Profile, social media) |

## What a menu holds

- **Dish:** name, description, photo, price per portion or size, allergens (the EU's 14), dietary tags
  (vegetarian, vegan, gluten-free), and options.
- **Options:** choices on a dish, in groups ("Cooking: pick one, required", "Extras: pick any, +1 EUR
  each"), including ones that remove something ("no onions"). Orders records which were picked.
- **Section:** groups dishes.
- **Menu:** groups sections, and can be scheduled.

## Capabilities

- Dishes, sections and menus.
- Options on dishes.
- Schedules: a menu turns on and off by day and time, or by hand.
- Availability: a dish is turned off for the day by hand, and automatically from Stock once the
  restaurant has Stock.
- Translations: into any languages the manager chooses, added at any time; typed by hand, or translated
  automatically and reviewed.
- Import: an agent turns a photo or PDF of a paper menu into a draft menu the manager reviews.
- QR codes to print, with or without a table.
- The guest menu: opened from a QR code or a link.
