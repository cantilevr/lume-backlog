---
id: doc-4
title: Cellar
type: specification
created_date: '2026-11-20T00:52:00Z'
updated_date: '2026-12-23T02:56:00Z'
---
A wine seller's catalogue, shared online. A seller lists their wines in Console and shares a
link. Buyers browse it, and send the seller their cart, or anything they want to ask, on WhatsApp.
Cellar keeps no orders. The catalogue is in the seller's languages: Portuguese, English or both.
Buyers choose only when there are two.

## Who uses it

```mermaid
usecase-beta
direction LR
actor seller("Seller")
actor trade("Trade buyers")
actor online("People online")
systemBoundary cellar["Cellar"]
  uc1("1 Keep the catalogue")
  uc2("2 Browse the shared link, contact the seller")
  uc3("3 Keep the catalogue from an agent")
  uc4("4 Send a cart on WhatsApp")
  uc5("5 Read the trade price list")
  uc6("6 Import wines")
  uc7("7 Type in stock")
end
seller --> uc1
seller --> uc2
trade --> uc2
online --> uc2
seller --> uc3
trade --> uc4
online --> uc4
seller --> uc5
trade --> uc5
seller --> uc6
seller --> uc7
```

## Where it's used

| Where | What happens there |
|---|---|
| Cellar's module in Console | The seller keeps the catalogue: wines, formats and prices, photos, tasting notes, technical sheets, import. Opening Cellar opens Wines, which says "No wines yet" in an account with none. A row of Wines opens its wine. The filters of Wines: status, producer, region and grape narrow the list. Producer, region and grape suggest the account's own values after two characters. Each filter matches an exact value, case and accents ignored. A value typed and not picked applies on Enter or on leaving the field. Emptying a filter removes it. "Clear filters" clears them all, and filters that match nothing say "No wines match". A seller who may add wines finds "Add a wine" in Wines' header and in that empty state: a form for the producer, name, region, grapes, vintage, alcohol and notes, saved as a draft, unless the account already has that wine (see "What a wine holds"); saving opens the wine's page, not Wines, where "Saved" shows for 3 seconds beside the photo's hint. In the form, producer, region and grapes suggest the account's own values after two characters. Picking one fills it exactly as spelt, and a value that isn't suggested is still taken. Grapes already on the wine aren't suggested. A wine's own form suggests the same. The name and the tasting notes are in the account's languages: with two, each shows the main language first, with a PT and EN switch that marks a language holding text and one with an error; with one, each is a plain field. Formats have no label, so they have no switch: a format is its size and its price. A refused save shows a field in the language of its first error and focuses it there; an error in the other language shows on its switch only. A wine's page shows its photo, title and status (draft or published) over the same form, filled in: the seller changes it and saves, or discards to put back what was saved. A seller who may upload or change the photo picks a file or drops one on it; it uploads at once, shows dimmed meanwhile, and "Saved" appears beside it when done. A file of the wrong type or too large is refused with the reason, and a failed upload says so. A seller who may remove the photo finds Remove beside it, which asks first; without the photo's rights there are no buttons, only the photo. The photo shows in the wine's header and in Wines. If someone else changed the wine meanwhile, the save is refused and keeps what was typed, with "Load the latest"; the photo's buttons reload the wine and say so. If the wine lacks what publishing needs, the form says what is missing; if the wine was removed, the page says "This wine was removed." with a way back to Wines. The seller's own changes to one wine (a save, the photo's change or removal, Publish, Unpublish) go one at a time, so they never refuse each other. The page needs the right to list wines. A seller without `cellar:wines:change` who opens a wine sees its values, not its form: "Not set" where a value is empty, the formats as a list, its photo and technical sheet read only, with no buttons. A seller who may remove wines finds Remove in the "More" menu of a wine's page; it asks "Remove this wine?" first, then goes back to Wines without the wine and says "Wine removed.". If the removal fails, the wine stays and the seller is told. A seller who may publish wines publishes a draft from its page, and one who may unpublish takes a published wine back to a draft. A published wine whose only name is in a language the account removes goes back to a draft; its texts in that language are kept, hidden, and show again if the language is added back. A draft missing something says what ("To publish, add the producer, the alcohol and a format.") and can't be published until it's saved complete. Publish with unsaved changes asks to save them first ("Save your changes before publishing?"). Unpublish takes the wine back to a draft at once, without asking. Beside the photo, the page has the wine's technical sheet, a PDF: with none, "Upload a technical sheet" picks one, or the seller drops a PDF on the field; with one, a row opens it in a new tab and has Change and Remove, and Remove asks first. A sheet of the wrong type or too large is refused before it is sent, and a failed upload keeps the old sheet and says why. The sheet's buttons and the drop wait while the form saves. A seller without the sheet's rights sees the row without its buttons, or "Not set" |
| The home in Console | Cellar's card, for a seller whose account has Cellar on and who may list wines: how many wines are published and how many are drafts ("12 published, 3 drafts"), or "No wines yet.", with a link to the wines, or to Add a wine for a seller who may add them. If the counts can't load, the card says so and the rest of the home shows |
| Console's shared link | Settings' Shared link shows, once the account has an address and for a seller who may list wines, Cellar's link (`cellar.lumeserve.com/<address>`) with Copy and Open (a new tab), or as a value for one who may not claim the address. Without a WhatsApp contact, it warns that buyers can browse but can't contact the seller or send a cart until they add their WhatsApp, with "Add WhatsApp" for one who may change the details. With Cellar off, there's no Cellar line. Wines (under the title) and the home's Cellar card show the same link row: the link with Copy and Open, or, with no address, "Set the shared link to show your published wines." linking to Shared link, or "No shared link yet." for someone who may not claim the address. Wines also warns, above its filters, that buyers can't contact the seller or send a cart until a WhatsApp is added, with "Add WhatsApp" to Details for one who may change them. Removing a wine, or its technical sheet, says it leaves the shared link |
| Cellar's tools in Agents | A seller's agent, connected through Agents, keeps the catalogue as the seller does in Console, with the same permissions and refusals: it lists wines (filtered by status, producer, region and grape), reads a wine, adds one as a draft, or up to 50 in one call, each saved or refused on its own, changes it, publishes and unpublishes it, removes it, and asks for the account's producers, regions and grapes. Removing a wine is marked destructive. A change made by the agent shows in Console when its page next loads. Cellar opens to agents `cellar:wines:list`, `cellar:wines:view`, `cellar:wines:add`, `cellar:wines:change`, `cellar:wines:remove`, `cellar:wines:publish` and `cellar:wines:unpublish`, and no other permission Photos and technical sheets are kept in Console only
| `lume-cellar`, at `cellar.lumeserve.com/<address>` | Buyers open a seller's catalogue: the seller's name, "Contact on WhatsApp" (a message to the seller in their main language; none for a seller without WhatsApp), and their published wines as cards, narrowed by producer, region and grape (each a select of the seller's values, "All" first; they apply at once, and without JavaScript "Apply" does; filters that match nothing say "No wines match these filters." with "Clear filters"), 24 at a time, more loading as they scroll (without JavaScript, "More wines" opens the next 24; back from a wine returns to the wines loaded before, scrolled to where the buyer was, while any other arrival starts from the first 24), with the photo, or a bottle without one, the producer, the name and vintage, and the region, in the API's order; "No wines here yet" when none is published. A card opens the wine's page: its facts, its formats and prices, its technical sheet and "Ask on WhatsApp", which opens WhatsApp to the seller with a question that names the wine as the seller's main language has it, whatever the page's. For a seller with WhatsApp, each format has a quantity from 1 to 99 and Add, which puts that many in the cart; a seller without WhatsApp has neither. The cart, at `/{address}/cart`, lists what the buyer picked in the order added, at today's prices: each line has the wine's photo and name linking to the wine, the format as it is now, the quantity, the unit and line prices, and the total, marked VAT included. A line's quantity changes on the cart, with a stepper from 1 to 99 (minus stops at 1), and the total and the header's count follow. Changing a line another tab removed does nothing and never adds it back, and nothing changes for a seller with Cellar off or without WhatsApp, or for a quantity outside 1 to 99. When the API can't be read, nothing changes and the line says "Couldn't update the cart. Try again." A line whose wine or format is no longer offered leaves the cart, and the cart says "Some wines are no longer available and were removed from your cart." until its next change, after which the notice is gone. With no line left, the notice shows above the empty state: the cart says "Your cart is empty" with "See the wines", and shows no total. A seller without WhatsApp redirects to the catalogue, and when the API can't be read the cart shows the error page. The cart's summary, under the total, has "Send on WhatsApp", which opens WhatsApp to the seller in a new tab with a message: "Olá {seller}, gostaria de encomendar:" and a line per wine still offered, with its quantity, producer and name, vintage and format, and no prices. The message is wholly in the seller's main language, names and labels included, whatever the page's. Sending changes nothing in the cart. Every page of a seller with WhatsApp has, in its header, a link to the cart with the count of bottles and cases still offered: no count at 0, "99+" above 99, and the link's name says the count. The count goes up by the quantity Add adds, without a reload, and when the cart's wines can't be read the page shows without a count. A seller without WhatsApp has no cart link. A seller with two languages has a PT and EN switch in the header, and the buyer's choice is kept for 6 months. On phones and desktops |

## What a wine holds

| Field | Required to publish |
|---|---|
| Producer | Yes |
| Name | Yes |
| Region | No; a table wine or a blend across regions has none |
| Grape | No; old-vine field blends and many producers don't list them |
| Vintage | No; Tawny and Ruby Ports and most sparkling wines carry none |
| Alcohol | Yes |
| Price per format | Yes, at least one format, at most 20. A format is a bottle size (375, 500 or 750 ml, a Magnum, or another size in ml) or a case (6 or 12, or another number of units); it has no label. "Add a format" adds a row with no size, which the seller picks; a row left without one is refused, "Choose the size.". Each has a price above zero, VAT included. Two formats alike, in size and units, are refused |
| Photo | No; the seller uploads it |
| Tasting notes | No |
| Technical sheet | No; a PDF the seller uploads |

A wine the seller is still filling in is a draft, and may lack any of them; only published wines are
on the shared link.

An account never holds the same wine twice. A wine with the same producer, vintage and name as
another of the account's, case and accents ignored, is refused, naming the other, whether it is
added or changed into its twin, in Console or from an agent. A wine with no producer or no name is
never refused for it, and a change that leaves a wine as it was passes. Two adds of the same wine at
once save one and refuse the other.

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | The seller's catalogue: wines, formats and prices, photos, tasting notes, technical sheets | High | High | Console 1 |
| 2 | The shared link: browse and filter by producer, region and grape, a page per wine, contact on WhatsApp | High | Medium | 1, Console 2, 16 |
| 3 | From the seller's own agent: list, view, add (one at a time, or up to 50 in one call), change, publish, unpublish and remove wines, with suggestions for producer, region and grape | High | Low | 1, Agents 1 |
| 4 | The cart: buyers add wines in their formats to a cart and send it to the seller as a WhatsApp message listing what they want | High | Low | 2 |
| 5 | Trade price list: a list for trade buyers (see Open) | Medium | Low | 1 |
| 6 | Import: lume's AI model turns a spreadsheet, a PDF or photos of labels into draft wines the seller reviews | High | Medium | 1 |
| 7 | Stock, typed in by the seller | Low | Low | 1 |

## Not planned

- Orders: a cart reaches the seller as a WhatsApp message; lume keeps no orders.
- Fetching wine photos online.

## Open

- **Trade price list:** a printable or downloadable list for trade buyers.
- **Photos and technical sheets from an agent:** whether Cellar's tools in Agents add, change and remove them.
- **Prices without VAT:** trade buyers are usually quoted without VAT; whether the trade price list shows them so.
