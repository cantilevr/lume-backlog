---
id: doc-13
title: Menu
type: specification
created_date: '2026-11-20T16:33:00Z'
updated_date: '2026-11-24T02:09:00Z'
---
A restaurant's menu, kept in Backoffice and read by guests on their phones and on the web, in the
languages the restaurant chooses. Every restaurant's guest menu carries lume's branding.

## Who uses it

```mermaid
usecase-beta
direction LR
actor owner("Owner or manager")
actor guest("Guests")
systemBoundary menu["Menu"]
  uc1("1 Keep the menu, read it from a QR code")
  uc2("2 Import a paper menu")
  uc3("3 Translate the menu")
  uc4("4 Turn a dish off for the day")
  uc5("5 Schedule menus")
  uc6("6 Set options on dishes")
  uc7("7 Print QR codes with a table")
end
owner --> uc1
guest --> uc1
owner --> uc2
owner --> uc3
owner --> uc4
owner --> uc5
owner --> uc6
owner --> uc7
```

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

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Dishes, sections and menus, with photos, prices, allergens and dietary tags; the guest menu in `lume-guest`, opened from a QR code without a table or a link | High | Medium | Backoffice 1, Backoffice 3 |
| 2 | Import: an agent turns a photo or PDF of a paper menu into a draft menu the manager reviews | High | Medium | 1 |
| 3 | Translations: into any languages the manager chooses, added at any time; translated automatically and reviewed, or typed by hand | Medium | Medium | 1, Backoffice 6 |
| 4 | Availability: a dish turned off for the day by hand | Low | Low | 1 |
| 5 | Schedules: a menu turns on and off by day and time, or by hand | Low | Medium | 1 |
| 6 | Options on dishes | Low | Medium | 1 |
| 7 | QR codes with a table | Medium | Low | 1, Floor 1, Orders 1 |

A dish is also turned off automatically when an ingredient runs out, once the restaurant has Stock (Stock 5).
